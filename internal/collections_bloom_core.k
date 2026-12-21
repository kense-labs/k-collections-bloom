namespace collections_bloom_core;
import std;

inline fn hash_pair(s: const u8[:]) -> u64, u64 {
    var h1: u64 = 1469598103934665603;
    var h2: u64 = 5381;
    for i in s.len {
        let c = s[i] as u64;
        h1 = (h1 ^ c) * 1099511628211;
        h2 = ((h2 << 5) + h2) ^ c;
    }
    return h1, (h2 | 1);
}

inline fn set_bit(bits: u64[4]&, pos: i64) {
    let word = (pos >> 6) & 3;
    let bit = (pos & 63) as u64;
    bits[word] |= (1 as u64) << bit;
}

inline fn get_bit(bits: const u64[4]&, pos: i64) -> bool {
    let word = (pos >> 6) & 3;
    let bit = (pos & 63) as u64;
    return ((bits[word] >> bit) & 1) != 0;
}
