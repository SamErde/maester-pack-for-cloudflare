function Get-CfBuckets {
    <#
    .SYNOPSIS
    Discovers R2 buckets across Cloudflare's supported jurisdictions.

    .DESCRIPTION
    Each jurisdiction has independent cursor pagination. A supplied BucketName
    limits the result after discovery. A denied FedRAMP jurisdiction, or a
    first-page HTTP 400 from FedRAMP High without an API code, is returned as
    an unavailable marker so checks report incomplete coverage. Other failed
    reads stop the inventory rather than silently reporting partial coverage.
    #>
    [CmdletBinding()]
    param()

    $connection = Get-MtConnectionState
    if (-not $connection) { throw 'Cloudflare is not connected.' }

    $buckets = [System.Collections.Generic.List[object]]::new()
    $seen = @{}
    foreach ($jurisdiction in 'default', 'eu', 'us', 'fedramp', 'fedramp-high') {
        $cursor = $null
        $seenCursors = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
        $jurisdictionNames = @{}
        $reportedTotal = $null
        for ($page = 1; $page -le 1000; $page++) {
            $path = "accounts/$($connection.AccountId)/r2/buckets?per_page=1000"
            if ($cursor) { $path += '&cursor=' + [uri]::EscapeDataString($cursor) }
            try {
                $response = Invoke-CloudflareAPIRequest -Path $path -Jurisdiction $jurisdiction -IncludeEnvelope
            } catch {
                $message = $_.Exception.Message
                $restrictedDenied = $jurisdiction -in 'fedramp', 'fedramp-high' -and
                    $message -match '\bHTTP 403\b' -and $message -match '\bCloudflare error code: 10003\b'
                $highRejected = $jurisdiction -eq 'fedramp-high' -and
                    $message -match '\bHTTP 400\b' -and $message -notmatch 'Cloudflare error code:'
                if ($page -eq 1 -and ($restrictedDenied -or $highRejected)) {
                    $httpStatus = if ($restrictedDenied) { 403 } else { 400 }
                    $apiCode = if ($restrictedDenied) { '10003' }
                    $responseCode = "HTTP $httpStatus"
                    if ($apiCode) { $responseCode += ", Cloudflare code $apiCode" }
                    $buckets.Add([pscustomobject]@{
                        Name         = $null
                        Jurisdiction = $jurisdiction
                        Unavailable  = $true
                        HttpStatus   = $httpStatus
                        ApiCode      = $apiCode
                        Reason       = "R2 $jurisdiction jurisdiction bucket inventory could not be read ($responseCode). Bucket coverage is incomplete; verify whether this jurisdiction is available to the account."
                        Data         = $null
                    })
                    break
                }
                throw "R2 bucket discovery failed in $jurisdiction jurisdiction. $($_.Exception.Message)"
            }
            if ($response.result.buckets -isnot [array]) { throw "Cloudflare did not return an R2 bucket list for $jurisdiction." }
            $pageTotal = $response.result_info.total_count
            if (-not (Test-CfInventoryCount $pageTotal)) {
                throw "Cloudflare did not return a valid R2 bucket total for $jurisdiction."
            }
            if ($null -eq $reportedTotal) { $reportedTotal = $pageTotal }
            elseif ($reportedTotal -ne $pageTotal) { throw "Cloudflare changed the reported R2 bucket total for $jurisdiction; inventory is uncertain." }
            foreach ($bucket in @($response.result.buckets)) {
                if ([string]::IsNullOrWhiteSpace([string]$bucket.name)) {
                    throw 'Cloudflare returned an R2 bucket without a name.'
                }
                $bucketJurisdiction = if ($bucket.jurisdiction) { [string]$bucket.jurisdiction } else { $jurisdiction }
                if ($bucketJurisdiction -ne $jurisdiction) { throw "Cloudflare returned an R2 bucket outside the requested $jurisdiction jurisdiction." }
                if ($jurisdictionNames.ContainsKey($bucket.name)) { throw "Cloudflare repeated an R2 bucket in $jurisdiction; inventory is uncertain." }
                $jurisdictionNames[$bucket.name] = $true
                $key = "$jurisdiction/$($bucket.name)"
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
            if ([string]::IsNullOrWhiteSpace($nextCursor)) {
                if ($jurisdictionNames.Count -lt $reportedTotal) { throw "Cloudflare returned fewer R2 buckets than its reported total for $jurisdiction; inventory is uncertain." }
                break
            }
            if (-not $seenCursors.Add($nextCursor)) { throw "Cloudflare repeated an R2 cursor for $jurisdiction; inventory is uncertain." }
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
