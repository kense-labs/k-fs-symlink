# k-fs-symlink

K0113 · 符号链接解析 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

有界符号链接解析器，支持链式跳转、跳数上限与环路检测，超限时显式报错且不输出残缺目标。

## 架构与安装

根门面 [`fs_symlink.k`](fs_symlink.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import fs_symlink;`：

```sh
k add kense-labs/k-fs-symlink --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](fs_symlink.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：配置 3 跳链 a->b->c->file 与 2 跳环 loop1<->loop2，枚举最大跳数 0..4 与起点，验证精确跳数判定与环路拒绝。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
