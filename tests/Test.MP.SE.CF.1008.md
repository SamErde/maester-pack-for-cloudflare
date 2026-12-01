Active account-owned API tokens should have an expiry and should stay within configurable lifetime and inactivity thresholds. This family returns one row per token, including disabled and recently expired tokens as Not Applicable rows. It never reads or reports a token secret.

Defaults: `SeCf.TokenMaxLifetimeDays = 365` and `SeCf.TokenInactivityDays = 90`. When last use is absent, the check measures inactivity from issuance. A missing expiry fails. Missing issuance or activity data needed to calculate a threshold yields Investigate unless another condition already fails. These thresholds are pack policy.

The API returns account-owned tokens visible to the caller, regardless of whether the assessment credential is account-owned or user-owned. A caller restricted to `list_self` sees only tokens it created. Reconcile the returned rows against the expected inventory. Personal user tokens are outside this check. [List account-owned tokens](https://developers.cloudflare.com/api/resources/accounts/subresources/tokens/methods/list/)

## Remediation

Rotate or disable inactive tokens, set an expiry, and use the smallest permissions and resource scope needed for each integration.

<!--- Results --->
%TestResult%
