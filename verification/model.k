import std;
import collections_bloom from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var bf = collections_bloom::BloomFilter { k_hashes: 3, .. };
    let _ = collections_bloom::add_key(bf, "k0");
    let _ = collections_bloom::add_key(bf, "k1");
    let _ = collections_bloom::add_key(bf, "k2");
    let _ = collections_bloom::add_key(bf, "k3");
    let _ = collections_bloom::add_key(bf, "k4");
    let _ = collections_bloom::add_key(bf, "k5");
    var k: i64 = 0;
    for i in 0..16 {
        var key: const u8[:] = "k0";
        var in_set = true;
        if i == 0 { key = "k0"; }
        else if i == 1 { key = "k1"; }
        else if i == 2 { key = "k2"; }
        else if i == 3 { key = "k3"; }
        else if i == 4 { key = "k4"; }
        else if i == 5 { key = "k5"; }
        else if i == 6 { key = "absent_a"; in_set = false; }
        else if i == 7 { key = "absent_b"; in_set = false; }
        else if i == 8 { key = "absent_c"; in_set = false; }
        else if i == 9 { key = "absent_d"; in_set = false; }
        else if i == 10 { key = "absent_e"; in_set = false; }
        else if i == 11 { key = "absent_f"; in_set = false; }
        else if i == 12 { key = "absent_g"; in_set = false; }
        else if i == 13 { key = "absent_h"; in_set = false; }
        else if i == 14 { key = "absent_i"; in_set = false; }
        else { key = "absent_j"; in_set = false; }
        var present = false;
        let rc = collections_bloom::may_contain(bf, key, present);
        // Expected: inserted keys MUST be present; absent keys in this sparse filter are absent
        law(k, in_set, present, rc == 0);
        k += 1;
    }
    var bf2 = collections_bloom::BloomFilter { k_hashes: 3, .. };
    var was1 = false;
    var was2 = false;
    let r1 = collections_bloom::add_and_check(bf2, "z0", was1);
    let r2 = collections_bloom::add_and_check(bf2, "z0", was2);
    let rm = collections_bloom::merge(bf2, bf);
    var p0 = false;
    let _ = collections_bloom::may_contain(bf2, "k0", p0);
    let bc = collections_bloom::bit_count(bf2);
    collections_bloom::clear(bf2);
    law(k, true, r1 == 0 && r2 == 0 && rm == 0 && !was1 && was2, p0 && bc > 0 && collections_bloom::is_empty(bf2));
}
