import std;
import fs_mount from "..";

fn main() {
    var tbl = fs_mount::MountTable { .. };
    assert(fs_mount::add_mount(tbl, "/", false) == 0);
    assert(fs_mount::add_mount(tbl, "/var", true) == 0);
    assert(fs_mount::add_mount(tbl, "/var/log", false) == 0);

    var idx: i64 = -1;
    var ro = false;
    // 01: longest segment-boundary match; /var2 falls back to /
    assert(fs_mount::mounts_for(tbl, "/var/log/app.log", idx, ro) == 0 && idx == 2 && !ro);
    assert(fs_mount::mounts_for(tbl, "/var/tmp", idx, ro) == 0 && idx == 1 && ro);
    assert(fs_mount::mounts_for(tbl, "/var2/data", idx, ro) == 0 && idx == 0 && !ro);

    // 02: relative path rejected
    let rc_rel = fs_mount::mounts_for(tbl, "var/log", idx, ro);
    assert(rc_rel == 1 && fs_mount::mount_diagnostic(rc_rel) == "path must be absolute");

    // 03: exact mount root matches itself
    assert(fs_mount::mounts_for(tbl, "/var", idx, ro) == 0 && idx == 1 && ro);
    print("E2E OK");
}
