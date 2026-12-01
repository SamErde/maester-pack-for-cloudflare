# Maester Pack for Cloudflare®

![Maester Pack for Cloudflare® with an orange orbital grid](assets/banner.jpg)

**Security Assessment for Cloudflare** runs 12 read-only Maester checks against one Cloudflare account. It reports which settings need attention and which resources your token could assess. This independent, [MIT-licensed](LICENSE) community pack was **unreleased and unlisted** at the December 1, 2026 review. Check [GitHub releases](https://github.com/SamErde/maester-pack-for-cloudflare/releases) for subsequent versions. PR #4 completed protected live validation on Maester 3.0.0. The release checklist tracks validation for later revisions. [Live evidence and limits](docs/live-validation.md) · [First release procedure](docs/release.md)

## Run your first assessment

Use Git and PowerShell 7.4 or later. Have your 32-character hexadecimal account ID and a short-lived API token ready. Grant read access to the account and zones you intend to assess. A user-owned token acts with its user's delegated access. An account-owned token can serve as a dedicated integration credential. Either way, check 1008 inventories **account-owned** tokens only. [Permissions by endpoint](docs/discovery-permissions.md)

Start a fresh PowerShell session in a private working directory with room for two new folders. The first holds the unreleased source. The second holds the project configuration, lock file and report. Review the local pack's Medium risk rating and network destination (`api.cloudflare.com`) when Maester asks for approval.

```powershell
$ErrorActionPreference = 'Stop'
Install-Module Maester -RequiredVersion 3.0.0 -Repository PSGallery -Scope CurrentUser
Import-Module Maester -RequiredVersion 3.0.0

git clone --branch main https://github.com/SamErde/maester-pack-for-cloudflare.git
if ($LASTEXITCODE -ne 0) { throw 'Pack checkout failed.' }
$packPath = (Resolve-Path ./maester-pack-for-cloudflare).Path
$validation = Test-MtPack -Path $packPath
if (-not $validation.IsValid -or $validation.Errors -or $validation.Warnings) {
    throw "Pack validation failed: $($validation.Errors + $validation.Warnings -join ', ')"
}

New-Item -ItemType Directory -Path ./cloudflare-assessment | Out-Null
Push-Location ./cloudflare-assessment
try {
    Install-MtPack $packPath -Scope Project
    $settings = @{ AccountId = (Read-Host 'Cloudflare account ID').Trim() }
    $env:MAESTER_SE_CF_API_APITOKEN = Read-Host 'Cloudflare API token' -MaskInput
    Connect-Maester -Service SE.CF.Api -ServiceSetting $settings
    Invoke-Maester -Path . -Pack SE.CF -SkipBuiltIn -NonInteractive
} finally {
    Remove-Item Env:MAESTER_SE_CF_API_APITOKEN -ErrorAction SilentlyContinue
    try { Disconnect-Maester } finally { Pop-Location }
}
```

Open the report in the assessment directory. Keep it private because result rows can identify members, tokens, zones and buckets. To repeat a run, open the existing assessment directory, reconnect and run the installed pack. To focus discovery results, add `ZoneId` or `BucketName` to `$settings` before connecting. Each filter applies to its own resource family after discovery. [Maester Packs](https://maester.dev/docs/packs/)

## Checks

The IDs below share the prefix `MP.SE.CF.`. Each link opens the check's interpretation and remediation guide.

| Scope | Checks |
| --- | --- |
| Public zone settings | [1001 Always Use HTTPS](tests/Test.MP.SE.CF.1001.md), [1002 origin TLS Full or stronger](tests/Test.MP.SE.CF.1002.md), [1003 minimum visitor TLS 1.2](tests/Test.MP.SE.CF.1003.md), [1004 TLS 1.3 enabled](tests/Test.MP.SE.CF.1004.md) |
| Full and secondary DNS zones | [1005 DNSSEC active](tests/Test.MP.SE.CF.1005.md) |
| Account and members | [1006 account 2FA enforcement](tests/Test.MP.SE.CF.1006.md), [1007 accepted members' 2FA](tests/Test.MP.SE.CF.1007.md) |
| Account-owned tokens | [1008 expiry, lifetime and inactivity](tests/Test.MP.SE.CF.1008.md) |
| R2 buckets | [1009 public r2.dev URL](tests/Test.MP.SE.CF.1009.md), [1010 enabled custom domains](tests/Test.MP.SE.CF.1010.md) |
| Managed WAF | [1011 account deployment](tests/Test.MP.SE.CF.1011.md), [1012 zone coverage](tests/Test.MP.SE.CF.1012.md) |

### Read the results

**Passed** means the observed setting met the check. **Failed** means it missed the configured threshold or required setting. **Investigate** calls for operator judgment, such as whether a bucket should be public or a WAF exception is intentional. **Skipped** includes inapplicable checks and unavailable inventory. Read the reason. **Error** means the check could not assess its target. Check the token scope, response or transport before rerunning.

Compare the rows with your expected inventory. A token can see a subset of the account, including only account tokens its caller created. In unfiltered R2 runs, certain first-page denials or rejections for FedRAMP jurisdictions produce a skip with **unknown bucket coverage**. Worker routes are outside the R2 checks. Check 1012 selects the Free Managed Ruleset for Free zones and the broader Cloudflare Managed Ruleset for paid zones. An active Free zone can return Investigate when the API does not expose the automatically deployed ruleset. A paused public zone fails because traffic bypasses the WAF. [Discovery and coverage](docs/discovery-permissions.md) · [Cloudflare WAF availability](https://developers.cloudflare.com/waf/managed-rules/)

### Adjust policy

Set these keys under `GlobalSettings` in the assessment directory's `maester-config.json` before the next run. Preserve the existing pack configuration.

| Setting | Default | Effect |
| --- | --- | --- |
| `SeCf.DashboardSsoEnforced` | `false` | Set to `true` only if all assessed members must sign in through dashboard SSO. Checks 1006 and 1007 then skip native 2FA. Verify MFA at the identity provider. |
| `SeCf.TokenMaxLifetimeDays` | `365` | Maximum permitted time from issuance to expiry for an active account-owned token. |
| `SeCf.TokenInactivityDays` | `90` | Maximum time since last use, or since issuance when last use is absent. |
| `SeCf.R2MustBePrivate` | `false` | An enabled r2.dev URL or custom domain yields Investigate by default. Set to `true` to fail either check. |

## Support

Report pack problems to the [pack issue tracker](https://github.com/SamErde/maester-pack-for-cloudflare/issues). Include the check ID, Maester version, pack commit and a redacted symptom. Keep tokens, account identifiers, member details and reports private. Follow [issue #1](https://github.com/SamErde/maester-pack-for-cloudflare/issues/1) for the first release.

Cloudflare is a registered trademark of Cloudflare, Inc. in the United States and other jurisdictions. This community project is independent of Cloudflare, Inc. [Trademark guidelines](https://www.cloudflare.com/trademark/)
