function Get-CfWafSkipTarget {
    <#
    .SYNOPSIS
    Identifies which deployment a Cloudflare skip can affect.
    #>
    [CmdletBinding()]
    param($Parameters, [string]$TargetId, [switch]$CustomPhase)

    # JSON objects are PSCustomObjects from the API and may be dictionaries in a mock.
    if ($null -eq $Parameters) { return 'Unknown' }
    $recognized = $false
    if ($null -ne $Parameters.rulesets) {
        if ($Parameters.rulesets -isnot [array] -or $Parameters.rulesets.Count -eq 0) { return 'Unknown' }
        foreach ($id in $Parameters.rulesets) {
            if ($id -isnot [string] -or $id -notmatch '\A[0-9a-f]{32}\z') { return 'Unknown' }
            if ($id -eq $TargetId) { return 'Target' }
        }
        $recognized = $true
    }
    if ($null -ne $Parameters.rules) {
        $map = $Parameters.rules
        if ($map -is [System.Collections.IDictionary]) {
            $keys = $map.Keys
        } elseif ($map -is [pscustomobject]) {
            $keys = $map.PSObject.Properties.Name
        } else {
            return 'Unknown'
        }
        if (-not $keys) { return 'Unknown' }
        foreach ($key in $keys) {
            if ($key -notmatch '\A[0-9a-f]{32}\z') { return 'Unknown' }
            if ($key -eq $TargetId) {
                if ($map.$key -isnot [array] -or $map.$key.Count -eq 0) { return 'Unknown' }
                return 'Target'
            }
        }
        $recognized = $true
    }
    if ($CustomPhase) {
        if ($null -ne $Parameters.phases) {
            if ($Parameters.phases -isnot [array] -or $Parameters.phases.Count -eq 0) { return 'Unknown' }
            foreach ($phase in $Parameters.phases) {
                if ($phase -isnot [string] -or [string]::IsNullOrWhiteSpace($phase)) { return 'Unknown' }
            }
            if ($Parameters.phases -ccontains 'http_request_firewall_managed') { return 'Target' }
            $recognized = $true
        }
        if ($Parameters.ruleset -ceq 'current' -or $Parameters.phase -ceq 'current' -or $null -ne $Parameters.products) { return 'Other' }
    } elseif ($Parameters.ruleset -ceq 'current') {
        return 'Current'
    }
    if ($recognized) { return 'Other' }
    'Unknown'
}
