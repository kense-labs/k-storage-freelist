import std;
import storage_freelist from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for max_p in 1..4 {
        for hwm in 0..4 {
            if hwm > max_p { continue; }
            for fl_mode in 0..3 {
                // fl_mode: 0=empty freelist, 1=valid free page 0, 2=corrupted duplicate free page 0
                var fl = storage_freelist::FreeList { max_pages: max_p, hwm: hwm, .. };
                for k in 0..hwm { fl.used[k] = true; }
                if fl_mode == 1 && hwm >= 1 {
                    fl.used[0] = false;
                    fl.free_stack[0] = 0;
                    fl.free_len = 1;
                } else if fl_mode == 2 && hwm >= 1 {
                    // corrupted: page 0 is still marked used in bitmap!
                    fl.free_stack[0] = 0;
                    fl.free_len = 1;
                }
                var exp = false;
                var wpid: i64 = -1;
                var wreused = false;
                if fl_mode == 1 && hwm >= 1 {
                    exp = true; wpid = 0; wreused = true;
                } else if fl_mode == 2 && hwm >= 1 {
                    exp = false;
                } else if hwm < max_p {
                    exp = true; wpid = hwm; wreused = false;
                }
                let r = storage_freelist::reserve_page(fl);
                let post = if exp {
                    r.rc == 0 && r.page_id == wpid && r.reused == wreused && fl.used[wpid]
                } else {
                    r.rc > 0 && r.page_id == -1
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
