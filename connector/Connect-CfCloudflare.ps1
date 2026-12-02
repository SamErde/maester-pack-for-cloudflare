function Connect-CfCloudflare {
    <#
    .SYNOPSIS
    Keeps a Cloudflare account connection for this Maester session.
    #>
    [System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingConvertToSecureStringWithPlainText', '', Justification = 'Existing string inputs are converted immediately for protected connection state.')]
    [CmdletBinding()]
    param(
        [string] $AccountId,
        [string] $ZoneId,
        [string] $BucketName,
        [object] $ApiToken
    )

    # A failed reconnection must not leave an earlier account or token active,
    # including when the session's WhatIf preference is set.
    Clear-MtConnectionState -WhatIf:$false -Confirm:$false

    if ($AccountId -notmatch '\A[0-9a-fA-F]{32}\z') {
        throw 'AccountId must be the 32-character hexadecimal ID of one Cloudflare account.'
    }
    if ($ZoneId -and $ZoneId -notmatch '\A[0-9a-fA-F]{32}\z') {
        throw 'ZoneId must be a 32-character hexadecimal Cloudflare zone ID when supplied.'
    }
    if ($BucketName -and $BucketName -notmatch '\A[a-z0-9][a-z0-9-]{1,62}[a-z0-9]\z') {
        throw 'BucketName must be a valid R2 bucket name when supplied.'
    }
    if ($ApiToken -is [string] -and -not [string]::IsNullOrWhiteSpace($ApiToken)) {
        # Environment variables and existing callers supply strings.
        $ApiToken = ConvertTo-SecureString -String $ApiToken -AsPlainText -Force
    }
    if ($ApiToken -isnot [securestring] -or $ApiToken.Length -eq 0) {
        throw 'ApiToken must be a nonempty SecureString or string. Supply it with -ServiceSetting or MAESTER_SE_CF_API_APITOKEN.'
    }
    $protectedToken = $ApiToken.Copy()
    $protectedToken.MakeReadOnly()

    # Cursor values are opaque and case-sensitive, including in cached request paths.
    $value = @{
        AccountId      = $AccountId.ToLowerInvariant()
        ZoneId         = if ($ZoneId) { $ZoneId.ToLowerInvariant() } else { $null }
        BucketName     = $BucketName
        ApiToken       = $protectedToken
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
    [bool]($connection -and $connection.AccountId -match '\A[0-9a-fA-F]{32}\z' -and $connection.ApiToken -is [securestring] -and $connection.ApiToken.Length -gt 0)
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
