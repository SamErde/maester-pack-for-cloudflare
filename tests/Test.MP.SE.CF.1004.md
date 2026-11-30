For each discovered public zone, TLS 1.3 should be enabled. Internal DNS zones are not applicable because they do not serve public HTTP traffic. Cloudflare reports `on` or `zrt` when it is enabled. `zrt` also turns on 0-RTT, which has a separate replay-risk decision; this check does not assess whether 0-RTT is appropriate.

#### Remediation action

Enable TLS 1.3 for the zone. Review 0-RTT separately before using `zrt`.

#### Related links

- [TLS 1.3](https://developers.cloudflare.com/ssl/edge-certificates/additional-options/tls-13/)
- [0-RTT](https://developers.cloudflare.com/speed/optimization/protocol/0-rtt-connection-resumption/)

<!--- Results --->
%TestResult%
