function Connect-CfCloudflare {
    <#
    .SYNOPSIS
    Keeps a Cloudflare account connection for this Maester session.
    #>
    [CmdletBinding()]
    param(
        [string] $AccountId,
        [string] $ZoneId,
        [string] $BucketName,
        [string] $ApiToken
    )

    if ($AccountId -notmatch '^[0-9a-fA-F]{32}$') {
        throw 'AccountId must be the 32-character hexadecimal ID of one Cloudflare account.'
    }
    if ($ZoneId -and $ZoneId -notmatch '^[0-9a-fA-F]{32}$') {
        throw 'ZoneId must be a 32-character hexadecimal Cloudflare zone ID when supplied.'
    }
    if ($BucketName -and $BucketName -notmatch '^[a-z0-9][a-z0-9-]{1,62}[a-z0-9]$') {
        throw 'BucketName must be a valid R2 bucket name when supplied.'
    }
    if ([string]::IsNullOrWhiteSpace($ApiToken)) {
        throw 'ApiToken is required. Supply it with -ServiceSetting or MAESTER_SE_CF_API_APITOKEN.'
    }

    # Cursor values are opaque and case-sensitive, including in cached request paths.
    $value = @{
        AccountId      = $AccountId.ToLowerInvariant()
        ZoneId         = if ($ZoneId) { $ZoneId.ToLowerInvariant() } else { $null }
        BucketName     = $BucketName
        ApiToken       = $ApiToken
        ResponseCache  = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
        AllowedZoneIds = @{}
    }
    Set-MtConnectionState -Value $value -Account $value.AccountId
}

function Test-CfCloudflare {
    <#
    .SYNOPSIS
    Returns true when an account ID and API token are present in this session.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $connection = Get-MtConnectionState
    [bool]($connection -and $connection.AccountId -match '^[0-9a-fA-F]{32}$' -and -not [string]::IsNullOrWhiteSpace($connection.ApiToken))
}

function Disconnect-CfCloudflare {
    <#
    .SYNOPSIS
    Clears the Cloudflare connection from this Maester session.
    #>
    [CmdletBinding()]
    param()

    Clear-MtConnectionState
}
