namespace storage_freelist;

import std;
import .internal.storage_freelist_core;

struct FreeList {
    max_pages:  i64      = 16,
    hwm:        i64      = 0,
    free_len:   i64      = 0,
    free_stack: i64[16]  = [0; 16],
    used:       bool[16] = [false; 16],
}

struct PageAlloc {
    ok:      bool = false,
    rc:      i64  = 0,
    page_id: i64  = -1,
    reused:  bool = false,
}

inline fn freelist_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "corrupted freelist entry detected"; }
    return "no free pages remaining";
}

inline fn release_page(fl: FreeList&, pid: i64) -> bool {
    if pid < 0 || pid >= fl.max_pages || !fl.used[pid] || fl.free_len >= 16 { return false; }
    fl.used[pid] = false;
    fl.free_stack[(fl.free_len) & 15] = pid;
    fl.free_len += 1;
    return true;
}

inline fn reserve_page(fl: FreeList&) -> PageAlloc {
    if fl.max_pages <= 0 || fl.max_pages > 16 {
        return PageAlloc { ok: false, rc: 1, page_id: -1, reused: false };
    }
    if fl.free_len > 0 {
        let pid = fl.free_stack[(fl.free_len - 1) & 15];
        if pid < 0 || pid >= fl.max_pages || fl.used[pid] {
            return PageAlloc { ok: false, rc: 1, page_id: -1, reused: false };
        }
        fl.free_len -= 1;
        fl.used[(pid) & 15] = true;
        return PageAlloc { ok: true, rc: 0, page_id: pid, reused: true };
    }
    if fl.hwm >= fl.max_pages || fl.used[(fl.hwm) & 15] {
        return PageAlloc { ok: false, rc: 2, page_id: -1, reused: false };
    }
    let pid = fl.hwm;
    fl.hwm += 1;
    fl.used[(pid) & 15] = true;
    let _u = storage_freelist_core::count_used(fl.used[..], fl.max_pages);
    return PageAlloc { ok: true, rc: 0, page_id: pid, reused: false };
}
