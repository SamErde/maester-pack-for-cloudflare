function Get-CfPagedItems {
    <#
    .SYNOPSIS
    Retrieves all items from a Cloudflare page-numbered list endpoint.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string] $Path
    )

    $separator = if ($Path.Contains('?')) { '&' } else { '?' }
    $allItems = [System.Collections.Generic.List[object]]::new()
    for ($page = 1; $page -le 1000; $page++) {
        $response = Invoke-CloudflareAPIRequest -Path "$Path${separator}page=$page&per_page=50" -IncludeEnvelope
        $items = @($response.result)
        foreach ($item in $items) { if ($null -ne $item) { $allItems.Add($item) } }
        if ($items.Count -eq 0 -and $page -gt 1) { throw "Cloudflare returned an empty page before completing $Path." }
        if ($response.result_info.total_pages) {
            if ($page -ge [int]$response.result_info.total_pages) {
                if ($null -ne $response.result_info.total_count -and $allItems.Count -lt [int]$response.result_info.total_count) { throw "Cloudflare returned fewer items than total_count for $Path." }
                return $allItems.ToArray()
            }
        } elseif ($null -ne $response.result_info.total_count -and $response.result_info.per_page) {
            if ($page * [int]$response.result_info.per_page -ge [int]$response.result_info.total_count) {
                if ($allItems.Count -lt [int]$response.result_info.total_count) { throw "Cloudflare returned fewer items than total_count for $Path." }
                return $allItems.ToArray()
            }
        } elseif ($items.Count -lt 50) {
            if ($null -ne $response.result_info.total_count -and $allItems.Count -lt [int]$response.result_info.total_count) { throw "Cloudflare returned fewer items than total_count for $Path." }
            return $allItems.ToArray()
        }
        if ($page -eq 1000) { throw "Cloudflare pagination exceeded 1000 pages for $Path." }
    }
}
