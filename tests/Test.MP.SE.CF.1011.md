# Account-level Cloudflare Managed Ruleset deployment should be reviewed

This check reads the account managed WAF entry point and, when present, the earlier custom phase's configuration using the [phase entry point API](https://developers.cloudflare.com/api/resources/rulesets/subresources/phases/methods/get/) and identifies enabled execute rules for the [Cloudflare Managed Ruleset](https://developers.cloudflare.com/waf/managed-rules/reference/cloudflare-managed-ruleset/). A missing account-level deployment is **Not applicable** because a zone can deploy the ruleset independently.

Conditional expressions, managed-phase or custom-phase skip rules, unresolved custom ruleset references, and overrides yield **Investigate**. Review them in the Cloudflare WAF dashboard. Account-level WAF requires an Enterprise plan. For a deployment, compare the target zones and request expressions with the intended scope. Review exceptions before changing them. [Account-level WAF](https://developers.cloudflare.com/waf/account/) This result alone does not prove any zone is covered.

<!--- Results --->
%TestResult%
