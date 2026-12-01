function Get-CfZoneManagedWafInstance {
    [CmdletBinding()]
    param()
    foreach ($zone in (Get-CfZones)) {
        [pscustomobject]@{ Id = $zone.id; Title = "Zone $($zone.name) managed WAF coverage"; Data = $zone }
    }
}

function Test-CfZoneManagedWaf {
    <#
    .SYNOPSIS
    Assesses deployment of the Free or paid Cloudflare managed ruleset for each discovered zone.
    #>
    [MaesterTest(
        Id = 'MP.SE.CF.1012',
        Title = 'Public zones should have managed WAF coverage for their Cloudflare plan',
        Severity = 'High',
        Service = 'SE.CF.Api',
        InstanceSource = 'Get-CfZoneManagedWafInstance'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param($Instance)

    $zone = $Instance.Data
    if ($zone.type -is [string] -and $zone.type -ceq 'internal') {
        Add-MtTestResultDetail -Result "Zone $($zone.name) is an internal DNS zone. Public WAF coverage does not apply." -SkippedBecause NotApplicable
        return
    }
    if ($zone.type -isnot [string] -or $zone.type -cnotin 'full', 'partial', 'secondary') {
        Add-MtTestResultDetail -Result "Zone $($zone.name) has a missing or unrecognized zone type. Verify whether public WAF coverage applies." -Investigate
        return $true
    }
    $plan = Get-CfZoneWafPlan -Plan $zone.plan
    $targetName = switch ($plan) {
        'Free' { 'Cloudflare Free Managed Ruleset' }
        { $_ -in 'Pro', 'Business', 'Enterprise' } { 'Cloudflare Managed Ruleset' }
        default { 'managed WAF ruleset' }
    }
    $detail = "Zone $($zone.name) ($plan plan), $targetName"
    if ($zone.paused -is [bool] -and $zone.paused) {
        Add-MtTestResultDetail -Result "$detail. The zone is paused and serves DNS only. Traffic bypasses the WAF."
        return $false
    }
    $dnsOnly = $zone.meta.dns_only
    if ($dnsOnly -is [bool] -and $dnsOnly) {
        Add-MtTestResultDetail -Result "$detail. Cloudflare reports that this zone is configured for DNS only. Traffic bypasses the WAF."
        return $false
    }
    if ([string]::IsNullOrWhiteSpace([string]$zone.status)) {
        throw "Cloudflare did not return the status of zone $($zone.name)."
    }
    if ($zone.status -ne 'active') {
        Add-MtTestResultDetail -Result "$detail. Zone status is $($zone.status). Cloudflare WAF requires an active zone."
        return $false
    }
    if ($zone.paused -isnot [bool]) {
        Add-MtTestResultDetail -Result "$detail. The pause state is missing or malformed. Verify whether Cloudflare proxies traffic for this zone." -Investigate
        return $true
    }
    if ($null -ne $dnsOnly -and $dnsOnly -isnot [bool]) {
        Add-MtTestResultDetail -Result "$detail. The DNS-only flag is malformed. Verify whether Cloudflare proxies traffic for this zone." -Investigate
        return $true
    }
    if ($plan -in 'Unknown', 'Conflicting') {
        Add-MtTestResultDetail -Result "Zone $($zone.name) has $plan plan evidence. Verify the zone plan to identify its applicable managed ruleset." -Investigate
        return $true
    }
    $targetId = if ($plan -eq 'Free') { '77454fe2d30c4220b5701f6fdfb893ba' } else { 'efb7b8c949ac4650a09736fc376e9aee' }
    $zoneRuleset = Invoke-CloudflareAPIRequest -Path "zones/$($zone.id)/rulesets/phases/http_request_firewall_managed/entrypoint" -AllowNotFound
    $zoneCustomRuleset = Invoke-CloudflareAPIRequest -Path "zones/$($zone.id)/rulesets/phases/http_request_firewall_custom/entrypoint" -AllowNotFound
    $accountId = (Get-MtConnectionState).AccountId
    $accountCustomRuleset = Invoke-CloudflareAPIRequest -Path "accounts/$accountId/rulesets/phases/http_request_firewall_custom/entrypoint" -AllowNotFound
    $accountRuleset = Invoke-CloudflareAPIRequest -Path "accounts/$accountId/rulesets/phases/http_request_firewall_managed/entrypoint" -AllowNotFound
    $local = Get-CfManagedWafAssessment -Ruleset $zoneRuleset -CustomRuleset $zoneCustomRuleset -TargetId $targetId
    $account = Get-CfManagedWafAssessment -Ruleset $accountRuleset -CustomRuleset $accountCustomRuleset -TargetId $targetId -Account
    if ($local.CleanExecute -and $account.CrossScope.Count -eq 0) {
        Add-MtTestResultDetail -Result "$detail. The zone has an unconditional enabled execute with no applicable visible exception or override."
        return $true
    }
    if ($local.EnabledCount -gt 0 -or $local.UnknownCount -gt 0) {
        $reasons = @($local.Reasons)
        foreach ($reason in $account.CrossScope) { $reasons += "account-level $reason" }
        Add-MtTestResultDetail -Result "$detail. Review effective coverage: $($reasons -join '. ')." -Investigate
        return $true
    }
    if ($plan -eq 'Free') {
        if ($local.DisabledCount -gt 0) {
            Add-MtTestResultDetail -Result "$detail. The visible target execute is disabled and there is no enabled deployment."
            return $false
        }
        $detail += '. The automatic Free deployment is not observable in the zone entry point. Verify its deployment in Cloudflare.'
        if ($local.EntryPointCaveats.Count -gt 0) {
            $detail += " Review zone configuration: $($local.EntryPointCaveats -join '. '). The position of the automatic deployment is unknown."
        }
        if ($account.CrossScope.Count -gt 0) {
            $detail += " Account configuration could affect this zone: $($account.CrossScope -join '. ')."
        }
        Add-MtTestResultDetail -Result $detail -Investigate
        return $true
    }
    if ($plan -eq 'Enterprise' -and ($account.EnabledCount -gt 0 -or $account.UnknownCount -gt 0)) {
        Add-MtTestResultDetail -Result "$detail. Only the account has a potential deployment. Verify its Enterprise selector and effective coverage: $($account.Reasons -join '. ')." -Investigate
        return $true
    }
    Add-MtTestResultDetail -Result "$detail. No applicable enabled deployment was found for this zone."
    $false
}
