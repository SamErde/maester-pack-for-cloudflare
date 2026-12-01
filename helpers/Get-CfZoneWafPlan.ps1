function Get-CfZoneWafPlan {
    <#
    .SYNOPSIS
    Resolves a zone plan from recognized, nonconflicting plan hints.
    #>
    [CmdletBinding()]
    param($Plan)

    $hints = @(foreach ($value in $Plan.legacy_id, $Plan.name) {
        if ($value -isnot [string]) { continue }
        switch -Regex ($value.Trim()) {
            '^Free\b' { 'Free' }
            '^Pro(fessional)?\b' { 'Pro' }
            '^Business\b' { 'Business' }
            '^Enterprise\b' { 'Enterprise' }
        }
    })
    $distinct = @($hints | Select-Object -Unique)
    if ($distinct.Count -eq 1) { return $distinct[0] }
    if ($distinct.Count -gt 1) { return 'Conflicting' }
    'Unknown'
}
