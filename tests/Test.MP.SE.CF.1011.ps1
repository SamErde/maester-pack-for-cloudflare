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
    if ($null -eq $ruleset) {
        Add-MtTestResultDetail -Result "Account $accountId has no account-level managed WAF phase entry point. Zone-level deployments are assessed separately." -SkippedBecause NotApplicable
        return
    }
    $customRuleset = Invoke-CloudflareAPIRequest -Path "accounts/$accountId/rulesets/phases/http_request_firewall_custom/entrypoint" -AllowNotFound
    $assessment = Get-CfManagedWafAssessment -Ruleset $ruleset -CustomRuleset $customRuleset -TargetId 'efb7b8c949ac4650a09736fc376e9aee' -Account
    if ($assessment.EnabledCount -eq 0 -and $assessment.UnknownCount -eq 0) {
        $detail = "Account $accountId has no enabled account-level Cloudflare Managed Ruleset deployment."
        if ($assessment.CrossScope.Count -gt 0) {
            $detail += " Account configuration could affect zone deployments: $($assessment.CrossScope -join '. ')."
        }
        Add-MtTestResultDetail -Result "$detail See MP.SE.CF.1012 for zone coverage." -SkippedBecause NotApplicable
        return
    }
    $detail = $assessment.Reasons -join '. '
    $deployment = if ($assessment.EnabledCount -eq 0) {
        "Account $accountId has Cloudflare Managed Ruleset execute configuration whose enabled state needs verification."
    } else {
        "Account $accountId has $($assessment.EnabledCount) enabled Cloudflare Managed Ruleset execute rule(s)."
    }
    Add-MtTestResultDetail -Result "$deployment Coverage requires review: $detail." -Investigate
    $true
}
