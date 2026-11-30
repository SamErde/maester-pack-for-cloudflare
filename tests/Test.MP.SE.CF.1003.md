For each discovered public zone, the minimum visitor TLS version should be at least TLS 1.2. Internal DNS zones are not applicable because they do not serve public HTTP traffic. This is a baseline choice for this pack; legacy clients that require TLS 1.0 or 1.1 would be unable to connect. Per-hostname minimum TLS settings may override the zone value.

#### Remediation action

Set the zone's **Minimum TLS Version** to **TLS 1.2** or higher after reviewing client compatibility.

#### Related links

- [Minimum TLS Version](https://developers.cloudflare.com/ssl/edge-certificates/additional-options/minimum-tls/)
- [TLS protocols](https://developers.cloudflare.com/ssl/reference/protocols/)

<!--- Results --->
%TestResult%
