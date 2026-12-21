namespace storage_freelist_core;

import std;

inline fn count_used(used: const bool[:], n: i64) -> i64 {
    var c: i64 = 0;
    for i in 0..n {
        if used[(i) & 15] { c += 1; }
    }
    return c;
}
