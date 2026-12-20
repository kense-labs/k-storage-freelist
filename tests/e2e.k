import std;
import storage_freelist from "..";

fn main() {
    var fl = storage_freelist::FreeList { max_pages: 2, .. };
    let p0 = storage_freelist::reserve_page(fl);
    let p1 = storage_freelist::reserve_page(fl);
    assert(p0.ok && p0.page_id == 0 && !p0.reused);
    assert(p1.ok && p1.page_id == 1 && !p1.reused);
    let full = storage_freelist::reserve_page(fl);
    assert(!full.ok && full.rc == 2);
    assert(storage_freelist::freelist_diagnostic(full.rc) == "no free pages remaining");

    assert(storage_freelist::release_page(fl, 0));
    let reused = storage_freelist::reserve_page(fl);
    assert(reused.ok && reused.page_id == 0 && reused.reused);
    print("E2E OK");
}
