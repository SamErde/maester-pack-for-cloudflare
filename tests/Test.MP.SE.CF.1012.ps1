function Get-CfZoneManagedWafInstance {
    [CmdletBinding()]
    param()
    foreach ($zone in (Get-CfZones)) {
        [pscustomobject]@{ Id = $zone.id; Title = "Zone $($zone.name) Cloudflare Managed Ruleset coverage"; Data = $zone }
    }
}

function Test-CfZoneManagedWaf {
    <#
    .SYNOPSIS
    Assesses Cloudflare Managed Ruleset coverage for each discovered zone.
    #>
    [MaesterTest(
        Id = 'MP.SE.CF.1012',
        Title = 'Zones should have Cloudflare Managed Ruleset coverage',
        Severity = 'High',
        Service = 'SE.CF.Api',
        InstanceSource = 'Get-CfZoneManagedWafInstance'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param($Instance)

    $zone = $Instance.Data
    if ($zone.type -eq 'internal') {
        Add-MtTestResultDetail -Result "Zone $($zone.name) is an internal DNS zone; public WAF managed ruleset coverage does not apply." -SkippedBecause NotApplicable
        return
    }
    if ($zone.paused -eq $true) {
        Add-MtTestResultDetail -Result "Zone $($zone.name) is paused. Cloudflare serves DNS only, so the Cloudflare Managed Ruleset does not protect traffic for this zone."
        return $false
    }
    if ($zone.plan.legacy_id -eq 'free' -or $zone.plan.name -match '^Free\b') {
        Add-MtTestResultDetail -Result "Zone $($zone.name) is on a Free plan. The Cloudflare Managed Ruleset is not available on this plan; assess the Free Managed Ruleset separately." -SkippedBecause NotApplicable
        return
    }
    if ([string]::IsNullOrWhiteSpace([string]$zone.status)) {
        throw "Cloudflare did not return the status of zone $($zone.name)."
    }
    if ($zone.status -ne 'active') {
        Add-MtTestResultDetail -Result "Zone $($zone.name) has status $($zone.status). Cloudflare application services, including WAF protection, require an active zone."
        return $false
    }
    $zoneRuleset = Invoke-CloudflareAPIRequest -Path "zones/$($zone.id)/rulesets/phases/http_request_firewall_managed/entrypoint" -AllowNotFound
    $zoneCustomRuleset = Invoke-CloudflareAPIRequest -Path "zones/$($zone.id)/rulesets/phases/http_request_firewall_custom/entrypoint" -AllowNotFound
    $accountId = (Get-MtConnectionState).AccountId
    $accountCustomRuleset = Invoke-CloudflareAPIRequest -Path "accounts/$accountId/rulesets/phases/http_request_firewall_custom/entrypoint" -AllowNotFound
    $accountRuleset = Invoke-CloudflareAPIRequest -Path "accounts/$accountId/rulesets/phases/http_request_firewall_managed/entrypoint" -AllowNotFound
    $zoneAssessment = Get-CfManagedWafAssessment -Ruleset $zoneRuleset -CustomRuleset $zoneCustomRuleset
    $accountAssessment = Get-CfManagedWafAssessment -Ruleset $accountRuleset -CustomRuleset $accountCustomRuleset
    if ($zoneAssessment.FullyCovered -and $accountAssessment.SkipCount -eq 0 -and $accountAssessment.CustomSkipCount -eq 0 -and $accountAssessment.CustomExecuteCount -eq 0 -and $accountAssessment.ConditionalCount -eq 0 -and $accountAssessment.OverrideCount -eq 0) {
        Add-MtTestResultDetail -Result "Zone $($zone.name): zone-level Cloudflare Managed Ruleset has $($zoneAssessment.ExecuteCount) unconditional enabled execute rule(s), no visible skip rules, and no visible overrides."
        return $true
    }

    $detail = "Zone $($zone.name): zone execute=$($zoneAssessment.ExecuteCount), zone managed skips=$($zoneAssessment.SkipCount), zone custom skips=$($zoneAssessment.CustomSkipCount), zone custom references=$($zoneAssessment.CustomExecuteCount), zone conditional=$($zoneAssessment.ConditionalCount), zone overrides=$($zoneAssessment.OverrideCount); account execute=$($accountAssessment.ExecuteCount), account managed skips=$($accountAssessment.SkipCount), account custom skips=$($accountAssessment.CustomSkipCount), account custom references=$($accountAssessment.CustomExecuteCount), account conditional=$($accountAssessment.ConditionalCount), account overrides=$($accountAssessment.OverrideCount)."
    if ($zoneAssessment.ExecuteCount -eq 0 -and $accountAssessment.ExecuteCount -eq 0) {
        Add-MtTestResultDetail -Result "$detail No enabled Cloudflare Managed Ruleset execute rule was found at either level."
        return $false
    }
    Add-MtTestResultDetail -Result "$detail Account expressions may select other zones, while skips and overrides may limit protection. Review effective coverage for this zone." -Investigate
    $true
}
