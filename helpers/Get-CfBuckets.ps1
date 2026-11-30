function Get-CfBuckets {
    <#
    .SYNOPSIS
    Discovers R2 buckets across Cloudflare's supported jurisdictions.

    .DESCRIPTION
    Each jurisdiction has independent cursor pagination. A supplied BucketName
    limits the result after discovery. A failed jurisdiction read stops this
    inventory so the check cannot silently report partial coverage.
    #>
    [CmdletBinding()]
    param()

    $connection = Get-MtConnectionState
    if (-not $connection) { throw 'Cloudflare is not connected.' }

    $buckets = [System.Collections.Generic.List[object]]::new()
    $seen = @{}
    foreach ($jurisdiction in 'default', 'eu', 'us', 'fedramp', 'fedramp-high') {
        $cursor = $null
        for ($page = 1; $page -le 1000; $page++) {
            $path = "accounts/$($connection.AccountId)/r2/buckets?per_page=1000"
            if ($cursor) { $path += '&cursor=' + [uri]::EscapeDataString($cursor) }
            $response = Invoke-CloudflareAPIRequest -Path $path -Jurisdiction $jurisdiction -IncludeEnvelope
            foreach ($bucket in @($response.result.buckets)) {
                if ($null -eq $bucket) { continue }
                if ([string]::IsNullOrWhiteSpace([string]$bucket.name)) {
                    throw 'Cloudflare returned an R2 bucket without a name.'
                }
                $bucketJurisdiction = if ($bucket.jurisdiction) { [string]$bucket.jurisdiction } else { $jurisdiction }
                $key = "$bucketJurisdiction/$($bucket.name)"
                if (-not $seen.ContainsKey($key)) {
                    $seen[$key] = $true
                    $buckets.Add([pscustomobject]@{
                        Name         = [string]$bucket.name
                        Jurisdiction = $bucketJurisdiction
                        Data         = $bucket
                    })
                }
            }
            $nextCursor = [string]$response.result_info.cursor
            if ([string]::IsNullOrWhiteSpace($nextCursor)) { break }
            if ($nextCursor -eq $cursor) { throw "Cloudflare repeated the R2 cursor for $jurisdiction." }
            $cursor = $nextCursor
            if ($page -eq 1000) { throw "Cloudflare R2 pagination exceeded 1000 pages for $jurisdiction." }
        }
    }

    if ($connection.BucketName) {
        $selected = @($buckets | Where-Object { $_.Name -eq $connection.BucketName })
        if ($selected.Count -eq 0) { throw "R2 bucket $($connection.BucketName) was not returned for the selected account." }
        return $selected
    }
    $buckets
}
