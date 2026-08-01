//! Hickory DNS probe core exposed both to Rust callers and through a small C ABI.
//!
//! The probe deliberately creates a fresh resolver for every request, disables
//! its cache and retries, and uses exactly one configured transport. This makes
//! a successful result evidence for the selected endpoint and protocol instead
//! of a fallback or cached lookup.

mod ffi;
mod probe;

pub use probe::{DnsProbeError, DnsProbeRequest, DnsProbeResult, DnsProtocol, HickoryDnsProbe};

/// Convenience wrapper around [`HickoryDnsProbe::probe`].
pub async fn probe_dns(request: DnsProbeRequest) -> Result<DnsProbeResult, DnsProbeError> {
    HickoryDnsProbe::probe(request).await
}
