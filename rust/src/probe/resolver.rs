use std::{sync::Arc, time::Duration};

use hickory_resolver::{
    Resolver,
    config::{ConnectionConfig, NameServerConfig, ResolveHosts, ResolverConfig, ResolverOpts},
    net::runtime::TokioRuntimeProvider,
};

use super::{DnsProbeError, DnsProtocol, validation::PreparedRequest};

pub(crate) fn build_resolver(
    prepared: &PreparedRequest,
) -> Result<Resolver<TokioRuntimeProvider>, DnsProbeError> {
    let connection = build_connection(prepared);
    let config = ResolverConfig::from_parts(
        None,
        Vec::new(),
        vec![NameServerConfig::new(
            prepared.server_ip,
            true,
            vec![connection],
        )],
    );

    let mut options = ResolverOpts::default();
    options.timeout = Duration::from_millis(prepared.timeout_ms);
    options.attempts = 1;
    options.cache_size = 0;
    options.use_hosts_file = ResolveHosts::Never;
    options.try_tcp_on_error = false;
    options.validate = prepared.dnssec_validate;

    Resolver::builder_with_config(config, TokioRuntimeProvider::default())
        .with_options(options)
        .build()
        .map_err(|error| DnsProbeError::ResolverBuild(error.to_string()))
}

fn build_connection(prepared: &PreparedRequest) -> ConnectionConfig {
    let mut connection = match prepared.protocol {
        DnsProtocol::Udp => ConnectionConfig::udp(),
        DnsProtocol::Tcp => ConnectionConfig::tcp(),
        DnsProtocol::Dot => ConnectionConfig::tls(prepared.server_name.clone().expect("validated")),
        DnsProtocol::Doh => ConnectionConfig::https(
            prepared.server_name.clone().expect("validated"),
            Some(Arc::from(prepared.doh_path.as_deref().expect("validated"))),
        ),
        DnsProtocol::Doq => {
            ConnectionConfig::quic(prepared.server_name.clone().expect("validated"))
        }
    };
    connection.port = prepared.server_port;
    connection
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::DnsProbeRequest;

    #[test]
    fn connection_configuration_preserves_the_custom_port() {
        let mut request = DnsProbeRequest::new(DnsProtocol::Tcp, "127.0.0.1");
        request.server_port = Some(5300);
        let prepared = PreparedRequest::from_request(request).expect("valid request");

        let connection = build_connection(&prepared);

        assert_eq!(connection.port, 5300);
    }

    #[test]
    fn resolver_builds_for_a_valid_request() {
        let prepared =
            PreparedRequest::from_request(DnsProbeRequest::new(DnsProtocol::Udp, "127.0.0.1"))
                .expect("valid request");

        assert!(build_resolver(&prepared).is_ok());
    }
}
