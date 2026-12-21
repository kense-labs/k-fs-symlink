namespace fs_symlink;
import std;
import .internal.fs_symlink_core;

struct LinkTable {
    count:    i64     = 0,
    src_off:  i64[16] = [0; 16],
    src_len:  i64[16] = [0; 16],
    dst_off:  i64[16] = [0; 16],
    dst_len:  i64[16] = [0; 16],
    pool:     u8[512] = [0; 512],
    pool_len: i64     = 0,
}

inline fn symlink_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid path or hop limit"; }
    return "symlink loop or hop limit exceeded";
}

inline fn reset_table(tbl: LinkTable&) {
    tbl.count = 0;
    tbl.pool_len = 0;
}

inline fn add_link(tbl: LinkTable&, src: const u8[:], dst: const u8[:]) -> i64 {
    if src.len == 0 || dst.len == 0 || tbl.count >= 16 || tbl.pool_len + src.len + dst.len > 512 {
        return 1;
    }
    tbl.src_off[(tbl.count) & 15] = tbl.pool_len;
    tbl.src_len[(tbl.count) & 15] = src.len;
    for i in src.len { tbl.pool[(tbl.pool_len + i) & 511] = src[i]; }
    tbl.pool_len += src.len;
    tbl.dst_off[(tbl.count) & 15] = tbl.pool_len;
    tbl.dst_len[(tbl.count) & 15] = dst.len;
    for i in dst.len { tbl.pool[(tbl.pool_len + i) & 511] = dst[i]; }
    tbl.pool_len += dst.len;
    tbl.count += 1;
    return 0;
}

inline fn find_link(tbl: LinkTable&, path: const u8[:]) -> i64 {
    for i in tbl.count {
        if fs_symlink_core::span_eq(tbl.pool[..], tbl.src_off[(i) & 15], tbl.src_len[(i) & 15], path) {
            return i;
        }
    }
    return -1;
}

inline fn is_symlink(tbl: LinkTable&, path: const u8[:]) -> bool {
    return path.len > 0 && find_link(tbl, path) >= 0;
}

inline fn read_link(tbl: LinkTable&, path: const u8[:], out: u8[>..]&) -> i64 {
    if path.len == 0 { return 1; }
    let idx = find_link(tbl, path);
    if idx < 0 { return 1; }
    let doff = tbl.dst_off[(idx) & 15];
    let dlen = tbl.dst_len[(idx) & 15];
    out.append(tbl.pool[doff..(doff + dlen)]);
    return 0;
}

inline fn resolve_link(tbl: LinkTable&, start: const u8[:], max_hops: i64, out: u8[>..]&, hops: i64&) -> i64 {
    hops = 0;
    if start.len == 0 || max_hops < 0 || max_hops > 16 {
        return 1;
    }
    var idx = find_link(tbl, start);
    if idx < 0 {
        out.append(start);
        return 0;
    }
    var cur_off: i64 = 0;
    var cur_len: i64 = 0;
    loop {
        if hops >= max_hops { return 2; }
        hops += 1;
        cur_off = tbl.dst_off[(idx) & 15];
        cur_len = tbl.dst_len[(idx) & 15];
        idx = find_link(tbl, tbl.pool[cur_off..(cur_off + cur_len)]);
        if idx < 0 {
            out.append(tbl.pool[cur_off..(cur_off + cur_len)]);
            return 0;
        }
    }
}

inline fn has_cycle(tbl: LinkTable&, start: const u8[:], max_hops: i64) -> bool {
    if start.len == 0 || max_hops < 0 || max_hops > 16 { return false; }
    var hops: i64 = 0;
    var idx = find_link(tbl, start);
    while idx >= 0 {
        if hops >= max_hops { return true; }
        hops += 1;
        let doff = tbl.dst_off[(idx) & 15];
        let dlen = tbl.dst_len[(idx) & 15];
        idx = find_link(tbl, tbl.pool[doff..(doff + dlen)]);
    }
    return false;
}
