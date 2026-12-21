namespace transfer_mirror_core;
import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn hash_line_key(line: const u8[:], colon: i64) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in colon { h = (h ^ (_k_at(line[..], i) as u64)) * 1099511628211; }
    return h;
}

inline fn hash_line_val(line: const u8[:], colon: i64) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in colon + 1..line.len { h = (h ^ (_k_at(line[..], i) as u64)) * 1099511628211; }
    return h;
}

// Parse "path:digest\n" into parallel key/val hash tables.
inline fn parse_inv(doc: const u8[:], ks: u64[16]&, vs: u64[16]&, cnt: i64&) -> bool {
    cnt = 0;
    var start: i64 = 0;
    for i in 0..doc.len + 1 {
        if i == doc.len || doc[i] == 10 {
            if i > start {
                let line = doc[start..i];
                var col: i64 = -1;
                for j in line.len { if line[j] == 58 { col = j; break; } }
                if col <= 0 || col + 1 >= line.len || cnt >= 16 { return false; }
                ks[(cnt) & 15] = hash_line_key(line, col);
                vs[(cnt) & 15] = hash_line_val(line, col);
                cnt += 1;
            }
            start = i + 1;
        }
    }
    return true;
}
