function Test-CfTls13Enabled {
    <#
    .SYNOPSIS
    Checks that TLS 1.3 is enabled for the zone.
    #>
    [MaesterTest(
        Id       = 'MP.SE.CF.1004',
        Title    = 'TLS 1.3 should be enabled for the zone',
        Severity = 'Medium',
        Service  = 'SE.CF.Api'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $value = Get-CfZoneSetting -SettingId 'tls_1_3'
    if ($value -notin 'on', 'off', 'zrt') { throw "Unexpected TLS 1.3 value '$value'." }

    $zoneId = (Get-MtConnectionState).ZoneId
    $note = if ($value -eq 'zrt') { 'The zrt mode also enables 0-RTT, which needs a separate replay-risk review.' } else { 'This check does not assess 0-RTT policy.' }
    Add-MtTestResultDetail -Result "Zone $zoneId has TLS 1.3 set to **$value**; expected **on** or **zrt**. $note"
    $value -in 'on', 'zrt'
}
