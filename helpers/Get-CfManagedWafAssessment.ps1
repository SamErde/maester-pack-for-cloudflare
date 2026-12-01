function Get-CfManagedWafAssessment {
    <#
    .SYNOPSIS
    Assesses ordered execute rules for one managed ruleset and identifies exceptions that can carry into zone evaluation.
    #>
    [CmdletBinding()]
    param($Ruleset, $CustomRuleset, [Parameter(Mandatory)][string]$TargetId, [switch]$Account)

    $precedingSkips = @()
    $crossScope = @()
    $reasons = @()
    $enabledCount = 0
    $disabledCount = 0
    $unknownCount = 0
    foreach ($rule in $CustomRuleset.rules) {
        if ($rule.enabled -is [bool] -and -not $rule.enabled) { continue }
        if ($rule.action -eq 'execute') {
            $reason = 'unresolved custom ruleset reference'
        } elseif ($rule.action -eq 'skip') {
            $target = Get-CfWafSkipTarget -Parameters $rule.action_parameters -TargetId $TargetId -CustomPhase
            if ($target -eq 'Other') { continue }
            $reason = if ($target -eq 'Unknown') { 'custom-phase skip with an unknown target' } else { 'custom-phase skip of managed WAF protection' }
        } else {
            continue
        }
        if ($rule.enabled -isnot [bool]) { $reason += ' with an unknown enabled state' }
        $precedingSkips += $reason
        $crossScope += $reason
    }

    foreach ($rule in $Ruleset.rules) {
        if ($rule.action -eq 'skip') {
            if ($rule.enabled -is [bool] -and -not $rule.enabled) { continue }
            $target = Get-CfWafSkipTarget -Parameters $rule.action_parameters -TargetId $TargetId
            if ($target -eq 'Other') { continue }
            $reason = switch ($target) {
                'Target' { 'managed-phase skip targeting the selected ruleset or its rules' }
                'Current' { 'managed-phase skip of the remaining rules in this entry point' }
                'Unknown' { 'managed-phase skip with an unknown target' }
            }
            if ($rule.enabled -isnot [bool]) { $reason += ' with an unknown enabled state' }
            $precedingSkips += $reason
            if ($target -ne 'Current') { $crossScope += $reason }
            continue
        }
        if ($rule.action -ne 'execute' -or $rule.action_parameters.id -isnot [string] -or $rule.action_parameters.id -ne $TargetId) { continue }
        if ($rule.enabled -isnot [bool]) {
            $unknownCount++
            $reasons += 'target execute has an unknown enabled state'
            continue
        }
        if (-not $rule.enabled) { $disabledCount++; continue }
        $enabledCount++
        $caveats = @($precedingSkips)
        if ($rule.expression -isnot [string] -or [string]::IsNullOrWhiteSpace($rule.expression)) {
            $caveats += 'target execute expression is missing, blank or not a string'
        } elseif ($Account) {
            # Even a selector containing the documented predicate needs a scope review.
            if ($rule.expression -cmatch '\bcf\.zone\.plan\s+eq\s+"ENT"') {
                $caveats += 'review the Enterprise predicate and zone scope in the account expression'
            } else {
                $caveats += 'the account expression lacks the documented Enterprise predicate'
            }
        } elseif ($rule.expression.Trim() -cne 'true') {
            $caveats += 'target execute expression is conditional or differs from the literal true'
        }
        if ($null -ne $rule.action_parameters.overrides) { $caveats += 'target execute has rule overrides' }
        $reasons += $caveats
    }
    [pscustomobject]@{
        EnabledCount = $enabledCount
        DisabledCount = $disabledCount
        UnknownCount = $unknownCount
        CleanExecute = $enabledCount -gt 0 -and $reasons.Count -eq 0
        Reasons = @($reasons | Select-Object -Unique)
        EntryPointCaveats = @($precedingSkips | Select-Object -Unique)
        CrossScope = @($crossScope | Select-Object -Unique)
    }
}
