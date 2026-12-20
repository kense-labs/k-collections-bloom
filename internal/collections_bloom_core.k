namespace collections_bloom_core;
import std;

fn hash1(s: const u8[:]) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in s.len {
        h ^= s[i] as u64;
        h *= 1099511628211;
    }
    return h;
}

fn hash2(s: const u8[:]) -> u64 {
    var h: u64 = 5381;
    for i in s.len {
        h = ((h << 5) + h) ^ (s[i] as u64);
    }
    return h | 1;
}

fn set_bit(bits: u64[4]&, pos: i64) {
    let word = (pos >> 6) & 3;
    let bit = (pos & 63) as u64;
    bits[word] |= (1 as u64) << bit;
}

fn get_bit(bits: u64[4], pos: i64) -> bool {
    let word = (pos >> 6) & 3;
    let bit = (pos & 63) as u64;
    return ((bits[word] >> bit) & 1) != 0;
}
