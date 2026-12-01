function Get-CfZone1004Instance {
    [CmdletBinding()]
    param()
    foreach ($zone in (Get-CfZones)) {
        [pscustomobject]@{ Id = $zone.id; Title = "TLS 1.3 should be enabled for $($zone.name)"; Data = $zone }
    }
}

function Test-CfTls13Enabled {
    <#
    .SYNOPSIS
    Checks that TLS 1.3 is enabled for the zone.
    #>
    [MaesterTest(
        Id       = 'MP.SE.CF.1004',
        Title    = 'TLS 1.3 should be enabled for the zone',
        Severity = 'Medium',
        Service  = 'SE.CF.Api',
        InstanceSource = 'Get-CfZone1004Instance'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param($Instance)

    if ($Instance.Data.type -eq 'internal') {
        Add-MtTestResultDetail -Result "Zone $($Instance.Data.name) is an internal DNS zone; public TLS 1.3 settings do not apply." -SkippedBecause NotApplicable
        return
    }
    $value = Get-CfZoneSetting -ZoneId $Instance.Id -SettingId 'tls_1_3'
    if ($value -notin 'on', 'off', 'zrt') { throw "Unexpected TLS 1.3 value '$value'." }

    $zoneId = $Instance.Id
    $note = if ($value -eq 'zrt') { 'The zrt mode also enables 0-RTT, which needs a separate replay-risk review.' } else { 'This check does not assess 0-RTT policy.' }
    Add-MtTestResultDetail -Result "Zone $zoneId has TLS 1.3 set to **$value**; expected **on** or **zrt**. $note"
    $value -in 'on', 'zrt'
}
