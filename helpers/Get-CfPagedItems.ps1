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
    for ($page = 1; $page -le 1000; $page++) {
        $response = Invoke-CloudflareAPIRequest -Path "$Path${separator}page=$page&per_page=50" -IncludeEnvelope
        $items = @($response.result)
        foreach ($item in $items) { if ($null -ne $item) { $item } }
        if ($response.result_info.total_pages) {
            if ($page -ge [int]$response.result_info.total_pages) { return }
        } elseif ($null -ne $response.result_info.total_count -and $response.result_info.per_page) {
            if ($page * [int]$response.result_info.per_page -ge [int]$response.result_info.total_count) { return }
        } elseif ($items.Count -lt 50) {
            return
        }
        if ($page -eq 1000) { throw "Cloudflare pagination exceeded 1000 pages for $Path." }
    }
}
