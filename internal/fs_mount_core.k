namespace fs_mount_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn is_mount_prefix(mount: const u8[:], path: const u8[:]) -> bool {
    if mount == "/" { return path.len > 0 && path[0] == 47; }
    if path.len < mount.len { return false; }
    for i in mount.len {
        if path[i] != mount[i] { return false; }
    }
    return path.len == mount.len || path[mount.len] == 47;
}
