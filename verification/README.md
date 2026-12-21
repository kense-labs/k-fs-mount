# 有限域契约验证

- 实现提交 `5b6be7d98f556522d8a0812f5230825242d97b2f`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为最长路径段前缀挂载点查询表，严格按目录段边界匹配挂载根（防止 /var 误匹配 /var2），支持只读标志查询。
- [独立判据及枚举](model.k) 生成 16 个观察值，期望为真的有 8 个，为假的有 8 个。
- 输入边界为注册 /、/var 与 /var/log 后查询 /var2、/var/log/a 与非绝对路径，校验最长段边界匹配与相对路径拒绝。
- 契约文件 SHA-256 为 `d66ec503aa635e890d4114b30e892b2dfc16febee64077f650e0ed52b80daa3a`。

## 结果

```text
states: 31 generated, 16 distinct, 0 left on queue, depth 2
actions (times enabled): Done=15 Evaluate=15
VERDICT: PASS
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if fs_mount_core::is_mount_prefix(mp, path)` 改为 `if starts_with(path, mp)` 后，第 4 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
