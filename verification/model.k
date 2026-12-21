import std;
import fs_symlink from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var tbl = fs_symlink::LinkTable { .. };
    let _ = fs_symlink::add_link(tbl, "a", "b");
    let _ = fs_symlink::add_link(tbl, "b", "c");
    let _ = fs_symlink::add_link(tbl, "c", "target");
    let _ = fs_symlink::add_link(tbl, "l1", "l2");
    let _ = fs_symlink::add_link(tbl, "l2", "l1");
    var k: i64 = 0;
    for si in 0..5 {
        var st:        const u8[:] = "target";
        var need_hops: i64         = 0;
        var is_loop = false;
        if si == 0 { st = "target"; need_hops = 0; }
        else if si == 1 { st = "c"; need_hops = 1; }
        else if si == 2 { st = "b"; need_hops = 2; }
        else if si == 3 { st = "a"; need_hops = 3; }
        else { st = "l1"; is_loop = true; }
        for mh in 0..5 {
            let want = !is_loop && mh >= need_hops;
            var out:  u8[>..] = [];
            var hops: i64     = -1;
            let rc = fs_symlink::resolve_link(tbl, st, mh, out, hops);
            var ok = true;
            if want {
                if rc != 0 || hops != need_hops || out[..] != "target" { ok = false; }
            } else {
                if rc == 0 || out.len != 0 { ok = false; }
            }
            law(k, want, rc == 0, ok);
            k += 1;
        }
    }
    var rl: u8[>..] = [];
    let rc_rl = fs_symlink::read_link(tbl, "a", rl);
    let ok_extra = rc_rl == 0 && rl[..] == "b" && fs_symlink::is_symlink(tbl, "a") && !fs_symlink::is_symlink(tbl, "target");
    law(k, true, rc_rl == 0, ok_extra); k += 1;
    let cyc = fs_symlink::has_cycle(tbl, "l1", 4);
    let no_cyc = !fs_symlink::has_cycle(tbl, "a", 4);
    law(k, true, cyc, cyc && no_cyc);
}
