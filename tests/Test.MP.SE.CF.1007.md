Every accepted Cloudflare account member using Cloudflare dashboard authentication should enable two-factor authentication. This family returns one row per member and reads `user.two_factor_authentication_enabled` from the account member API. Pending members are Not Applicable until they accept the invitation.

Set `SeCf.DashboardSsoEnforced` to `true` only when dashboard SSO is enforced for all assessed members. Cloudflare SSO users cannot configure Cloudflare 2FA; assess MFA at the identity provider separately. This setting is an operator assertion.

## Remediation

Ask affected members to enable a security key or authenticator in their Cloudflare profile, or enforce MFA in the dashboard SSO identity provider.

<!--- Results --->
%TestResult%
