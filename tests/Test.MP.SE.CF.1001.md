For each discovered public zone, Cloudflare's Always Use HTTPS setting should be `on`. Internal DNS zones are not applicable because they do not serve public HTTP traffic. This reads the zone setting; it does not test live redirects or hostname-specific behavior.

#### Remediation action

In Cloudflare, enable **SSL/TLS > Edge Certificates > Always Use HTTPS** for the zone. Confirm that the zone has an active edge certificate and that the SSL/TLS mode is not `off`.

#### Related links

- [Always Use HTTPS](https://developers.cloudflare.com/ssl/edge-certificates/additional-options/always-use-https/)

<!--- Results --->
%TestResult%
