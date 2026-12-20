import std;
import transfer_mirror from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let dsts = ["a:1", "a:1\nx:9", "a:1\nx:9\ny:8", "bad"];
    let extras = [0, 1, 2, -1];
    for di in 4 {
        for del_en in 2 {
            for max_d in 3 {
                let r = transfer_mirror::plan_mirror("a:1\nb:2", dsts[di], del_en == 1, max_d);
                let exp = extras[di] >= 0 && (del_en == 0 || extras[di] <= max_d);
                let post = if exp {
                    r.rc == 0 && r.skipped == 1 && r.uploads == 1 && r.deletes == (if del_en == 1 { extras[di] } else { 0 })
                } else {
                    r.rc != 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
