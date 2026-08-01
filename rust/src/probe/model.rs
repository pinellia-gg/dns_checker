use serde::{Deserialize, Serialize};

const DEFAULT_QUERY_NAME: &str = "example.com.";
const DEFAULT_RECORD_TYPE: &str = "A";
const DEFAULT_TIMEOUT_MS: u64 = 3_000;

/// DNS transports implemented by Hickory in this crate.
///
/// ODoH and DNSCrypt are intentionally not included: Hickory does not implement
/// those protocols and they require dedicated clients or proxies.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum DnsProtocol {
    Udp,
    Tcp,
    Doh,
    Dot,
    Doq,
}

impl DnsProtocol {
    pub const fn default_port(self) -> u16 {
        match self {
            Self::Udp | Self::Tcp => 53,
            Self::Doh | Self::Doq => 443,
            Self::Dot => 853,
        }
    }

    pub(crate) const fn requires_server_name(self) -> bool {
        matches!(self, Self::Doh | Self::Dot | Self::Doq)
    }
}

/// One isolated DNS capability check.
///
/// `server_ip` is an IP address rather than a hostname on purpose: the probe
/// must not use the system resolver to discover the server before measuring it.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct DnsProbeRequest {
    pub protocol: DnsProtocol,
    pub server_ip: String,
    #[serde(default)]
    pub server_port: Option<u16>,
    #[serde(default)]
    pub server_name: Option<String>,
    #[serde(default)]
    pub doh_path: Option<String>,
    #[serde(default = "default_query_name")]
    pub query_name: String,
    #[serde(default = "default_record_type")]
    pub record_type: String,
    #[serde(default = "default_timeout_ms")]
    pub timeout_ms: u64,
    #[serde(default)]
    pub dnssec_validate: bool,
}

impl DnsProbeRequest {
    pub fn new(protocol: DnsProtocol, server_ip: impl Into<String>) -> Self {
        Self {
            protocol,
            server_ip: server_ip.into(),
            server_port: None,
            server_name: None,
            doh_path: None,
            query_name: default_query_name(),
            record_type: default_record_type(),
            timeout_ms: default_timeout_ms(),
            dnssec_validate: false,
        }
    }
}

/// Serializable result intended for UI rendering and persistence.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct DnsProbeResult {
    pub protocol: DnsProtocol,
    pub server_ip: String,
    pub server_port: u16,
    pub server_name: Option<String>,
    pub query_name: String,
    pub record_type: String,
    pub response_code: String,
    pub latency_ms: u128,
    pub answers: Vec<String>,
    pub authority_count: usize,
    pub additional_count: usize,
    pub dnssec_validation_enabled: bool,
}

fn default_query_name() -> String {
    DEFAULT_QUERY_NAME.to_owned()
}

fn default_record_type() -> String {
    DEFAULT_RECORD_TYPE.to_owned()
}

const fn default_timeout_ms() -> u64 {
    DEFAULT_TIMEOUT_MS
}
