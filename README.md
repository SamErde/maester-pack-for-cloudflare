# Maester Pack for Cloudflare

This is an unpublished proof-of-concept [Maester Pack](https://maester.dev/docs/next/packs/) for one Cloudflare zone. It uses a pack-owned `Invoke-CloudflareAPIRequest` helper and a `SE.CF.Api` connector. The helper permits only read-only GET requests for the connected zone's settings and DNSSEC state.

## Checks

| ID | Zone-level API value that passes | Permission |
| --- | --- | --- |
| `MP.SE.CF.1001` Always Use HTTPS | `always_use_https = on` | Zone Settings Read |
| `MP.SE.CF.1002` Origin SSL/TLS mode | `ssl = full`, `strict`, or `origin_pull` | Zone Settings Read |
| `MP.SE.CF.1003` Minimum visitor TLS | `min_tls_version = 1.2` or `1.3` | Zone Settings Read |
| `MP.SE.CF.1004` TLS 1.3 | `tls_1_3 = on` or `zrt` | Zone Settings Read |
| `MP.SE.CF.1005` DNSSEC | `status = active` | DNS Read |

Use a Cloudflare API token scoped to the selected zone with **Zone Settings Read** and **DNS Read**. The first four checks read zone settings. The DNSSEC check assumes Cloudflare is authoritative for the selected zone. Do not use its result for partial, secondary, or multi-signer DNS setups without additional applicability logic.

These checks report the zone-level values returned by the Cloudflare API. They do not prove the effective behavior of every hostname: configuration rules can affect origin SSL/TLS mode, per-hostname settings can affect minimum TLS, and the HTTPS check does not send a live HTTP request. Full mode passes the pack's minimum requirement but does not validate the origin certificate. TLS 1.3 `zrt` passes the TLS 1.3 check but also enables 0-RTT, which needs a separate replay-risk review.

## Run from the pack folder

Use Maester 3.0 or newer. The connector accepts a 32-character Cloudflare Zone ID and an API token. Keep the token out of source files and `maester-config.json`.

```powershell
Test-MtPack -Path .

# The first development run registers the local pack connector; its tests skip until connected.
Invoke-MtTest -Path .

$env:MAESTER_SE_CF_API_APITOKEN = '<zone-scoped-token>'
Connect-Maester -Service SE.CF.Api -ServiceSetting @{ ZoneId = '<32-character-zone-id>' }
Invoke-MtTest -Path .

Disconnect-Maester
Remove-Item Env:MAESTER_SE_CF_API_APITOKEN
```

Alternatively, pass `ApiToken` in `-ServiceSetting`. Maester keeps the connection state in the PowerShell session. The connector checks that the token and Zone ID were supplied; the tests make the read requests and report API or authentication problems as errors.

## Scope and next steps

No Cloudflare write request is implemented. A later version can make Zone ID optional and enumerate every zone visible to the token; that will also require **Zone Read** permission, pagination, and a decision about per-zone result identity. WAF coverage needs account and zone ruleset evaluation, including scopes, overrides, and skips, before it can be scored reliably.
