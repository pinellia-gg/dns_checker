use std::{net::IpAddr, str::FromStr, sync::Arc};

use hickory_resolver::proto::rr::{Name, RecordType};

use super::{DnsProbeError, DnsProbeRequest, DnsProtocol};

pub(crate) const DEFAULT_DOH_PATH: &str = "/dns-query";

/// Validated, normalized input consumed only by the resolver layer.
#[derive(Debug)]
pub(crate) struct PreparedRequest {
    pub(crate) protocol: DnsProtocol,
    pub(crate) server_ip: IpAddr,
    pub(crate) server_port: u16,
    pub(crate) server_name: Option<Arc<str>>,
    pub(crate) doh_path: Option<String>,
    pub(crate) query_name: Name,
    pub(crate) record_type: RecordType,
    pub(crate) timeout_ms: u64,
    pub(crate) dnssec_validate: bool,
}

impl PreparedRequest {
    pub(crate) fn from_request(request: DnsProbeRequest) -> Result<Self, DnsProbeError> {
        let server_ip = request.server_ip.parse::<IpAddr>().map_err(|_| {
            DnsProbeError::InvalidRequest("server_ip must be a literal IPv4 or IPv6 address".into())
        })?;

        let server_port = request
            .server_port
            .unwrap_or(request.protocol.default_port());
        if server_port == 0 {
            return Err(DnsProbeError::InvalidRequest(
                "server_port must be between 1 and 65535".into(),
            ));
        }
        if request.timeout_ms == 0 || request.timeout_ms > 60_000 {
            return Err(DnsProbeError::InvalidRequest(
                "timeout_ms must be between 1 and 60000".into(),
            ));
        }

        let server_name = trim_non_empty(request.server_name);
        if request.protocol.requires_server_name() && server_name.is_none() {
            return Err(DnsProbeError::InvalidRequest(format!(
                "server_name is required for {:?} so TLS certificate validation and SNI are correct",
                request.protocol
            )));
        }

        let doh_path = match request.protocol {
            DnsProtocol::Doh => {
                let path =
                    trim_non_empty(request.doh_path).unwrap_or_else(|| DEFAULT_DOH_PATH.to_owned());
                if !path.starts_with('/') {
                    return Err(DnsProbeError::InvalidRequest(
                        "doh_path must begin with '/'".into(),
                    ));
                }
                Some(path)
            }
            _ => None,
        };

        let raw_name = request.query_name.trim();
        if raw_name.is_empty() {
            return Err(DnsProbeError::InvalidRequest(
                "query_name must not be empty".into(),
            ));
        }
        let query_name = if raw_name.ends_with('.') {
            raw_name.to_owned()
        } else {
            format!("{raw_name}.")
        };
        let query_name = Name::from_ascii(query_name).map_err(|error| {
            DnsProbeError::InvalidRequest(format!("invalid query_name: {error}"))
        })?;

        let record_type_text = request.record_type.trim().to_ascii_uppercase();
        let record_type = RecordType::from_str(&record_type_text).map_err(|_| {
            DnsProbeError::InvalidRequest(format!(
                "unsupported record_type: {}",
                request.record_type
            ))
        })?;

        Ok(Self {
            protocol: request.protocol,
            server_ip,
            server_port,
            server_name: server_name.map(Arc::from),
            doh_path,
            query_name,
            record_type,
            timeout_ms: request.timeout_ms,
            dnssec_validate: request.dnssec_validate,
        })
    }
}

fn trim_non_empty(value: Option<String>) -> Option<String> {
    value.and_then(|value| {
        let trimmed = value.trim();
        (!trimmed.is_empty()).then(|| trimmed.to_owned())
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn encrypted_protocols_require_a_server_name() {
        for protocol in [DnsProtocol::Doh, DnsProtocol::Dot, DnsProtocol::Doq] {
            let error = PreparedRequest::from_request(DnsProbeRequest::new(protocol, "1.1.1.1"))
                .expect_err("encrypted probes need a TLS server name");
            assert_eq!(error.code(), "invalid_request");
            assert!(error.to_string().contains("server_name"));
        }
    }

    #[test]
    fn normalizes_name_record_type_and_default_port() {
        let mut request = DnsProbeRequest::new(DnsProtocol::Udp, "127.0.0.1");
        request.query_name = "Example.COM".into();
        request.record_type = "aaaa".into();

        let prepared = PreparedRequest::from_request(request).expect("valid request");

        assert_eq!(prepared.server_port, 53);
        assert_eq!(prepared.query_name.to_utf8(), "Example.COM.");
        assert_eq!(prepared.record_type, RecordType::AAAA);
    }

    #[test]
    fn doh_uses_default_path_and_rejects_invalid_path() {
        let mut valid = DnsProbeRequest::new(DnsProtocol::Doh, "1.1.1.1");
        valid.server_name = Some("cloudflare-dns.com".into());
        let prepared = PreparedRequest::from_request(valid).expect("valid DoH request");
        assert_eq!(prepared.doh_path.as_deref(), Some(DEFAULT_DOH_PATH));

        let mut invalid = DnsProbeRequest::new(DnsProtocol::Doh, "1.1.1.1");
        invalid.server_name = Some("cloudflare-dns.com".into());
        invalid.doh_path = Some("dns-query".into());
        assert!(matches!(
            PreparedRequest::from_request(invalid),
            Err(DnsProbeError::InvalidRequest(message)) if message.contains("begin with")
        ));
    }

    #[test]
    fn rejects_invalid_endpoint_and_timeout() {
        let invalid_ip = DnsProbeRequest::new(DnsProtocol::Udp, "not-an-ip");
        assert!(matches!(
            PreparedRequest::from_request(invalid_ip),
            Err(DnsProbeError::InvalidRequest(message)) if message.contains("literal")
        ));

        let mut invalid_timeout = DnsProbeRequest::new(DnsProtocol::Udp, "127.0.0.1");
        invalid_timeout.timeout_ms = 0;
        assert!(matches!(
            PreparedRequest::from_request(invalid_timeout),
            Err(DnsProbeError::InvalidRequest(message)) if message.contains("timeout_ms")
        ));
    }
}
