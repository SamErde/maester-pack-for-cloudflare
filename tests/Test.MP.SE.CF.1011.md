# Account-level Cloudflare Managed Ruleset deployment should be reviewed

This check reports whether the account managed WAF entry point executes the paid Cloudflare Managed Ruleset. An absent entry point, or one with no enabled target execute and no uncertain enabled state, yields **Not applicable**. A visible deployment yields **Investigate**. Cloudflare requires an Enterprise plan predicate, and the expression can further restrict the zones or requests covered. A missing, blank or non-string expression or a non-Boolean enabled state also requires investigation. [Account deployment via API](https://developers.cloudflare.com/waf/account/managed-rulesets/deploy-api/)

Review the execute expression, overrides and any preceding exceptions that skip the remaining rules, the selected ruleset or rules within it. Check the earlier custom phase for managed WAF skips and unresolved custom ruleset references. A later account exception can affect a subsequent zone deployment. Check MP.SE.CF.1012 for the zone result. [Managed exception order and targets](https://developers.cloudflare.com/waf/managed-rules/waf-exceptions/define-api/) · [Cross-scope exceptions](https://developers.cloudflare.com/waf/managed-rules/waf-exceptions/)

When the account managed entry point contains only disabled target executes or none at all, the **Not applicable** result describes the account deployment. Its detail identifies any visible exceptions or custom references that could affect zone deployments. An execute rule with a missing or malformed ruleset ID produces **Error** because its target is unknown.

<!--- Results --->
%TestResult%
