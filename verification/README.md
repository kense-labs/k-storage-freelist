# 有限域契约验证

- 实现提交 `dd9c81e87be58ca0340d87eda85713bcde05be49`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为空闲页列表分配器，优先复用回收链表页，否则递增高水位页号，校验页位图防重复分配与容量耗尽保护。
- [独立判据及枚举](model.k) 生成 27 个观察值，期望为真的有 18 个，为假的有 9 个。
- 输入边界为总页上限 1..3、高水位 0..3 与回收空闲栈深度 0..2 共 36 组页分配状态。
- 契约文件 SHA-256 为 `e7800808442d1e9a90b2a62c53bf15557bc1ffde7d3209ee3143ddea72cf0fd1`。

## 结果

```text
states: 53 generated, 27 distinct, 0 left on queue, depth 2
actions (times enabled): Done=26 Evaluate=26
VERDICT: PASS
states: 55 generated, 28 distinct, 0 left on queue, depth 2
actions (times enabled): Done=27 Evaluate=27
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        if pid < 0 || pid >= fl.max_pages || fl.used[pid] {` 改为 `        if pid < 0 || pid >= fl.max_pages {` 后，第 5 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
