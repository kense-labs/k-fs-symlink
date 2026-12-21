import std;
import fs_symlink from "..";

fn main() {
    var tbl = fs_symlink::LinkTable { .. };
    assert(fs_symlink::add_link(tbl, "/a", "/b") == 0);
    assert(fs_symlink::add_link(tbl, "/b", "/real") == 0);
    assert(fs_symlink::add_link(tbl, "/x", "/y") == 0);
    assert(fs_symlink::add_link(tbl, "/y", "/x") == 0);

    // 01: 2-hop chain resolves cleanly
    var out:  u8[>..] = [];
    var hops: i64     = 0;
    assert(fs_symlink::resolve_link(tbl, "/a", 2, out, hops) == 0 && out[..] == "/real" && hops == 2);

    // 02: hop limit exceeded and cycle rejected
    var out2: u8[>..] = [];
    let rc_lim = fs_symlink::resolve_link(tbl, "/a", 1, out2, hops);
    assert(rc_lim == 2 && out2.len == 0 && fs_symlink::symlink_diagnostic(rc_lim) == "symlink loop or hop limit exceeded");
    let rc_cyc = fs_symlink::resolve_link(tbl, "/x", 8, out2, hops);
    assert(rc_cyc == 2 && out2.len == 0);

    // 03: non-link resolves in 0 hops even with max_hops=0
    var out3: u8[>..] = [];
    assert(fs_symlink::resolve_link(tbl, "/plain", 0, out3, hops) == 0 && out3[..] == "/plain" && hops == 0);

    // 04: is_symlink, read_link, has_cycle, reset_table
    assert(fs_symlink::is_symlink(tbl, "/a") && !fs_symlink::is_symlink(tbl, "/plain"));
    var rl: u8[>..] = [];
    assert(fs_symlink::read_link(tbl, "/a", rl) == 0 && rl[..] == "/b");
    assert(fs_symlink::read_link(tbl, "/plain", rl) == 1);
    assert(fs_symlink::has_cycle(tbl, "/x", 8) && !fs_symlink::has_cycle(tbl, "/a", 8));

    // 05: empty path & invalid hop limit diagnostics
    assert(fs_symlink::add_link(tbl, "", "/b") == 1);
    let rc_inv = fs_symlink::resolve_link(tbl, "", 2, out3, hops);
    assert(rc_inv == 1 && fs_symlink::symlink_diagnostic(rc_inv) == "invalid path or hop limit");
    assert(fs_symlink::symlink_diagnostic(0) == "ok");

    fs_symlink::reset_table(tbl);
    assert(!fs_symlink::is_symlink(tbl, "/a") && tbl.count == 0);
    print("E2E OK");
}
