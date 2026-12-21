import std;
import fs_mount from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var tbl = fs_mount::MountTable { .. };
    let _ = fs_mount::add_mount(tbl, "/var", true);
    let _ = fs_mount::add_mount(tbl, "/var/log", false);
    var k: i64 = 0;
    for i in 0..16 {
        var path: const u8[:] = "/var";
        var want_match = true;
        var exp_idx: i64 = 0;
        if i == 0 { path = "/var"; exp_idx = 0; }
        else if i == 1 { path = "/var/x"; exp_idx = 0; }
        else if i == 2 { path = "/var/log"; exp_idx = 1; }
        else if i == 3 { path = "/var/log/a"; exp_idx = 1; }
        else if i == 4 { path = "/var/log2"; exp_idx = 0; }
        else if i == 5 { path = "/var/a/b"; exp_idx = 0; }
        else if i == 6 { path = "/var/log/x/y"; exp_idx = 1; }
        else if i == 7 { path = "/var/logs"; exp_idx = 0; }
        else if i == 8 { path = "/var2"; want_match = false; }
        else if i == 9 { path = "/var2/log"; want_match = false; }
        else if i == 10 { path = "/"; want_match = false; }
        else if i == 11 { path = "/etc"; want_match = false; }
        else if i == 12 { path = "var/log"; want_match = false; }
        else if i == 13 { path = ""; want_match = false; }
        else if i == 14 { path = "/va"; want_match = false; }
        else { path = "/v"; want_match = false; }

        var idx: i64 = -1;
        var ro = false;
        let rc = fs_mount::mounts_for(tbl, path, idx, ro);
        var ok = true;
        if want_match {
            if rc != 0 || idx != exp_idx { ok = false; }
        } else {
            if rc == 0 || idx != -1 { ok = false; }
        }
        law(k, want_match, rc == 0, ok);
        k += 1;
    }
    let ok_ex = fs_mount::mount_count(tbl) == 2 && fs_mount::is_mounted(tbl, "/var") && fs_mount::is_read_only(tbl, "/var/x") && !fs_mount::is_read_only(tbl, "/var/log/a");
    law(k, true, ok_ex, ok_ex);
}
