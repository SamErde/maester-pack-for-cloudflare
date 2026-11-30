function Get-CfPagedItems {
    <#
    .SYNOPSIS
    Retrieves all items from a Cloudflare page-numbered list endpoint.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string] $Path,

        [switch] $TotalCountIsUnfiltered
    )

    $separator = if ($Path.Contains('?')) { '&' } else { '?' }
    $allItems = [System.Collections.Generic.List[object]]::new()
    $announcedPages = $null
    for ($page = 1; $page -le 1000; $page++) {
        $response = Invoke-CloudflareAPIRequest -Path "$Path${separator}page=$page&per_page=50" -IncludeEnvelope
        $items = @($response.result)
        if ($null -ne $response.result_info.page -and [int]$response.result_info.page -ne $page) {
            throw "Cloudflare returned the wrong page for $Path page $page."
        }
        if ($response.result_info -and $response.result_info.PSObject.Properties['count']) {
            $reportedCount = [double]$response.result_info.count
            if ($response.result_info.count -isnot [ValueType] -or [double]::IsNaN($reportedCount) -or
                [double]::IsInfinity($reportedCount) -or [math]::Floor($reportedCount) -ne $reportedCount -or
                $reportedCount -ne $items.Count) {
                throw "Cloudflare page $page does not match its reported count for $Path."
            }
        }
        $pageSize = if ($null -ne $response.result_info.per_page) { [int]$response.result_info.per_page } else { 50 }
        if ($pageSize -lt 1) { throw "Cloudflare returned an invalid page size for $Path." }
        foreach ($item in $items) { if ($null -ne $item) { $allItems.Add($item) } }
        if (-not $TotalCountIsUnfiltered -and $response.result_info.total_pages) {
            if ($null -ne $announcedPages -and $announcedPages -ne [int]$response.result_info.total_pages) { throw "Cloudflare changed the total page count for $Path." }
            $announcedPages = [int]$response.result_info.total_pages
        }
        if ($items.Count -eq 0 -and $page -gt 1 -and -not $TotalCountIsUnfiltered -and
            (($null -ne $announcedPages -and $announcedPages -ge $page) -or
             ($null -ne $response.result_info.total_count -and $allItems.Count -lt [int]$response.result_info.total_count))) {
            throw "Cloudflare returned an empty page before completing $Path."
        }
        if (-not $TotalCountIsUnfiltered -and $null -ne $announcedPages) {
            if ($page -ge $announcedPages) {
                if ($null -ne $response.result_info.total_count -and $allItems.Count -lt [int]$response.result_info.total_count) { throw "Cloudflare returned fewer items than total_count for $Path." }
                return $allItems.ToArray()
            }
        } elseif (-not $TotalCountIsUnfiltered -and $null -ne $response.result_info.total_count -and $response.result_info.per_page) {
            if ($page * [int]$response.result_info.per_page -ge [int]$response.result_info.total_count) {
                if ($allItems.Count -lt [int]$response.result_info.total_count) { throw "Cloudflare returned fewer items than total_count for $Path." }
                return $allItems.ToArray()
            }
        } elseif ($items.Count -lt $pageSize) {
            if (-not $TotalCountIsUnfiltered -and $null -ne $response.result_info.total_count -and $allItems.Count -lt [int]$response.result_info.total_count) { throw "Cloudflare returned fewer items than total_count for $Path." }
            return $allItems.ToArray()
        }
        if ($page -eq 1000) { throw "Cloudflare pagination exceeded 1000 pages for $Path." }
    }
}
