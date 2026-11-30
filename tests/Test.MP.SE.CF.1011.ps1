function Test-CfAccountManagedWaf {
    <#
    .SYNOPSIS
    Reports account-level Cloudflare Managed Ruleset deployment and caveats.
    #>
    [MaesterTest(
        Id = 'MP.SE.CF.1011',
        Title = 'Account-level Cloudflare Managed Ruleset deployment should be reviewed',
        Severity = 'Medium',
        Service = 'SE.CF.Api'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $accountId = (Get-MtConnectionState).AccountId
    $ruleset = Invoke-CloudflareAPIRequest -Path "accounts/$accountId/rulesets/phases/http_request_firewall_managed/entrypoint" -AllowNotFound
    $customRuleset = Invoke-CloudflareAPIRequest -Path "accounts/$accountId/rulesets/phases/http_request_firewall_custom/entrypoint" -AllowNotFound
    if ($null -eq $ruleset) {
        Add-MtTestResultDetail -Result "Account $accountId has no account-level managed WAF phase entry point. Zone-level deployments are assessed separately." -SkippedBecause NotApplicable
        return
    }
    $assessment = Get-CfManagedWafAssessment -Ruleset $ruleset -CustomRuleset $customRuleset
    $detail = "Account $accountId managed WAF: enabled Cloudflare Managed Ruleset execute rules=$($assessment.ExecuteCount), managed-phase skip rules=$($assessment.SkipCount), custom-phase managed WAF skips=$($assessment.CustomSkipCount), custom ruleset references=$($assessment.CustomExecuteCount), conditional execute rules=$($assessment.ConditionalCount), execute rules with overrides=$($assessment.OverrideCount)."
    if ($assessment.ExecuteCount -eq 0) {
        Add-MtTestResultDetail -Result "$detail No account-level Cloudflare Managed Ruleset is deployed; zone-level deployments are assessed separately." -SkippedBecause NotApplicable
        return
    }
    if (-not $assessment.FullyCovered) {
        Add-MtTestResultDetail -Result "$detail Review which zones and requests are covered, the skips, and rule overrides." -Investigate
        return $true
    }
    Add-MtTestResultDetail -Result "$detail The account-level entry point has an unconditional execute rule with no visible skips or overrides. Zone-level coverage is assessed separately."
    $true
}
