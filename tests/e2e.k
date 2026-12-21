import std;
import collections_bloom from "..";

fn main() {
    var bf = collections_bloom::BloomFilter { k_hashes: 3, .. };
    var p = false;
    // 01: zero false negatives for inserted keys
    assert(collections_bloom::add_key(bf, "alpha") == 0);
    assert(collections_bloom::add_key(bf, "beta") == 0);
    assert(collections_bloom::may_contain(bf, "alpha", p) == 0 && p);
    assert(collections_bloom::may_contain(bf, "beta", p) == 0 && p);
    assert(collections_bloom::may_contain(bf, "never-inserted-key", p) == 0 && !p);

    // 02: empty key rejected
    let rc_e = collections_bloom::may_contain(bf, "", p);
    assert(rc_e == 1 && !p && collections_bloom::bloom_diagnostic(rc_e) == "invalid key or hash count");

    // 03: fresh filter reports absent
    var bf2 = collections_bloom::BloomFilter { k_hashes: 3, .. };
    assert(collections_bloom::may_contain(bf2, "alpha", p) == 0 && !p);
    assert(collections_bloom::is_empty(bf2) && collections_bloom::bit_count(bf2) == 0);

    // 04: add_and_check, merge, bit_count, clear
    var was = false;
    assert(collections_bloom::add_and_check(bf2, "gamma", was) == 0 && !was);
    assert(collections_bloom::add_and_check(bf2, "gamma", was) == 0 && was);
    assert(collections_bloom::bit_count(bf2) >= 1 && !collections_bloom::is_empty(bf2));
    assert(collections_bloom::merge(bf2, bf) == 0);
    assert(collections_bloom::may_contain(bf2, "alpha", p) == 0 && p);
    assert(collections_bloom::may_contain(bf2, "gamma", p) == 0 && p);
    collections_bloom::clear(bf2);
    assert(collections_bloom::is_empty(bf2) && collections_bloom::bit_count(bf2) == 0);
    print("E2E OK");
}
