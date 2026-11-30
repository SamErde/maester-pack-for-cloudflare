# Account-level Cloudflare Managed Ruleset deployment should be reviewed

This check reads the account [managed and custom WAF phase entry points](https://developers.cloudflare.com/api/resources/rulesets/subresources/phases/methods/get/) and identifies enabled execute rules for the [Cloudflare Managed Ruleset](https://developers.cloudflare.com/waf/managed-rules/reference/cloudflare-managed-ruleset/). A missing account-level deployment is **Not applicable** because a zone can deploy the ruleset independently.

Conditional expressions, managed-phase or custom-phase skip rules, unresolved custom ruleset references, and overrides yield **Investigate**. Review them in the Cloudflare WAF dashboard. Cloudflare account-level managed WAF is plan-dependent and may target only selected Enterprise zones. This result alone does not prove any zone is covered.
