# Maester Pack for Cloudflare

**Security Assessment for Cloudflare** is an independent, MIT-licensed [Maester Pack](https://maester.dev/docs/next/packs/) for read-only checks of a Cloudflare account. This development version is **unreleased**. It requires Maester 3.0. Synthetic tests pass with the stable 3.0.0 module; a live read-only run remains a release gate.

The pack uses its own `Invoke-CloudflareAPIRequest` helper and `SE.CF.Api` connector. A run selects one account. Zone and R2 bucket discovery cover all resources visible to the token by default. `ZoneId` and `BucketName` optionally limit the results after discovery. Results from the account, zone, R2, and WAF families run independently: a missing permission produces an error in the affected family, not a passing row.

## Checks

| IDs | Scope | Assessment |
| --- | --- | --- |
| `MP.SE.CF.1001`–`1005` | Each zone | Always Use HTTPS, origin SSL/TLS Full or stronger, minimum TLS 1.2 or higher, TLS 1.3 on or zrt, DNSSEC active for full zones |
| `MP.SE.CF.1006` | Account | Enforce two-factor authentication for account members |
| `MP.SE.CF.1007` | Each accepted member | Cloudflare two-factor authentication enabled |
| `MP.SE.CF.1008` | Each account-owned token | Expiry, maximum lifetime, and inactivity within configured limits |
| `MP.SE.CF.1009`–`1010` | Each R2 bucket | Public r2.dev endpoint and enabled custom domains |
| `MP.SE.CF.1011`–`1012` | Account and each zone | Cloudflare Managed Ruleset deployment and coverage caveats |

Each check's Markdown guide describes its findings, applicability, and remediation. Public R2 exposure is **Investigate** by default or **Fail** under `SeCf.R2MustBePrivate`. Conditional WAF rules, skips, or overrides are **Investigate** because the API configuration alone does not prove effective protection for all requests. A missing account-level WAF deployment is not a failure if zones deploy the ruleset; zone rows evaluate both levels. The Cloudflare Managed Ruleset is plan-dependent, and Free zones are not applicable to that specific ruleset.

## Connect and run

Public edge checks skip internal DNS zones because those zones do not serve public HTTP traffic. Install the validated pack before connecting its service in a fresh PowerShell session.

Create an API token with read permissions listed in [discovery and permissions](docs/discovery-permissions.md). Use the narrowest resource scope that still covers the account and every zone you intend to assess. Keep the token out of source files and `maester-config.json`.

```powershell
Test-MtPack -Path .
Install-MtPack . -Scope User

$env:MAESTER_SE_CF_API_APITOKEN = Read-Host 'Cloudflare API token' -MaskInput
Connect-Maester -Service SE.CF.Api -ServiceSetting @{ AccountId = '<32-character-account-id>' }
Invoke-MtTest -Path .

Disconnect-Maester
Remove-Item Env:MAESTER_SE_CF_API_APITOKEN
```

For a focused run, add `ZoneId` or `BucketName` to `-ServiceSetting`. Those filters affect only the corresponding resource family. `ApiToken` can also be supplied in `-ServiceSetting` but may be retained in shell history. The connector requires an explicit account ID and does not infer one from a zone or token.

Pack settings, set through Maester configuration, are `SeCf.DashboardSsoEnforced` (default `false`), `SeCf.TokenMaxLifetimeDays` (365), `SeCf.TokenInactivityDays` (90), and `SeCf.R2MustBePrivate` (default `false`). Set the SSO flag only when dashboard SSO is enforced for the assessed members; then the Cloudflare-native 2FA checks are not applicable and MFA must be verified at the identity provider.

## Limits and release status

The helper allows only GET calls to known account, discovered-zone, R2, and managed WAF endpoints. Successful responses are cached for the Maester connection. The token may see only a subset of zones, buckets, or account-owned tokens: Cloudflare's account token list can be limited to tokens created by the caller. The report is an assessment of the token-visible inventory, not proof of complete account coverage. R2 Worker routes and WAF request simulation are outside these checks.

The pack is not tagged or submitted to the Maester Packs index. See the [live validation guide](docs/live-validation.md), [first release procedure](docs/release.md), and [issue #1](https://github.com/SamErde/maester-pack-for-cloudflare/issues/1) for the remaining gates.
