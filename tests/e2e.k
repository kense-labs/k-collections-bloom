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
    print("E2E OK");
}
