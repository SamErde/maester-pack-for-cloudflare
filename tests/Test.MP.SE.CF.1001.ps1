function Test-CfHttpsRedirectSetting {
    <#
    .SYNOPSIS
    Checks the zone-level Always Use HTTPS setting.
    #>
    [MaesterTest(
        Id       = 'MP.SE.CF.1001',
        Title    = 'Always Use HTTPS should be on for the zone',
        Severity = 'High',
        Service  = 'SE.CF.Api'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $value = Get-CfZoneSetting -SettingId 'always_use_https'
    if ($value -notin 'on', 'off') { throw "Unexpected Always Use HTTPS value '$value'." }

    $zoneId = (Get-MtConnectionState).ZoneId
    Add-MtTestResultDetail -Result "Zone $zoneId has Always Use HTTPS set to **$value**; expected **on**. This is the zone-level setting, not a live redirect test."
    $value -eq 'on'
}
