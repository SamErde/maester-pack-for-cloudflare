Cloudflare account membership should require two-factor authentication for dashboard users. This check reads `settings.enforce_twofactor` from the account details API. For an applicable account, Boolean `true` passes and `false` fails. A missing or non-Boolean field produces an **Error**.

Set `SeCf.DashboardSsoEnforced` to `true` only when dashboard SSO is enforced for the assessed members. Cloudflare SSO users cannot configure Cloudflare 2FA, so this check then reports Not Applicable; assess MFA at the identity provider separately. The setting is an operator assertion, not independently verified by this pack.

## Remediation

Have a Super Administrator enable account-wide 2FA enforcement for native dashboard sign-ins. For an SSO-enforced population, verify MFA at the identity provider before setting the SSO flag. [Cloudflare 2FA](https://developers.cloudflare.com/fundamentals/user-profiles/2fa/) · [Dashboard SSO](https://developers.cloudflare.com/fundamentals/manage-members/dashboard-sso/)

<!--- Results --->
%TestResult%
