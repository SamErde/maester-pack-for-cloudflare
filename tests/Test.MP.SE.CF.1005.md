For the selected Cloudflare-authoritative zone, DNSSEC should report `active`. `pending` means the registrar delegation is not complete. This proof-of-concept check assumes a full Cloudflare DNS setup; partial, secondary, and multi-signer setups need separate applicability logic.

#### Remediation action

Enable DNSSEC in Cloudflare and complete the DS-record step at the registrar. Verify that Cloudflare reports `active` before treating the zone as protected.

#### Related links

- [DNSSEC](https://developers.cloudflare.com/dns/dnssec/)
- [DNSSEC states](https://developers.cloudflare.com/dns/dnssec/dnssec-states/)

<!--- Results --->
%TestResult%
