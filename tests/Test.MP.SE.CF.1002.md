For each discovered public zone, the origin SSL/TLS mode should be at least `full`. Internal DNS zones are not applicable because they do not serve public HTTP traffic. In Full mode, Cloudflare uses HTTPS to the origin for HTTPS visitor requests and HTTP for HTTP visitor requests. Full accepts an unverified origin certificate. Full (strict) validates the certificate for HTTPS origin connections. The pack also accepts `origin_pull` (Strict, SSL-Only Origin Pull). This reads the zone setting, which may be affected by Automatic SSL/TLS or hostname configuration rules.

#### Remediation action

Configure an HTTPS-capable origin, then select **Full** or **Full (strict)** in Cloudflare's SSL/TLS settings. Prefer Full (strict) when the origin has a valid matching certificate.

#### Related links

- [SSL/TLS encryption modes](https://developers.cloudflare.com/ssl/origin-configuration/ssl-modes/)
- [Full mode](https://developers.cloudflare.com/ssl/origin-configuration/ssl-modes/full/)
- [Full (strict)](https://developers.cloudflare.com/ssl/origin-configuration/ssl-modes/full-strict/)

<!--- Results --->
%TestResult%
