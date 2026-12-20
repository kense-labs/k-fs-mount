# k-fs-mount

K0118 · 挂载信息查询 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

最长路径段前缀挂载点查询表，严格按目录段边界匹配挂载根（防止 /var 误匹配 /var2），支持只读标志查询。

## 架构与安装

根门面 [`fs_mount.k`](fs_mount.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import fs_mount;`：

```sh
k add kense-labs/k-fs-mount --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](fs_mount.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：注册 /、/var 与 /var/log 后查询 /var2、/var/log/a 与非绝对路径，校验最长段边界匹配与相对路径拒绝。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
