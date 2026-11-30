function Get-CfZones {
    <#
    .SYNOPSIS
    Discovers every visible zone in the connected Cloudflare account.

    .DESCRIPTION
    Uses Cloudflare's account filter and numbered pagination. A supplied ZoneId
    limits the returned set after account membership has been verified.
    #>
    [CmdletBinding()]
    param()

    $connection = Get-MtConnectionState
    if (-not $connection) { throw 'Cloudflare is not connected.' }

    $zones = [System.Collections.Generic.List[object]]::new()
    $seen = @{}
    for ($page = 1; $page -le 1000; $page++) {
        $path = "zones?account.id=$($connection.AccountId)&type=full,partial,secondary,internal&page=$page&per_page=50"
        $response = Invoke-CloudflareAPIRequest -Path $path -IncludeEnvelope
        foreach ($zone in @($response.result)) {
            if ($null -eq $zone) { continue }
            if ($zone.id -notmatch '^[0-9a-fA-F]{32}$' -or $zone.account.id -ine $connection.AccountId) {
                throw 'Cloudflare returned a zone outside the selected account or without a valid ID.'
            }
            if (-not $seen.ContainsKey($zone.id)) {
                $seen[$zone.id] = $true
                $connection.AllowedZoneIds[$zone.id] = $true
                $zones.Add($zone)
            }
        }
        if ($page -gt 1 -and @($response.result).Count -eq 0) { throw 'Cloudflare returned an empty zone page before completing the inventory.' }
        if ($response.result_info.total_pages) {
            if ($page -ge [int]$response.result_info.total_pages) { break }
        } elseif (@($response.result).Count -lt 50) {
            break
        }
        if ($page -eq 1000) { throw 'Cloudflare zone pagination exceeded 1000 pages.' }
    }

    if ($connection.ZoneId) {
        $selected = @($zones | Where-Object { $_.id -ieq $connection.ZoneId })
        if ($selected.Count -eq 0) {
            throw "Zone $($connection.ZoneId) was not returned for the selected account."
        }
        return $selected
    }
    $zones
}
