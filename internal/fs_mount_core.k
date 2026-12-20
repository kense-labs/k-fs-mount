namespace fs_mount_core;
import std;

fn is_mount_prefix(mount: const u8[:], path: const u8[:]) -> bool {
    if mount == "/" { return path.len > 0 && path[0] == 47; }
    if path.len < mount.len { return false; }
    for i in mount.len {
        if path[i] != mount[i] { return false; }
    }
    return path.len == mount.len || path[mount.len] == 47;
}
