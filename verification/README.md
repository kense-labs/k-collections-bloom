# 有限域契约验证

- 实现提交 `9b236819e9f62aac1b615113d0cafd68723cd505`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为256 位双哈希布隆过滤器，支持 1..5 轮独立位探针，严格保证已插入元素零假阴性并记录置位数。
- [独立判据及枚举](model.k) 生成 17 个观察值，期望为真的有 7 个，为假的有 10 个。
- 输入边界为插入 6 个键后在探针数 3 下查询 10 个已插入与未插入键及空键，校验零假阴性与位数组单调性。
- 契约文件 SHA-256 为 `c85e11c7f91fab7a727fa427716d493b1065390c40b31675bfe95ebf70ff4141`。

## 结果

```text
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
states: 35 generated, 18 distinct, 0 left on queue, depth 2
actions (times enabled): Done=17 Evaluate=17
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        let pos = (h & 255) as i64;
        if !collections_bloom_core::get_bit(bf.bits, pos) {
            present = false;` 改为 `        let pos = (h & 255) as i64;
        if collections_bloom_core::get_bit(bf.bits, pos) {
            present = false;` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
