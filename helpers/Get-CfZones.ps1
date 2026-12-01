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
    $announcedPages = $null
    for ($page = 1; $page -le 1000; $page++) {
        $path = "zones?account.id=$($connection.AccountId)&type=full,partial,secondary,internal&page=$page&per_page=50"
        $response = Invoke-CloudflareAPIRequest -Path $path -IncludeEnvelope
        if ($response.result -isnot [array]) { throw 'Cloudflare did not return a zone list.' }
        $pageZones = @($response.result)
        $pageSize = if ($null -ne $response.result_info.per_page) { [int]$response.result_info.per_page } else { 50 }
        if ($pageSize -lt 1) { throw "Cloudflare returned an invalid zone page size for page $page." }
        if ($response.result_info -and $response.result_info.PSObject.Properties['count']) {
            $reportedCount = [double]$response.result_info.count
            if ($response.result_info.count -isnot [ValueType] -or [double]::IsNaN($reportedCount) -or
                [double]::IsInfinity($reportedCount) -or [math]::Floor($reportedCount) -ne $reportedCount -or
                $reportedCount -ne $pageZones.Count) {
                throw "Cloudflare zone page $page does not match its reported count."
            }
        }
        if ($null -ne $response.result_info.page -and [int]$response.result_info.page -ne $page) {
            throw "Cloudflare returned the wrong zone page for page $page."
        }
        if ($response.result_info.total_pages) {
            if ($null -ne $announcedPages -and $announcedPages -ne [int]$response.result_info.total_pages) { throw 'Cloudflare changed the zone total page count.' }
            $announcedPages = [int]$response.result_info.total_pages
        }
        if ($page -gt 1 -and $pageZones.Count -eq 0 -and $null -ne $announcedPages -and $announcedPages -ge $page) {
            throw 'Cloudflare returned an empty zone page before completing the inventory.'
        }
        foreach ($zone in $pageZones) {
            if ($null -eq $zone) { continue }
            if ($zone.id -notmatch '^[0-9a-fA-F]{32}$' -or $zone.account.id -ine $connection.AccountId) {
                throw 'Cloudflare returned a zone outside the selected account or without a valid ID.'
            }
            if ($seen.ContainsKey($zone.id)) { throw "Cloudflare repeated zone $($zone.id); inventory is uncertain." }
            $seen[$zone.id] = $true
            $connection.AllowedZoneIds[$zone.id] = $true
            $zones.Add($zone)
        }
        if ($null -ne $announcedPages) {
            if ($page -ge $announcedPages) { break }
        } elseif ($pageZones.Count -lt $pageSize) {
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
