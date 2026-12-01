For a full, Cloudflare-authoritative zone, DNSSEC should report `active`. A `pending` status means Cloudflare has yet to confirm the expected DS record at the parent. Partial and internal zones are Not Applicable.

For a secondary zone, the check reports **Investigate** with the observed DNSSEC status and signing mode. A true `dnssec_presigned` or `dnssec_multi_signer` flag identifies that mode even when the other flag is absent. If both are true, the flags conflict. If both are false and DNSSEC is active, the configuration is consistent with live signing. Other combinations leave the mode undetermined. A failed DNSSEC read is an **Error**.

#### Remediation action

For a full zone, check the delegation, enable DNSSEC in Cloudflare and complete the DS-record step at the registrar. Verify that Cloudflare reports `active`.

For a secondary zone, check the parent NS delegation to identify which nameservers serve the zone. Match the parent DS to the intended signing key and verify the DNSKEY records and signatures each delegated server actually serves. Compare them with the primary provider's keys for pre-signed transfers, or with both providers' keys for multi-signer. For live signing with a hidden primary, verify that only Cloudflare serves the public delegation and that its DNSKEY matches the DS.

#### Related links

- [DNSSEC](https://developers.cloudflare.com/dns/dnssec/)
- [DNSSEC states](https://developers.cloudflare.com/dns/dnssec/dnssec-states/)
- [DNSSEC for secondary zones](https://developers.cloudflare.com/dns/zone-setups/zone-transfers/cloudflare-as-secondary/dnssec-for-secondary/)

<!--- Results --->
%TestResult%
