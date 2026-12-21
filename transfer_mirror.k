namespace transfer_mirror;
import std;
import .internal.transfer_mirror_core;

struct MirrorPlan {
    ok:      bool = false,
    rc:      i64  = 0,
    uploads: i64  = 0,
    skipped: i64  = 0,
    deletes: i64  = 0,
}

inline fn mirror_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed_inventory_entry"; }
    if rc == 2 { return "delete_safety_limit_exceeded"; }
    return "unknown_mirror_error";
}

inline fn plan_mirror(
    src_inv:      const u8[:],
    dst_inv:      const u8[:],
    delete_extra: bool,
    max_deletes:  i64,
) -> MirrorPlan {
    var sk: u64[16] = [0; 16]; var sv: u64[16] = [0; 16]; var sc: i64 = 0;
    var dk: u64[16] = [0; 16]; var dv: u64[16] = [0; 16]; var dc: i64 = 0;
    if max_deletes < 0 || !transfer_mirror_core::parse_inv(src_inv, sk, sv, sc) || !transfer_mirror_core::parse_inv(dst_inv, dk, dv, dc) {
        return MirrorPlan { ok: false, rc: 1, .. };
    }
    var ups: i64 = 0;
    var skp: i64 = 0;
    for i in sc {
        var found = false;
        var same = false;
        for j in dc {
            if dk[(j) & 15] == sk[(i) & 15] {
                found = true;
                same = dv[(j) & 15] == sv[(i) & 15];
                break;
            }
        }
        if found && same { skp += 1; } else { ups += 1; }
    }
    var deletes: i64 = 0;
    if delete_extra {
        for j in dc {
            var in_src = false;
            for i in sc { if sk[(i) & 15] == dk[(j) & 15] { in_src = true; break; } }
            if !in_src { deletes += 1; }
        }
        if deletes > max_deletes {
            return MirrorPlan { ok: false, rc: 2, uploads: ups, skipped: skp, deletes: deletes };
        }
    }
    return MirrorPlan { ok: true, rc: 0, uploads: ups, skipped: skp, deletes: deletes };
}
