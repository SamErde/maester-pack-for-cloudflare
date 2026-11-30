For each discovered zone, the origin SSL/TLS mode should be at least `full`. `full` encrypts the origin connection but does not validate the origin certificate; `strict` provides certificate validation. This reads the zone setting, which may be affected by Automatic SSL/TLS or hostname configuration rules.

#### Remediation action

Configure an HTTPS-capable origin, then select **Full** or **Full (strict)** in Cloudflare's SSL/TLS settings. Prefer Full (strict) when the origin has a valid matching certificate.

#### Related links

- [SSL/TLS encryption modes](https://developers.cloudflare.com/ssl/origin-configuration/ssl-modes/)
- [Full (strict)](https://developers.cloudflare.com/ssl/origin-configuration/ssl-modes/full-strict/)

<!--- Results --->
%TestResult%
