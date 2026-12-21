# 布隆过滤器接口草案

建议导入名为 `collections_bloom`。以下为讨论用伪签名，未承诺 K ABI。

```text
add_key(bf: BloomFilter&, key: const u8[:]) -> i64
may_contain(bf: BloomFilter&, key: const u8[:], present: bool&) -> i64
add_and_check(bf: BloomFilter&, key: const u8[:], was_present: bool&) -> i64
merge(dst: BloomFilter&, src: BloomFilter&) -> i64
bit_count(bf: BloomFilter&) -> i64
is_empty(bf: BloomFilter&) -> bool
clear(bf: BloomFilter&)
bloom_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 元素序列与操作，首个夹具使用「为布隆过滤器构造最小有效元素序列与操作，调用 may_contain。对照组覆盖空集、重复键与相同哈希」 |
| 成功 | 返回查询结果和容器状态，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。非法操作不得破坏已有元素 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
