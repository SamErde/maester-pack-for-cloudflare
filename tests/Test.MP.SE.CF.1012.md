# Zones should have Cloudflare Managed Ruleset coverage

This check reads the zone and account [managed and custom WAF phase entry points](https://developers.cloudflare.com/api/resources/rulesets/subresources/phases/methods/get/) and finds enabled execute rules for the Cloudflare Managed Ruleset. A zone-level unconditional execute rule with no visible skips or overrides passes. No enabled execute rule at either level fails. A conditional deployment, a managed-phase or custom-phase skip, or an override is **Investigate** because expressions and exceptions need review to establish effective coverage for the zone.

The Cloudflare Managed Ruleset is unavailable on Free plans; those zones are **Not applicable** and should be assessed for the Free Managed Ruleset separately. Deploy the ruleset in the WAF dashboard for eligible zones and review its scope, exceptions, and overrides. This check does not simulate requests or inspect every individual managed rule.
