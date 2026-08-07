# DNS Checker

[English](README.md)

一个用于批量测试公共 DNS 解析器连通性与响应延迟的 Flutter 桌面应用。解析器信息来自 DNSCrypt `dnscrypt-resolvers` 公共清单，测试时会直接向所选 DNS 服务发起查询。

> 本项目用于网络诊断和比较，不代表任何 DNS 服务商的隐私、安全性、可用性或性能承诺。

## 使用说明（Windows）

1. 从 [Releases](https://github.com/pinellia-gg/dns_checker/releases) 下载并解压最新 Windows 版本。
2. 打开解压后的文件夹，双击 `dns_checker.exe`。请保留与程序同目录的 `dns_checker_core.dll`。
3. 勾选要测试的 DNS 协议；按需调整查询域名、超时、线程数和测试次数，然后开始测试。结果表会显示各解析器的响应延迟和失败率。

首次开始测试时，程序会自动下载解析器清单。请使用你拥有或明确获授权查询的域名，避免使用敏感域名。

![DNS Checker 主界面](assets/screenshots/main_screenshot_zh.png)

## 功能概览

- 批量读取公共 DNS 解析器清单并测试响应延迟。
- 当前主界面支持 UDP、TCP 和 DNS-over-HTTPS（DoH）测试。
- 可设置查询域名、单次超时、并发数和重复测试次数。
- 可按清单中标示的“无日志（No-log）”和“无内容过滤（No-filter）”属性筛选解析器。
- Rust 原生核心还实现了 DNS-over-TLS（DoT）、DNS-over-QUIC（DoQ）及可选 DNSSEC 校验；这些能力暂未接入主界面。详见 [Rust 核心说明](rust/README.md)。

## 支持范围

原生 FFI 桥接层仅支持桌面端。本仓库目前提供 Windows 与 Linux 的 Flutter runner；Windows 是当前有明确构建说明的目标平台。Android、Web 目录为 Flutter 工程生成内容，不代表当前已支持或可发布的平台。

## 快速开始（Windows）

### 前置条件

- [Flutter SDK](https://docs.flutter.dev/get-started/install/windows/desktop) 3.12 或更高版本。
- [Rust stable](https://www.rust-lang.org/tools/install)。
- Flutter Windows 桌面开发所需的 Visual Studio C++ 工具链。

### 构建并运行 Release 包

```powershell
flutter pub get

Push-Location rust
cargo build --release --locked
Pop-Location

flutter build windows --release
Copy-Item rust\target\release\dns_checker_core.dll build\windows\x64\runner\Release\

.\build\windows\x64\runner\Release\dns_checker.exe
```

`dns_checker_core.dll` 必须与 Windows 可执行文件放在同一目录；否则程序无法加载 DNS 原生核心。开发模式同理，需要使用与构建类型相对应的 DLL。

Linux 构建时，请自行编译 `rust` 目录生成的 `libdns_checker_core.so`，并将它随应用程序包分发。Rust 核心的构建、测试和 C ABI 说明见 [rust/README.md](rust/README.md)。

## 使用与本地数据

首次测试时，程序会下载解析器清单；之后最多每 24 小时检查并更新一次。数据来源为 [DNSCrypt/dnscrypt-resolvers](https://github.com/DNSCrypt/dnscrypt-resolvers) 的 `v3/public-resolvers.md` 及其签名文件。

程序以**当前工作目录**为基础保存以下本地文件，这些内容已被 Git 忽略：

| 路径 | 内容 |
| --- | --- |
| `config.json` | 查询域名、超时、并发数、筛选项和上次更新记录 |
| `data/dnscrypt-resolvers/` | 下载的 DNSCrypt 解析器清单与签名文件 |

删除这两个路径即可清除本地配置和下载的清单；下次测试会重新获取所需数据。不要将包含个人测试配置的 `config.json` 提交到仓库。

## 隐私说明

本节描述当前代码版本的网络与本地数据行为，供用户在运行前评估风险；它不是第三方 DNS 服务商的隐私政策。

### 程序不会做什么

- 当前代码没有账号系统、广告 SDK、分析/遥测 SDK，也没有项目自建服务端。
- Release 构建不会将测试日志写入文件；调试构建的日志会输出至调试控制台。

### 程序会访问哪些服务

1. **解析器清单下载**：首次测试及后续更新时，程序会访问 GitHub 的 `raw.githubusercontent.com` 下载上述公共清单。这会向 GitHub 暴露你的 IP 地址、访问时间及通常的 HTTPS 请求元数据，具体处理方式受 GitHub 的隐私政策约束。
2. **DNS 测试请求**：程序会把你设置的查询域名、测试时间以及网络源 IP 直接发送给每个参与测试的 DNS 服务商。服务商还可能从网络层获取连接元数据。UDP/TCP DNS 查询通常不加密；DoH 使用 HTTPS 传输，但仍会向所连接的 DoH 服务商暴露查询内容与连接元数据。
3. **本地保存**：查询域名和测试偏好会保存在 `config.json`；下载的解析器清单保存在 `data/`。这些文件默认不会上传或同步。

### 重要限制

- “No-log”和“No-filter”是上游解析器清单提供的属性声明，本项目无法验证服务商的实际运营行为，也不构成任何隐私或审查规避保证。
- 当前版本会下载清单的签名文件，但**尚未在程序内验证签名**。请将清单视为来自第三方网络数据，并在敏感场景自行核验来源与完整性。
- 请勿使用包含个人、内部或其他敏感信息的域名进行测试；如需诊断，建议使用你拥有或明确授权的测试域名。

## 开发与测试

```powershell
flutter analyze
flutter test

Push-Location rust
cargo fmt --check
cargo test --locked
Pop-Location
```

项目结构：

| 路径 | 说明 |
| --- | --- |
| `lib/` | Flutter 界面、配置、解析器数据处理与 FFI 调用 |
| `rust/` | 基于 Hickory 的 DNS 传输核心 |
| `test/` | Dart 测试 |
| `rust/tests/` | Rust 传输层测试 |

## 贡献

欢迎通过 [Issues](https://github.com/pinellia-gg/dns_checker/issues) 提交 Bug、建议或文档修正。提交改动前，请尽量运行“开发与测试”中的检查，并避免提交 `config.json`、下载数据、构建产物或任何密钥。

## 许可证

本项目采用 [MIT License](LICENSE) 开源。

解析器清单及其相关声明由其上游项目维护，请同时遵守 [dnscrypt-resolvers](https://github.com/DNSCrypt/dnscrypt-resolvers) 的许可与使用条款。
