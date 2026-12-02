function Invoke-CloudflareAPIRequest {
    <#
    .SYNOPSIS
    Sends a cached, read-only Cloudflare API request for the connected account.

    .DESCRIPTION
    Only the account and its discovered zones can be queried. The full response
    envelope is available for pagination; the default output is its result. A
    successful response is cached for the life of the Maester connection.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string] $Path,

        [switch] $IncludeEnvelope,

        [switch] $AllowNotFound,

        [ValidateSet('default', 'eu', 'us', 'fedramp', 'fedramp-high')]
        [string] $Jurisdiction = 'default'
    )

    $connection = Get-MtConnectionState
    if (-not $connection -or $connection.ApiToken -isnot [securestring] -or $connection.ApiToken.Length -eq 0) {
        throw 'Cloudflare is not connected.'
    }
    if ($Path -notmatch '^[A-Za-z0-9/_?&=.%,+-]+$' -or $Path.Contains('..')) {
        throw 'The Cloudflare API path contains unsupported characters.'
    }

    $pathOnly = ($Path -split '\?', 2)[0]
    $hexId = '[0-9a-fA-F]{32}'
    if ($pathOnly -eq 'zones') {
        if ($Path -notmatch "(?:^|[?&])account[.]id=$($connection.AccountId)(?:&|$)") {
            throw 'Zone discovery must be filtered to the connected account.'
        }
    } elseif ($pathOnly -match "^accounts/($hexId)(?:/(members|tokens|r2/buckets(?:/[a-z0-9-]+/domains/(?:custom|managed))?|rulesets/(?:phases/http_request_firewall_(?:managed|custom)/entrypoint|$hexId)))?$") {
        if ($Matches[1] -ine $connection.AccountId) {
            throw 'The Cloudflare API path does not belong to the connected account.'
        }
    } elseif ($pathOnly -match "^zones/($hexId)/(settings/[a-z0-9_]+|dnssec|rulesets/(?:phases/http_request_firewall_(?:managed|custom)/entrypoint|$hexId))$") {
        if (-not $connection.AllowedZoneIds.ContainsKey($Matches[1])) {
            throw 'The Cloudflare API path does not belong to a discovered zone in this account.'
        }
    } else {
        throw 'The Cloudflare API path is not an approved read endpoint.'
    }

    $isPhase = $pathOnly -match '/rulesets/phases/http_request_firewall_(?:managed|custom)/entrypoint$'
    if ($AllowNotFound -and -not $isPhase) {
        throw 'AllowNotFound is only supported for a WAF phase entry point.'
    }
    $cacheKey = "$Jurisdiction|$Path"
    if ($connection.ResponseCache.ContainsKey($cacheKey)) {
        $response = $connection.ResponseCache[$cacheKey]
    } else {
        $uri = 'https://api.cloudflare.com/client/v4/' + $Path
        $headers = @{}
        if ($pathOnly -match '/r2/buckets') { $headers['cf-r2-jurisdiction'] = $Jurisdiction }
        try {
            $response = Invoke-RestMethod -Method Get -Uri $uri -Authentication Bearer -Token $connection.ApiToken -Headers $headers -TimeoutSec 30 -ErrorAction Stop
        } catch {
            $failure = $_
            $status = $null
            if ($failure.Exception.Response -and $failure.Exception.Response.StatusCode) {
                $status = [int]$failure.Exception.Response.StatusCode
            }
            if ($status -eq 404 -and $isPhase) {
                # A cached null is reserved for an actual HTTP 404 from a phase endpoint.
                $connection.ResponseCache[$cacheKey] = $null
                $response = $null
            } else {
                $apiCode = $null
                if ($failure.ErrorDetails.Message) {
                    try {
                        $errorBody = $failure.ErrorDetails.Message | ConvertFrom-Json -ErrorAction Stop
                        $candidate = @($errorBody.errors)[0].code
                        if ($null -ne $candidate -and [string]$candidate -match '^[0-9]{1,8}$') { $apiCode = [string]$candidate }
                    } catch { }
                }
                $detail = if ($status) {
                    "Cloudflare API GET returned HTTP $status for $pathOnly."
                } else {
                    $causeType = $failure.Exception.GetType().Name -replace '[^A-Za-z0-9]', ''
                    "Cloudflare API GET failed for $pathOnly (cause type: $causeType)."
                }
                if ($apiCode) { $detail += " Cloudflare error code: $apiCode." }
                if ($status -eq 401 -or $status -eq 403) { $detail += " Check the token's read permissions for this check." }
                # The original transport exception may contain the API response body.
                # Keep only the safe diagnostic, including when callers serialize it.
                throw [System.Exception]::new($detail)
            }
        }
        if (-not $connection.ResponseCache.ContainsKey($cacheKey)) {
            if ($response.success -isnot [bool] -or -not $response.success -or $null -eq $response.result) {
                throw "Cloudflare API returned an unsuccessful or empty response for $pathOnly."
            }
            if ($isPhase) {
                if ($response.result.rules -isnot [array]) {
                    throw "Cloudflare did not return a WAF phase rules array for $pathOnly."
                }
                foreach ($rule in $response.result.rules) {
                    if ($rule.action -isnot [string] -or [string]::IsNullOrWhiteSpace($rule.action)) {
                        throw "Cloudflare returned a WAF phase rule without a valid action for $pathOnly."
                    }
                    if ($rule.action -eq 'execute' -and ($rule.action_parameters.id -isnot [string] -or
                        $rule.action_parameters.id -notmatch '\A[0-9a-f]{32}\z')) {
                        throw "Cloudflare returned a WAF execute rule without a valid ruleset ID for $pathOnly."
                    }
                }
            }
            $connection.ResponseCache[$cacheKey] = $response
        }
    }

    if ($null -eq $response) {
        if (-not $AllowNotFound) { throw "Cloudflare API GET returned HTTP 404 for $pathOnly." }
        if ($IncludeEnvelope) { return [pscustomobject]@{ success = $true; result = $null } }
        return
    }
    if ($IncludeEnvelope) { return $response }
    $response.result
}
