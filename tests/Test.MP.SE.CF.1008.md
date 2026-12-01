Active account-owned API tokens should have an expiry and should stay within configurable lifetime and inactivity thresholds. This family returns one row per token, including disabled and recently expired tokens as Not Applicable rows. It never reads or reports a token secret.

Defaults: `SeCf.TokenMaxLifetimeDays = 365` and `SeCf.TokenInactivityDays = 90`. A never-used token is measured from issuance. Missing timestamps produce Investigate unless a definite failure is present. The API can restrict callers with only `list_self` to tokens they created, so use **Account API Tokens Read** for an account-wide inventory.

## Remediation

Rotate or disable inactive tokens, set an expiry, and use the smallest permissions and resource scope needed for each integration.

<!--- Results --->
%TestResult%
