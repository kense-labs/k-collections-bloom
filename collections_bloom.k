namespace collections_bloom;
import std;
import .internal.collections_bloom_core;

struct BloomFilter {
    k_hashes: i64    = 3,
    inserted: i64    = 0,
    bits:     u64[4] = [0; 4],
}

fn bloom_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "invalid key or hash count";
}

fn add_key(bf: BloomFilter&, key: const u8[:]) -> i64 {
    if key.len == 0 || bf.k_hashes < 1 || bf.k_hashes > 5 { return 1; }
    let h1 = collections_bloom_core::hash1(key);
    let h2 = collections_bloom_core::hash2(key);
    for i in bf.k_hashes {
        let pos = ((h1 + (i as u64) * h2) & 255) as i64;
        collections_bloom_core::set_bit(bf.bits, pos);
    }
    bf.inserted += 1;
    return 0;
}

fn may_contain(bf: BloomFilter&, key: const u8[:], present: bool&) -> i64 {
    present = false;
    if key.len == 0 || bf.k_hashes < 1 || bf.k_hashes > 5 { return 1; }
    let h1 = collections_bloom_core::hash1(key);
    let h2 = collections_bloom_core::hash2(key);
    for i in bf.k_hashes {
        let pos = ((h1 + (i as u64) * h2) & 255) as i64;
        if !collections_bloom_core::get_bit(bf.bits, pos) {
            present = false;
            return 0;
        }
    }
    present = true;
    return 0;
}
