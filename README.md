# Maester Pack for Cloudflare®

![Maester Pack for Cloudflare® with an orange orbital grid](assets/banner.jpg)

**Security Assessment for Cloudflare** runs 12 read-only Maester checks against one Cloudflare account. It reports which settings need attention and which resources your token could assess. This independent, [MIT-licensed](LICENSE) community pack declares version `0.1.1`. The command below installs that version once its [GitHub release](https://github.com/SamErde/maester-pack-for-cloudflare/releases) is published. Check release availability before installing; the published v0.1.0 release does not include the authentication fixes in this source tree. [Authentication guide](docs/authentication.md) · [Live evidence and limits](docs/live-validation.md)

## Run your first assessment

Use PowerShell 7.4 or later and Maester 3.0.0 or later. Have your 32-character hexadecimal account ID and a scoped, read-only **Cloudflare API token** ready. A user-owned token is suitable for an interactive assessment; an account-owned token is suitable for automation where the required API endpoints support it. Check 1008 inventories **account-owned** tokens only. [Choose and protect the credential](docs/authentication.md) · [Permissions by endpoint](docs/discovery-permissions.md)

Start a fresh PowerShell session in a private working directory. The assessment folder holds the project configuration, lock file and report. Review the pack's Medium risk rating, published version and network destination (`api.cloudflare.com`) when Maester asks for approval.

```powershell
$ErrorActionPreference = 'Stop'
Install-Module Maester -RequiredVersion 3.0.0 -Repository PSGallery -Scope CurrentUser
Import-Module Maester -RequiredVersion 3.0.0

New-Item -ItemType Directory -Path ./cloudflare-assessment | Out-Null
Push-Location ./cloudflare-assessment
try {
    Install-MtPack samerde/maester-pack-for-cloudflare -Version 0.1.1 -Scope Project
    Disconnect-Maester | Out-Null
    Connect-Maester -Service SE.CF.Api -ServiceSetting @{
        AccountId = (Read-Host 'Cloudflare account ID').Trim()
        ApiToken  = Read-Host 'Cloudflare API token' -MaskInput
    } | Out-Null
    if (-not (Test-MtConnection -Service SE.CF.Api)) { throw 'Cloudflare connection settings were rejected.' }
    Invoke-Maester -Path . -Pack SE.CF -SkipBuiltIn -NonInteractive
} finally {
    try { Disconnect-Maester } finally { Pop-Location }
}
```

Maester normally waits 72 hours before installing a new release. If it reports that v0.1.1 is inside that cooldown, review the [published release](https://github.com/SamErde/maester-pack-for-cloudflare/releases) and repeat the install command with `-IncludeRecent` only if you accept the recent version. Open the report in the assessment directory. Keep it private because result rows can identify members, tokens, zones and buckets. To repeat a run, open the existing assessment directory in a fresh session. To focus discovery results, add `ZoneId` or `BucketName` to the `-ServiceSetting` hashtable. Each filter applies to its own resource family after discovery. [Automated runs and safe retries](docs/authentication.md) · [Maester Packs](https://maester.dev/docs/packs/)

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

Report pack problems to the [pack issue tracker](https://github.com/SamErde/maester-pack-for-cloudflare/issues). Include the check ID, Maester version, pack commit and a redacted symptom. Keep tokens, account identifiers, member details and reports private.

Cloudflare is a registered trademark of Cloudflare, Inc. in the United States and other jurisdictions. This community project is independent of Cloudflare, Inc. [Trademark guidelines](https://www.cloudflare.com/trademark/)
