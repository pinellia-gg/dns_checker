# DNS Checker

[简体中文](README.zh-CN.md)

A Flutter desktop application for testing the reachability and response latency of public DNS resolvers in bulk. Resolver information comes from the public DNSCrypt `dnscrypt-resolvers` list, and test queries are sent directly to the selected DNS services.

> This project is intended for network diagnostics and comparison. It makes no promise about the privacy, security, availability, or performance of any DNS provider.

## Use (Windows)

1. Download and extract the latest Windows release from [Releases](https://github.com/pinellia-gg/dns_checker/releases).
2. Open the extracted folder and double-click `dns_checker.exe`. Keep `dns_checker_core.dll` in the same folder as the executable.
3. Select the DNS protocols to test, adjust the domain, timeout, thread count, or attempts if needed, then start the test. The results table shows the response latency and failure rate for each resolver.

DNS Checker includes a resolver list, so you can start your first test without waiting for a download. Use a domain you own or are authorized to query, and avoid sensitive domains.

![DNS Checker main window](assets/screenshots/main_screenshot_en.png)

## Features

- Load a public DNS resolver list and test resolver response latency in bulk.
- The current UI supports UDP, TCP, and DNS-over-HTTPS (DoH) tests.
- Configure the query domain, per-request timeout, concurrency, and number of attempts.
- Filter resolvers by the `No-log` and `No-filter` attributes declared in the resolver list.
- The Rust native core also implements DNS-over-TLS (DoT), DNS-over-QUIC (DoQ), and optional DNSSEC validation. These capabilities are not yet wired into the main UI. See the [Rust core documentation](rust/README.md).

## Supported targets

The native FFI bridge supports desktop platforms only. This repository includes Flutter runners for Windows and Linux; Windows is the currently documented build target. The Android and Web directories are Flutter project scaffolding and do not indicate currently supported or releasable targets.

## Quick start (Windows)

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install/windows/desktop) 3.12 or later.
- [Rust stable](https://www.rust-lang.org/tools/install).
- The Visual Studio C++ toolchain required for Flutter Windows desktop development.

### Build and run a release package

```powershell
flutter pub get

Push-Location rust
cargo build --release --locked
Pop-Location

flutter build windows --release
Copy-Item rust\target\release\dns_checker_core.dll build\windows\x64\runner\Release\

.\build\windows\x64\runner\Release\dns_checker.exe
```

`dns_checker_core.dll` must be placed beside the Windows executable; otherwise the application cannot load the native DNS core. The same rule applies to development builds: use the DLL matching the build configuration.

For Linux, build the `rust` directory to produce `libdns_checker_core.so` and distribute it with the application bundle. Build instructions, tests, and the C ABI for the native core are in [rust/README.md](rust/README.md).

## Use and local data

At startup, DNS Checker loads the cached resolver list. On first launch, or if either the list or its signature file is missing, it copies both files from the bundled [DNSCrypt resolver lists](https://github.com/DNSCrypt/dnscrypt-resolvers) to the local cache.

If there is no record of a successful download or the last one was more than 24 hours ago, DNS Checker checks for updates in the background at startup. **Background updates take effect on the next launch.** They leave your selections, running tests, and results untouched. If the update fails, you can keep using the loaded list.

The application stores the following local files relative to its **current working directory**. They are ignored by Git:

| Path | Contents |
| --- | --- |
| `config.json` | Query domain, timeout, concurrency, filters, and the last-update record |
| `data/dnscrypt-resolvers/` | Cached DNSCrypt resolver list (`public-resolvers.md`) and signature (`public-resolvers.md.minisig`) |

To reset the list, close DNS Checker and delete `data/dnscrypt-resolvers/`. The next launch restores the bundled copy. Delete `config.json` as well to reset your settings and update history. Do not commit a `config.json` that contains your personal test settings.

## Privacy notice

This section describes the network and local-data behavior of the current code version to help users assess risk before running it. It is not a privacy policy for third-party DNS providers.

### What the application does not do

- The current code contains no account system, advertising SDK, analytics/telemetry SDK, or project-operated backend.
- Release builds do not write test logs to files. Debug builds emit logs to the debug console.

### Services the application contacts

1. **Resolver list updates** can start before you run a test. DNS Checker requests the list and its signature from `raw.githubusercontent.com`. If the download fails, it tries `download.dnscrypt.info` and then `cdn.jsdelivr.net`. Each service contacted can see your IP address, the time of access, and standard HTTPS request metadata.
2. **DNS test requests:** The application sends your chosen query domain, and the connection's source IP and timing, directly to every DNS provider under test. Providers may also observe connection metadata at the network layer. UDP/TCP DNS is generally unencrypted; DoH uses HTTPS, but the connected DoH provider can still see the query and connection metadata.
3. **Local storage** includes the query domain and test preferences in `config.json` and the cached resolver list in `data/`. The application does not upload or synchronize these files.

### Important limitations

- `No-log` and `No-filter` are attributes declared by the upstream resolver list. This project cannot verify a provider's operating practices, so the labels are not a privacy or censorship-circumvention guarantee.
- The current version downloads the list's signature file but **does not verify that signature in the application**. Treat the list as third-party network data and independently verify its source and integrity for sensitive uses.
- Do not test with domains that contain personal, internal, or other sensitive information. Prefer a domain you own or are explicitly authorized to use.

## Development and tests

```powershell
flutter analyze
flutter test

Push-Location rust
cargo fmt --check
cargo test --locked
Pop-Location
```

Project layout:

| Path | Purpose |
| --- | --- |
| `lib/` | Flutter UI, configuration, resolver-data handling, and FFI calls |
| `rust/` | Hickory-based DNS transport core |
| `test/` | Dart tests |
| `rust/tests/` | Rust transport-layer tests |

## Contributing

Bug reports, suggestions, and documentation corrections are welcome through [Issues](https://github.com/pinellia-gg/dns_checker/issues). Before submitting a change, please run the checks in “Development and tests” where possible, and do not commit `config.json`, downloaded data, build artifacts, or credentials.

## License

DNS Checker is released under the [MIT License](LICENSE).

The bundled resolver list and signature are an unmodified snapshot of the [DNSCrypt resolver lists](https://github.com/DNSCrypt/dnscrypt-resolvers), maintained by Frank Denis and contributors. These files are licensed under [CC BY 4.0](assets/dnscrypt-resolvers/LICENSE.txt).
