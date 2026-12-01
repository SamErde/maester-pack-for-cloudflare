# Live validation for PR #4

The repository is public. Its GitHub Actions logs are visible to other GitHub users, so the live workflow keeps result rows and Cloudflare API responses in runner memory and reports only whether the run completed without a check error. A successful workflow is an API and execution preflight; the release gate also requires private inspection of the observed values and findings.

## 1. Create a read-only Cloudflare token

In the Cloudflare dashboard, select the account and use Search > **Copy account ID**. It must be a 32-character hexadecimal value. Create a dedicated, short-lived account API token under **Manage account > Account API tokens**. Limit it to this account and its intended zones, grant only the read permissions in [discovery and permissions](discovery-permissions.md), and record the token in your password manager. Do not paste it into an issue, PR, workflow input, or repository file. An account token with `list_self` access sees only tokens it created; check token inventory visibility when you review the results.

The pack needs Account Settings Read, Account API Tokens Read, the read permission for account WAF/rulesets, Workers R2 Storage Metadata Read, Zone Read, Zone Settings Read, DNS Read, and Zone WAF Read. The exact permission names shown by Cloudflare may differ. Use the endpoint links in the permissions guide to confirm the final selections.

## 2. Configure the GitHub environment

The [repository environment](https://github.com/SamErde/maester-pack-for-cloudflare/settings/environments) **`cloudflare-live-validation`** has been created with **SamErde** as a required reviewer, administrator bypass disabled, self-review allowed, and the branch pattern **`refs/pull/4/merge`**. Confirm these settings before adding credentials. GitHub uses the PR merge ref for `pull_request` runs.

Add these as **environment secrets**, not repository secrets or workflow inputs:

| Secret | Value |
| --- | --- |
| `CLOUDFLARE_ACCOUNT_ID` | The selected 32-character Cloudflare account ID. It is stored as a secret to keep it out of this public workflow's logs. |
| `CLOUDFLARE_API_TOKEN` | The dedicated read-only API token. |

No environment variable is required for the initial API preflight. GitHub injects those secrets into the approved job as process environment variables. The workflow grants its `GITHUB_TOKEN` only `contents: read` and runs the PR's code from its exact head commit.

## 3. Start and approve the run

Review the latest PR #4 diff and head SHA before approving access to the token. Add the existing **`cloudflare-live-validation`** label to PR #4. The label event starts the live workflow; its job waits for the environment reviewer. Open **Actions > Live Cloudflare pack validation > the waiting run > Review deployments**, select `cloudflare-live-validation`, and approve. To rerun on a later commit, remove and reapply the label after reviewing that commit.

The workflow validates the pack, installs its local checkout with Maester 3.0.0 in the temporary runner, connects with the account ID and token, and runs all 12 checks. It fails if a check returns Error or if either account-wide check produces no row. On failure it reports only the phase or public check IDs. For R2 errors, it may also report the documented jurisdiction, a fixed failure category, and numeric HTTP or Cloudflare API error code; it never prints the underlying error text or resource details. Failed and Investigate security findings are assessment outcomes, not workflow failures. It does not upload a report or write result details to logs.

## 4. Inspect results privately

The public workflow deliberately does not expose zone names, member emails, token names, bucket names, settings, or API response bodies. To finish the release gate, run the same PR head in a private PowerShell session using the same token from your password manager:

```powershell
Import-Module Maester -RequiredVersion 3.0.0
Test-MtPack -Path .
Install-MtPack . -Scope User
$env:MAESTER_SE_CF_API_APITOKEN = Read-Host 'Cloudflare API token' -MaskInput
try {
    Connect-Maester -Service SE.CF.Api -ServiceSetting @{ AccountId = '<account-id>' }
    Invoke-MtTest -Path .
} finally {
    Disconnect-Maester
    Remove-Item Env:MAESTER_SE_CF_API_APITOKEN -ErrorAction SilentlyContinue
}
```

Inspect account, member, account-owned token, zone, R2, and WAF rows. Confirm the token can see the expected resources, investigate Error and Investigate rows, and compare Failed rows with actual Cloudflare settings. Keep the token, raw responses, and detailed report out of this repository. Record only sanitized validation conclusions in PR #4. Keep the pack unreleased until the release plan's remaining gates pass.
