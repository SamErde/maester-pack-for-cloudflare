For each discovered full, Cloudflare-authoritative zone, DNSSEC should report `active`. `pending` means Cloudflare has yet to confirm the expected DS record at the parent. Check the delegation before changing it. Partial, secondary, and internal zones are Not Applicable. Multi-signer setups need separate applicability assessment.

#### Remediation action

Enable DNSSEC in Cloudflare and complete the DS-record step at the registrar. Verify that Cloudflare reports `active` before treating the zone as protected.

#### Related links

- [DNSSEC](https://developers.cloudflare.com/dns/dnssec/)
- [DNSSEC states](https://developers.cloudflare.com/dns/dnssec/dnssec-states/)

<!--- Results --->
%TestResult%
