namespace fs_symlink_core;
import std;

fn span_eq(buf: const u8[:], off: i64, len: i64, s: const u8[:]) -> bool {
    if len != s.len { return false; }
    for i in len {
        if buf[off + i] != s[i] { return false; }
    }
    return true;
}
