//! A single, isolated DNS capability probe.

mod error;
mod model;
mod resolver;
mod validation;

pub use error::DnsProbeError;
pub use model::{DnsProbeRequest, DnsProbeResult, DnsProtocol};

use std::time::Instant;

use resolver::build_resolver;
use validation::PreparedRequest;

/// Stateless facade that keeps Hickory-specific configuration details out of
/// the UI and FFI layers.
pub struct HickoryDnsProbe;

impl HickoryDnsProbe {
    pub async fn probe(request: DnsProbeRequest) -> Result<DnsProbeResult, DnsProbeError> {
        let prepared = PreparedRequest::from_request(request)?;
        let resolver = build_resolver(&prepared)?;

        let started_at = Instant::now();
        let lookup = resolver
            .lookup(prepared.query_name.clone(), prepared.record_type)
            .await
            .map_err(|error| DnsProbeError::Lookup(error.to_string()))?;

        Ok(DnsProbeResult {
            protocol: prepared.protocol,
            server_ip: prepared.server_ip.to_string(),
            server_port: prepared.server_port,
            server_name: prepared.server_name.map(|name| name.to_string()),
            query_name: prepared.query_name.to_utf8(),
            record_type: prepared.record_type.to_string(),
            response_code: format!("{:?}", lookup.message().response_code),
            latency_ms: started_at.elapsed().as_millis(),
            answers: lookup.answers().iter().map(ToString::to_string).collect(),
            authority_count: lookup.message().authorities.len(),
            additional_count: lookup.message().additionals.len(),
            dnssec_validation_enabled: prepared.dnssec_validate,
        })
    }
}
