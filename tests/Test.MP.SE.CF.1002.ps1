function Get-CfZone1002Instance {
    [CmdletBinding()]
    param()
    foreach ($zone in (Get-CfZones)) {
        [pscustomobject]@{ Id = $zone.id; Title = "Origin SSL/TLS mode should be at least Full for $($zone.name)"; Data = $zone }
    }
}

function Test-CfOriginTlsMode {
    <#
    .SYNOPSIS
    Checks that the zone-level origin SSL/TLS mode is Full or stronger.
    #>
    [MaesterTest(
        Id       = 'MP.SE.CF.1002',
        Title    = 'Origin SSL/TLS mode should be at least Full for the zone',
        Severity = 'High',
        Service  = 'SE.CF.Api',
        InstanceSource = 'Get-CfZone1002Instance'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param($Instance)

    $value = Get-CfZoneSetting -ZoneId $Instance.Id -SettingId 'ssl'
    if ($value -notin 'off', 'flexible', 'full', 'strict', 'origin_pull') { throw "Unexpected origin SSL/TLS mode '$value'." }

    $zoneId = $Instance.Id
    $note = if ($value -eq 'full') { 'Full encrypts the origin connection but does not validate its certificate.' } else { 'Hostname rules or Automatic SSL/TLS may change effective behavior.' }
    Add-MtTestResultDetail -Result "Zone $zoneId has origin SSL/TLS mode **$value**; expected **full** or stronger. $note"
    $value -in 'full', 'strict', 'origin_pull'
}
