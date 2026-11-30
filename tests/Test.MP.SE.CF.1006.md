Cloudflare account membership should require two-factor authentication for dashboard users. This check reads `settings.enforce_twofactor` from the account details API.

Set `SeCf.DashboardSsoEnforced` to `true` only when dashboard SSO is enforced for the assessed members. Cloudflare SSO users cannot configure Cloudflare 2FA, so this check then reports Not Applicable; assess MFA at the identity provider separately. The setting is an operator assertion, not independently verified by this pack.

## Remediation

Enable two-factor enforcement in the Cloudflare account's member security settings, or enforce MFA through the dashboard SSO identity provider.

<!--- Results --->
%TestResult%
