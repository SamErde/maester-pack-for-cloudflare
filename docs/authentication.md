# Authenticate an assessment

This pack makes read-only requests to the Cloudflare management API with an `Authorization: Bearer` **Cloudflare API token**. Give the token only the [read permissions](discovery-permissions.md#api-token-permissions) and account or zone scope needed for the checks you intend to run. [Cloudflare recommends user-owned tokens for ad hoc work and account-owned tokens for durable integrations](https://developers.cloudflare.com/fundamentals/api/get-started/account-owned-tokens/). Check that the required endpoints support the chosen token type. A Cloudflare Access service token (client ID and client secret) authenticates to Access-protected applications; it is not this pack's API credential. A Global API key is not needed. [Create an API token](https://developers.cloudflare.com/fundamentals/api/get-started/create-token/) Â· [Access service tokens](https://developers.cloudflare.com/cloudflare-one/access-controls/service-credentials/service-tokens/)

The connector stores a read-only copy of the token as a `SecureString` in Maesterâ€™s connection state. PowerShell unwraps it to build the Bearer header for each uncached HTTPS request to `api.cloudflare.com`. Use a fresh process and private assessment directory. Every PowerShell module in that session can potentially access connections or process environment values, so load only code you trust. Keep the report private: result rows can identify resources and members.

**Version note:** The `SecureString` prompt requires v0.1.2 or later. Use `Read-Host -MaskInput` on older releases. The connection reset and outward error sanitization first ship in v0.1.1. The published v0.1.0 tag lacks them. Check the [GitHub releases](https://github.com/SamErde/maester-pack-for-cloudflare/releases) before installing; follow the v0.1.0 retry and exception guidance below when using that older version.

## Interactive session

Use a scoped user-owned API token with a suitable expiry. In a fresh PowerShell session, open the project where you [installed v0.1.2 or later](../README.md#run-your-first-assessment). Paste the following block and enter the 32-character account ID and API token when prompted.

```powershell
Disconnect-Maester | Out-Null
Connect-Maester -Service SE.CF.Api -ServiceSetting @{
    AccountId = (Read-Host 'Cloudflare account ID').Trim()
    ApiToken  = Read-Host 'Cloudflare API token' -AsSecureString
}
if (-not (Test-MtConnection -Service SE.CF.Api)) {
    throw 'Cloudflare connection settings were rejected.'
}
```

PowerShell masks the token prompt and keeps the entered value out of shell history. The connection check confirms that the connector accepted the settings locally. When you finish running checks, run `Disconnect-Maester` to clear the session connection.

If you need to retry in the same process, call `Disconnect-Maester` before connecting again. If `MAESTER_SE_CF_API_APITOKEN` was set by an earlier run, remove or replace it before any attempt that should not reuse that credential:

```powershell
Disconnect-Maester | Out-Null
Remove-Item Env:MAESTER_SE_CF_API_APITOKEN -ErrorAction SilentlyContinue
```

In v0.1.1 and later, an invalid connection attempt inside the pack clears its previous state. The published v0.1.0 connector can leave an earlier connection active when a new attempt fails, so call `Disconnect-Maester` before **every** retry. Maester 3.0.0 can also reject malformed `-ServiceSetting` input **before** it calls the pack connector ([upstream issue #2889](https://github.com/maester365/maester/issues/2889)); the explicit disconnect protects that path too. If the prompt is abandoned after connecting, run `Disconnect-Maester` before leaving the session.

## Automated session

Use a scoped account-owned API token where all required endpoints are compatible. Inject `CLOUDFLARE_ACCOUNT_ID` and `MAESTER_SE_CF_API_APITOKEN` as **process environment variables** from the runner's secret store for the assessment step. Do not place the token in a command-line argument, repository file, `maester-config.json`, or a committed script. Install and pin the reviewed pack release in the private project before the credential-bearing step. The [protected validation workflow](../.github/workflows/live-cloudflare-validation.yml) is an example of step-scoped injection.

Run the following in a fresh PowerShell process, from the project containing the installed pack:

```powershell
$ErrorActionPreference = 'Stop'
try {
    Disconnect-Maester | Out-Null
    if ($env:CLOUDFLARE_ACCOUNT_ID -notmatch '\A[0-9a-fA-F]{32}\z') {
        throw 'A 32-character Cloudflare account ID is required.'
    }
    if ([string]::IsNullOrWhiteSpace($env:MAESTER_SE_CF_API_APITOKEN)) {
        throw 'A scoped Cloudflare API token is required.'
    }

    Connect-Maester -Service SE.CF.Api -ServiceSetting @{
        AccountId = $env:CLOUDFLARE_ACCOUNT_ID
    } | Out-Null
    if (-not (Test-MtConnection -Service SE.CF.Api)) { throw 'Cloudflare connection settings were rejected.' }
    Invoke-Maester -Path . -Pack SE.CF -SkipBuiltIn -NonInteractive
} finally {
    try { Disconnect-Maester | Out-Null } finally {
        Remove-Item Env:MAESTER_SE_CF_API_APITOKEN -ErrorAction SilentlyContinue
        Remove-Item Env:CLOUDFLARE_ACCOUNT_ID -ErrorAction SilentlyContinue
    }
}
```

The connector converts the environment value to a `SecureString` for its connection state. The environment variable itself is a string available to code in the process and its child processes while set. Keep this step isolated, avoid printing environment values, and clear them even when a command fails. If reusing the process, disconnect and remove or replace the old variable **before** a new connection attempt. `Disconnect-Maester` clears Maester's state but does not remove the environment variable.

`Test-MtConnection` only confirms that the connector accepted locally present settings; it does not verify token validity or permissions. Inspect every check's `Error` and `Skipped` rows and compare the visible zones, members, tokens and buckets with the inventory the credential should see. A successful run cannot prove complete coverage when the token has limited visibility. In v0.1.1 and later, the pack's outward API errors omit raw response messages and bodies, but include the requested path (which can identify resources), status, cause type or numeric Cloudflare code. Published v0.1.0 can attach the raw transport exception as an inner exception, so printing or serializing its full exception record can expose response bodies. PowerShell's raw `$Error` collection and transport debugging traces can also retain response details. Keep full traces and reports private; share only sanitized summaries. [Discovery and visibility limits](discovery-permissions.md)
