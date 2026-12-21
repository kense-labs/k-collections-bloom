namespace collections_bloom;
import std;
import .internal.collections_bloom_core;

struct BloomFilter {
    k_hashes: i64    = 3,
    inserted: i64    = 0,
    bits:     u64[4] = [0; 4],
}

inline fn bloom_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "invalid key or hash count";
}

inline fn add_key(bf: BloomFilter&, key: const u8[:]) -> i64 {
    if key.len == 0 || bf.k_hashes < 1 || bf.k_hashes > 5 { return 1; }
    let h1, h2 = collections_bloom_core::hash_pair(key);
    var h = h1;
    for i in bf.k_hashes {
        let pos = (h & 255) as i64;
        collections_bloom_core::set_bit(bf.bits, pos);
        h += h2;
    }
    bf.inserted += 1;
    return 0;
}

inline fn may_contain(bf: BloomFilter&, key: const u8[:], present: bool&) -> i64 {
    present = false;
    if key.len == 0 || bf.k_hashes < 1 || bf.k_hashes > 5 { return 1; }
    let h1, h2 = collections_bloom_core::hash_pair(key);
    var h = h1;
    for i in bf.k_hashes {
        let pos = (h & 255) as i64;
        if !collections_bloom_core::get_bit(bf.bits, pos) {
            present = false;
            return 0;
        }
        h += h2;
    }
    present = true;
    return 0;
}

inline fn clear(bf: BloomFilter&) {
    bf.inserted = 0;
    bf.bits[0] = 0; bf.bits[1] = 0; bf.bits[2] = 0; bf.bits[3] = 0;
}

inline fn is_empty(bf: BloomFilter&) -> bool {
    return (bf.bits[0] | bf.bits[1] | bf.bits[2] | bf.bits[3]) == 0;
}

inline fn popcnt64(x_in: u64) -> i64 {
    var x = x_in;
    x = x - ((x >> 1) & 0x5555555555555555);
    x = (x & 0x3333333333333333) + ((x >> 2) & 0x3333333333333333);
    x = (x + (x >> 4)) & 0x0f0f0f0f0f0f0f0f;
    return ((x * 0x0101010101010101) >> 56) as i64;
}

inline fn bit_count(bf: BloomFilter&) -> i64 {
    return popcnt64(bf.bits[0]) + popcnt64(bf.bits[1]) + popcnt64(bf.bits[2]) + popcnt64(bf.bits[3]);
}

inline fn merge(dst: BloomFilter&, src: BloomFilter&) -> i64 {
    if dst.k_hashes != src.k_hashes || dst.k_hashes < 1 || dst.k_hashes > 5 { return 1; }
    dst.bits[0] |= src.bits[0];
    dst.bits[1] |= src.bits[1];
    dst.bits[2] |= src.bits[2];
    dst.bits[3] |= src.bits[3];
    dst.inserted += src.inserted;
    return 0;
}

inline fn add_and_check(bf: BloomFilter&, key: const u8[:], was_present: bool&) -> i64 {
    was_present = false;
    if key.len == 0 || bf.k_hashes < 1 || bf.k_hashes > 5 { return 1; }
    let h1, h2 = collections_bloom_core::hash_pair(key);
    var h = h1;
    var all_set = true;
    for i in bf.k_hashes {
        let pos = (h & 255) as i64;
        if !collections_bloom_core::get_bit(bf.bits, pos) {
            all_set = false;
            collections_bloom_core::set_bit(bf.bits, pos);
        }
        h += h2;
    }
    bf.inserted += 1;
    was_present = all_set;
    return 0;
}
