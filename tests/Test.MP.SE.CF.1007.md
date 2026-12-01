Every accepted Cloudflare account member using Cloudflare dashboard authentication should enable two-factor authentication. This family returns one row per member and reads `user.two_factor_authentication_enabled` from the account member API. Any membership whose status is not `accepted` is skipped as Not Applicable.

Set `SeCf.DashboardSsoEnforced` to `true` only when dashboard SSO is enforced for all assessed members. Cloudflare SSO users cannot configure Cloudflare 2FA; assess MFA at the identity provider separately. This setting is an operator assertion.

## Remediation

Ask affected members to enable a security key or authenticator in their Cloudflare profile under **My Profile > Authentication**. For SSO members, verify MFA enforcement at the identity provider. [Set up 2FA](https://developers.cloudflare.com/learning-paths/application-security/account-security/set-up-2fa/)

<!--- Results --->
%TestResult%
