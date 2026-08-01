# Hickory DNS probe core

`dns_checker_core` is the Rust transport layer for this Flutter desktop app. It
contains a fresh, single-server Hickory resolver per probe, so a result cannot
come from the OS hosts file, cache, another server, or UDP-to-TCP fallback.

Implemented through Hickory:

- UDP and TCP DNS
- DNS-over-TLS (DoT)
- DNS-over-HTTPS over HTTP/2 (DoH)
- DNS-over-QUIC (DoQ)
- Optional DNSSEC validation (`dnssec_validate: true`)

Not implemented by Hickory and therefore deliberately not exposed by this
library: ODoH and DNSCrypt. Add a dedicated ODoH/DNSCrypt client later rather
than reporting an indirect proxy success as direct server support.

## Rust API

```rust
use dns_checker_core::{probe_dns, DnsProbeRequest, DnsProtocol};

let mut request = DnsProbeRequest::new(DnsProtocol::Dot, "1.1.1.1");
request.server_name = Some("one.one.one.one".into());
request.query_name = "example.com.".into();
request.dnssec_validate = true;

let result = probe_dns(request).await?;
println!("{} ms: {:?}", result.latency_ms, result.answers);
```

`server_name` is mandatory for DoT, DoH, and DoQ: it supplies both TLS SNI and
certificate verification. The default ports are 53 (UDP/TCP), 853 (DoT), and
443 (DoH/DoQ); pass `server_port` only when a server uses a different port.

## Build and test

```powershell
Set-Location rust
cargo test --locked
cargo build --release --locked
```

Windows outputs `target\release\dns_checker_core.dll`. Copy that DLL next to
the Flutter desktop executable (for example
`build\windows\x64\runner\Release\`) before launching the app. The Flutter
wrapper is at `lib/native/dns_hickory_ffi.dart`; a runnable console example is
at `example/hickory_ffi_example.dart`.

The automated suite has no public-DNS dependency. It starts temporary local UDP
and TCP DNS servers and verifies both protocol framing and custom-port routing.

## C ABI

```c
char *dns_checker_probe_json(const char *request_json);
void dns_checker_string_free(char *value);
```

`dns_checker_probe_json` always returns JSON in this envelope shape:

```json
{"ok":true,"result":{"protocol":"dot"},"error":null}
```

On error `ok` is `false` and `error` contains a stable machine-readable code
plus a display message. Every returned pointer must be freed exactly once with
`dns_checker_string_free`.
