namespace fs_symlink_core;
import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn span_eq(buf: const u8[:], off: i64, len: i64, s: const u8[:]) -> bool {
    if len != s.len { return false; }
    for i in len {
        if _k_at(buf[..], off + i) != _k_at(s[..], i) { return false; }
    }
    return true;
}
