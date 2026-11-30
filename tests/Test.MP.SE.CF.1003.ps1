function Test-CfMinimumTlsVersion {
    <#
    .SYNOPSIS
    Checks that the zone-level minimum visitor TLS version is at least 1.2.
    #>
    [MaesterTest(
        Id       = 'MP.SE.CF.1003',
        Title    = 'Minimum visitor TLS version should be at least 1.2 for the zone',
        Severity = 'High',
        Service  = 'SE.CF.Api'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $value = Get-CfZoneSetting -SettingId 'min_tls_version'
    if ($value -notin '1.0', '1.1', '1.2', '1.3') { throw "Unexpected minimum TLS version '$value'." }

    $zoneId = (Get-MtConnectionState).ZoneId
    Add-MtTestResultDetail -Result "Zone $zoneId has minimum visitor TLS version **$value**; expected **1.2** or higher. Per-hostname settings may differ."
    [version]$value -ge [version]'1.2'
}
