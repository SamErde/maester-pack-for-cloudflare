function Get-CfZone1001Instance {
    [CmdletBinding()]
    param()
    foreach ($zone in (Get-CfZones)) {
        [pscustomobject]@{ Id = $zone.id; Title = "Always Use HTTPS should be on for $($zone.name)"; Data = $zone }
    }
}

function Test-CfHttpsRedirectSetting {
    <#
    .SYNOPSIS
    Checks the zone-level Always Use HTTPS setting.
    #>
    [MaesterTest(
        Id       = 'MP.SE.CF.1001',
        Title    = 'Always Use HTTPS should be on for the zone',
        Severity = 'High',
        Service  = 'SE.CF.Api',
        InstanceSource = 'Get-CfZone1001Instance'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param($Instance)

    if ($Instance.Data.type -eq 'internal') {
        Add-MtTestResultDetail -Result "Zone $($Instance.Data.name) is an internal DNS zone; public HTTPS redirect settings do not apply." -SkippedBecause NotApplicable
        return
    }
    $value = Get-CfZoneSetting -ZoneId $Instance.Id -SettingId 'always_use_https'
    if ($value -notin 'on', 'off') { throw "Unexpected Always Use HTTPS value '$value'." }

    $zoneId = $Instance.Id
    Add-MtTestResultDetail -Result "Zone $zoneId has Always Use HTTPS set to **$value**; expected **on**. This is the zone-level setting, not a live redirect test."
    $value -eq 'on'
}
