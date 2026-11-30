function Get-CfZoneSetting {
    <#
    .SYNOPSIS
    Gets and validates one setting for the connected Cloudflare zone.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidatePattern('^[0-9a-fA-F]{32}$')]
        [string] $ZoneId,

        [Parameter(Mandatory)]
        [ValidateSet('always_use_https', 'ssl', 'min_tls_version', 'tls_1_3')]
        [string] $SettingId
    )

    $setting = Invoke-CloudflareAPIRequest -Path "zones/$ZoneId/settings/$SettingId"
    if ($setting.id -cne $SettingId) {
        throw "Cloudflare API returned the wrong setting for $SettingId."
    }
    if ([string]::IsNullOrWhiteSpace([string]$setting.value)) {
        throw "Cloudflare API returned no value for $SettingId."
    }

    [string]$setting.value
}
