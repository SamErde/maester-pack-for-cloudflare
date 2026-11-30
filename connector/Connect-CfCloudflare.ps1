function Connect-CfCloudflare {
    <#
    .SYNOPSIS
    Keeps a zone-scoped Cloudflare API token for this Maester session.
    #>
    [CmdletBinding()]
    param(
        [string] $ZoneId,
        [string] $ApiToken
    )

    if ($ZoneId -notmatch '^[0-9a-fA-F]{32}$') {
        throw 'ZoneId must be the 32-character hexadecimal ID of one Cloudflare zone.'
    }
    if ([string]::IsNullOrWhiteSpace($ApiToken)) {
        throw 'ApiToken is required. Supply it with -ServiceSetting or MAESTER_SE_CF_API_APITOKEN.'
    }

    Set-MtConnectionState -Value @{ ZoneId = $ZoneId.ToLowerInvariant(); ApiToken = $ApiToken } -Tenant $ZoneId.ToLowerInvariant()
}

function Test-CfCloudflare {
    <#
    .SYNOPSIS
    Returns true when a zone and API token are present in this session.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $connection = Get-MtConnectionState
    [bool]($connection -and $connection.ZoneId -match '^[0-9a-fA-F]{32}$' -and -not [string]::IsNullOrWhiteSpace($connection.ApiToken))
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
