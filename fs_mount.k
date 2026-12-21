namespace fs_mount;
import std;
import .internal.fs_mount_core;

struct MountTable {
    count:     i64      = 0,
    m_off:     i64[16]  = [0; 16],
    m_len:     i64[16]  = [0; 16],
    read_only: bool[16] = [false; 16],
    pool:      u8[512]  = [0; 512],
    pool_len:  i64      = 0,
}

inline fn mount_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "path must be absolute"; }
    return "no matching mount point";
}

inline fn reset_mounts(tbl: MountTable&) {
    tbl.count = 0;
    tbl.pool_len = 0;
}

inline fn mount_count(tbl: MountTable&) -> i64 {
    return tbl.count;
}

inline fn add_mount(tbl: MountTable&, mount_path: const u8[:], ro: bool) -> i64 {
    if mount_path.len == 0 || mount_path[0] != 47 || tbl.count >= 16 || tbl.pool_len + mount_path.len > 512 {
        return 1;
    }
    tbl.m_off[(tbl.count) & 15] = tbl.pool_len;
    tbl.m_len[(tbl.count) & 15] = mount_path.len;
    tbl.read_only[(tbl.count) & 15] = ro;
    for i in mount_path.len { tbl.pool[(tbl.pool_len + i) & 511] = mount_path[i]; }
    tbl.pool_len += mount_path.len;
    tbl.count += 1;
    return 0;
}

inline fn is_mounted(tbl: MountTable&, mount_path: const u8[:]) -> bool {
    if mount_path.len == 0 || mount_path[0] != 47 { return false; }
    for i in tbl.count {
        let len = tbl.m_len[(i) & 15];
        if len == mount_path.len {
            let off = tbl.m_off[(i) & 15];
            if tbl.pool[off..(off + len)] == mount_path { return true; }
        }
    }
    return false;
}

inline fn mounts_for(tbl: MountTable&, path: const u8[:], mount_idx: i64&, is_ro: bool&) -> i64 {
    mount_idx = -1;
    is_ro = false;
    if path.len == 0 || path[0] != 47 {
        return 1;
    }
    var best_idx: i64 = -1;
    var best_len: i64 = -1;
    for i in tbl.count {
        let len = tbl.m_len[(i) & 15];
        if len <= best_len { continue; }
        let off = tbl.m_off[(i) & 15];
        let mp = tbl.pool[off..(off + len)];
        if fs_mount_core::is_mount_prefix(mp, path) {
            best_len = len;
            best_idx = i;
        }
    }
    if best_idx < 0 { return 2; }
    mount_idx = best_idx;
    is_ro = tbl.read_only[(best_idx) & 15];
    return 0;
}

inline fn is_read_only(tbl: MountTable&, path: const u8[:]) -> bool {
    var idx: i64 = -1;
    var ro = false;
    return mounts_for(tbl, path, idx, ro) == 0 && ro;
}
