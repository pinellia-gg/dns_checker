use std::net::SocketAddr;

use dns_checker_core::{DnsProbeRequest, DnsProtocol, probe_dns};
use hickory_resolver::proto::{
    op::{Message, OpCode},
    rr::{RData, Record, rdata::A},
};
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::{TcpListener, UdpSocket},
};

#[tokio::test]
async fn udp_probe_uses_the_requested_server_and_port() {
    let socket = UdpSocket::bind("127.0.0.1:0")
        .await
        .expect("bind UDP server");
    let address = socket.local_addr().expect("get UDP address");
    tokio::spawn(async move {
        let mut buffer = [0_u8; 2048];
        let (size, peer) = socket.recv_from(&mut buffer).await.expect("receive query");
        let response = dns_response(&buffer[..size]);
        socket
            .send_to(&response, peer)
            .await
            .expect("send response");
    });

    let result = probe_local(DnsProtocol::Udp, address).await;

    assert_eq!(result.protocol, DnsProtocol::Udp);
    assert_eq!(result.server_port, address.port());
    assert_eq!(result.response_code, "NoError");
    assert!(
        result
            .answers
            .iter()
            .any(|answer| answer.contains("192.0.2.55"))
    );
}

#[tokio::test]
async fn tcp_probe_uses_dns_tcp_framing_and_the_requested_port() {
    let listener = TcpListener::bind("127.0.0.1:0")
        .await
        .expect("bind TCP server");
    let address = listener.local_addr().expect("get TCP address");
    tokio::spawn(async move {
        let (mut stream, _) = listener.accept().await.expect("accept connection");
        let length = stream.read_u16().await.expect("read frame length") as usize;
        let mut query = vec![0_u8; length];
        stream.read_exact(&mut query).await.expect("read DNS query");
        let response = dns_response(&query);
        stream
            .write_u16(response.len() as u16)
            .await
            .expect("write frame length");
        stream
            .write_all(&response)
            .await
            .expect("write DNS response");
    });

    let result = probe_local(DnsProtocol::Tcp, address).await;

    assert_eq!(result.protocol, DnsProtocol::Tcp);
    assert_eq!(result.server_port, address.port());
    assert_eq!(result.response_code, "NoError");
    assert!(
        result
            .answers
            .iter()
            .any(|answer| answer.contains("192.0.2.55"))
    );
}

async fn probe_local(
    protocol: DnsProtocol,
    address: SocketAddr,
) -> dns_checker_core::DnsProbeResult {
    let mut request = DnsProbeRequest::new(protocol, address.ip().to_string());
    request.server_port = Some(address.port());
    request.query_name = "probe.test.".into();
    request.timeout_ms = 1_000;
    probe_dns(request).await.expect("probe succeeds")
}

fn dns_response(query_bytes: &[u8]) -> Vec<u8> {
    let query = Message::from_vec(query_bytes).expect("decode request");
    let question = query.queries.first().expect("DNS question").clone();
    let mut response = Message::response(query.id, OpCode::Query);
    response.add_query(question.clone());
    response.add_answer(Record::from_rdata(
        question.name().clone(),
        60,
        RData::A(A::new(192, 0, 2, 55)),
    ));
    response.to_vec().expect("encode response")
}
