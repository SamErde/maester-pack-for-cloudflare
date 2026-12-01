# Zones should have Cloudflare Managed Ruleset coverage

This check reads the zone and account [managed and custom WAF phase entry points](https://developers.cloudflare.com/api/resources/rulesets/subresources/phases/methods/get/) and finds enabled execute rules for the Cloudflare Managed Ruleset. A zone-level unconditional deployment passes when neither scope has a coverage caveat. An account-only deployment yields Investigate because its expression may target other zones. No enabled execute rule at either level fails. A conditional deployment, an account- or zone-level skip, an unresolved custom ruleset reference, or an override is **Investigate** because expressions and exceptions need review to establish effective coverage for the zone.

The check first skips internal DNS zones. A paused public zone fails, including on Free plans, because traffic bypasses the WAF. For other public zones, Free plans skip the paid ruleset check. Cloudflare deploys the separate Free Managed Ruleset by default on Free plans. Its deployment and effectiveness are outside this check. For the remaining zones a missing status produces Error and a status other than `active` fails. [WAF plan coverage](https://developers.cloudflare.com/waf/managed-rules/) · [Default Free deployment](https://developers.cloudflare.com/waf/get-started/)

For an eligible active zone, review the managed ruleset in Security Settings. Deploy it where required, then verify the account and zone scopes, exceptions and overrides against the intended traffic. The check reads configuration without simulating requests or inspecting each managed rule. [Managed ruleset deployment](https://developers.cloudflare.com/waf/managed-rules/reference/cloudflare-managed-ruleset/)

<!--- Results --->
%TestResult%
