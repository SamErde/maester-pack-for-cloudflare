function Get-CfManagedWafAssessment {
    <#
    .SYNOPSIS
    Summarizes Cloudflare Managed Ruleset execute rules and coverage caveats.
    #>
    [CmdletBinding()]
    param($Ruleset, $CustomRuleset)

    $managedId = 'efb7b8c949ac4650a09736fc376e9aee'
    $execute = @($Ruleset.rules | Where-Object {
        $_.action -eq 'execute' -and $_.action_parameters.id -eq $managedId -and $_.enabled -ne $false
    })
    $skip = @($Ruleset.rules | Where-Object {
        $_.action -eq 'skip' -and $_.enabled -ne $false
    })
    $conditional = @($execute | Where-Object {
        $_.expression -and $_.expression.Trim() -ne 'true'
    })
    $overrides = @($execute | Where-Object { $null -ne $_.action_parameters.overrides })
    $customSkips = @($CustomRuleset.rules | Where-Object {
        $_.action -eq 'skip' -and $_.enabled -ne $false -and
        ((@($_.action_parameters.phases) -contains 'http_request_firewall_managed') -or $null -ne $_.action_parameters.rulesets)
    })
    $customExecute = @($CustomRuleset.rules | Where-Object {
        $_.action -eq 'execute' -and $_.enabled -ne $false
    })
    [pscustomobject]@{
        ExecuteCount = $execute.Count
        SkipCount = $skip.Count
        ConditionalCount = $conditional.Count
        OverrideCount = $overrides.Count
        CustomSkipCount = $customSkips.Count
        CustomExecuteCount = $customExecute.Count
        FullyCovered = [bool]($execute.Count -gt 0 -and $conditional.Count -eq 0 -and $skip.Count -eq 0 -and $overrides.Count -eq 0 -and $customSkips.Count -eq 0 -and $customExecute.Count -eq 0)
    }
}
