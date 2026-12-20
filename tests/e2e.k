import std;
import transfer_mirror from "..";

fn main() {
    let src = "a:h1\nb:h2\nc:h3";
    let dst = "a:h1\nb:old\nd:h4";
    // 01: plan with delete_extra within safety cap
    let r1 = transfer_mirror::plan_mirror(src, dst, true, 1);
    assert(r1.ok && r1.skipped == 1 && r1.uploads == 2 && r1.deletes == 1);

    // 02: diagnostics for delete safety cap and malformed inventory
    let e1 = transfer_mirror::plan_mirror(src, dst, true, 0);
    assert(!e1.ok && e1.rc == 2 && transfer_mirror::mirror_diagnostic(e1.rc) == "delete_safety_limit_exceeded");
    let e2 = transfer_mirror::plan_mirror("badline", dst, false, 5);
    assert(!e2.ok && e2.rc == 1 && transfer_mirror::mirror_diagnostic(e2.rc) == "malformed_inventory_entry");

    // 03: delete_extra=false skips deletions
    let r2 = transfer_mirror::plan_mirror(src, dst, false, 0);
    assert(r2.ok && r2.deletes == 0 && r2.uploads == 2);
    // diagnostic coverage
    assert(transfer_mirror::mirror_diagnostic(0) == "ok");
    assert(transfer_mirror::mirror_diagnostic(1) == "malformed_inventory_entry");
    assert(transfer_mirror::mirror_diagnostic(2) == "delete_safety_limit_exceeded");
    assert(transfer_mirror::mirror_diagnostic(99) == "unknown_mirror_error");
    assert(transfer_mirror::mirror_diagnostic(-1) == "unknown_mirror_error");
    print("E2E OK");
}
