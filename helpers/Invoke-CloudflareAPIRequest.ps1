function Invoke-CloudflareAPIRequest {
    <#
    .SYNOPSIS
    Sends a read-only request to the Cloudflare API for the connected zone.

    .DESCRIPTION
    The path is restricted to this zone's settings and DNSSEC endpoints. This helper
    returns the API result only after checking the response envelope. It never writes
    the token to test details or errors.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidatePattern('^zones/[0-9a-fA-F]{32}/(settings/[a-z0-9_]+|dnssec)$')]
        [string] $Path
    )

    $connection = Get-MtConnectionState
    if (-not $connection -or [string]::IsNullOrWhiteSpace($connection.ApiToken)) {
        throw 'Cloudflare is not connected.'
    }
    if (-not $Path.StartsWith("zones/$($connection.ZoneId)/", [System.StringComparison]::OrdinalIgnoreCase)) {
        throw 'The Cloudflare API path does not belong to the connected zone.'
    }

    $uri = 'https://api.cloudflare.com/client/v4/' + $Path
    $headers = @{ Authorization = "Bearer $($connection.ApiToken)" }
    try {
        $response = Invoke-RestMethod -Method Get -Uri $uri -Headers $headers -TimeoutSec 30 -ErrorAction Stop
    } catch {
        $status = $null
        if ($_.Exception.Response -and $_.Exception.Response.StatusCode) {
            $status = [int]$_.Exception.Response.StatusCode
        }
        if ($status) { throw "Cloudflare API GET failed with HTTP $status for $Path." }
        throw "Cloudflare API GET failed for $Path."
    }

    if ($response.success -ne $true) {
        throw "Cloudflare API reported failure for $Path."
    }
    if ($null -eq $response.result) {
        throw "Cloudflare API returned no result for $Path."
    }

    $response.result
}
