function Test-CfPageCount {
    [CmdletBinding()]
    param($ResultInfo, [int] $ActualCount)

    if ($null -eq $ResultInfo) { return $true }
    if ($ResultInfo -is [System.Collections.IDictionary]) {
        if (-not $ResultInfo.Contains('count')) { return $true }
        $reported = $ResultInfo['count']
    } else {
        if (-not $ResultInfo.PSObject.Properties['count']) { return $true }
        $reported = $ResultInfo.count
    }
    return (Test-CfInventoryCount $reported) -and $reported -eq $ActualCount
}
