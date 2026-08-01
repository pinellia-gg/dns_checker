#[derive(Debug, thiserror::Error)]
pub enum DnsProbeError {
    #[error("invalid probe request: {0}")]
    InvalidRequest(String),
    #[error("could not create Hickory resolver: {0}")]
    ResolverBuild(String),
    #[error("DNS lookup failed: {0}")]
    Lookup(String),
}

impl DnsProbeError {
    pub(crate) const fn code(&self) -> &'static str {
        match self {
            Self::InvalidRequest(_) => "invalid_request",
            Self::ResolverBuild(_) => "resolver_build_failed",
            Self::Lookup(_) => "lookup_failed",
        }
    }
}
