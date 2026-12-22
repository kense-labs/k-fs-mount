# 有限域契约验证

- 实现提交 `fae2d95cee6b53c6e6b03c454caaf6e35ce55e7f`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为最长路径段前缀挂载点查询表，严格按目录段边界匹配挂载根（防止 /var 误匹配 /var2），支持只读标志查询。
- [独立判据及枚举](model.k) 生成 17 个观察值，期望为真的有 9 个，为假的有 8 个。
- 输入边界为注册 /、/var 与 /var/log 后查询 /var2、/var/log/a 与非绝对路径，校验最长段边界匹配与相对路径拒绝。
- 契约文件 SHA-256 为 `75d33c2dcb1f07cc9985968eb6cb536abb122d4201402d24b664a08c2011c00b`。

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

在临时副本把 `if fs_mount_core::is_mount_prefix(mp, path)` 改为 `if starts_with(path, mp)` 后，第 4 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
