Every accepted Cloudflare account member using Cloudflare dashboard authentication should enable two-factor authentication. This check reports one row per member. For an accepted member using local authentication, Boolean `user.two_factor_authentication_enabled` is required. True passes, false fails, and a missing or non-Boolean value produces an **Error**.

A `pending` invitation is skipped until the member accepts. For other members the operator's account-wide SSO assertion takes precedence over local MFA. Without that assertion, a missing or unrecognized membership status produces **Investigate**. Confirm the membership before acting on local MFA.

Set `SeCf.DashboardSsoEnforced` to `true` only when dashboard SSO is enforced for all assessed members. Cloudflare SSO users cannot configure Cloudflare 2FA; assess MFA at the identity provider separately. This setting is an operator assertion.

## Remediation

Ask affected members to enable a security key or authenticator in their Cloudflare profile under **My Profile > Authentication**. For SSO members, verify MFA enforcement at the identity provider. [Set up 2FA](https://developers.cloudflare.com/learning-paths/application-security/account-security/set-up-2fa/)

<!--- Results --->
%TestResult%
