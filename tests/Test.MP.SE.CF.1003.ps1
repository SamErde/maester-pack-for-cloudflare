function Get-CfZone1003Instance {
    [CmdletBinding()]
    param()
    foreach ($zone in (Get-CfZones)) {
        [pscustomobject]@{ Id = $zone.id; Title = "Minimum visitor TLS should be at least 1.2 for $($zone.name)"; Data = $zone }
    }
}

function Test-CfMinimumTlsVersion {
    <#
    .SYNOPSIS
    Checks that the zone-level minimum visitor TLS version is at least 1.2.
    #>
    [MaesterTest(
        Id       = 'MP.SE.CF.1003',
        Title    = 'Minimum visitor TLS version should be at least 1.2 for the zone',
        Severity = 'High',
        Service  = 'SE.CF.Api',
        InstanceSource = 'Get-CfZone1003Instance'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param($Instance)

    if ($Instance.Data.type -eq 'internal') {
        Add-MtTestResultDetail -Result "Zone $($Instance.Data.name) is an internal DNS zone; public visitor TLS settings do not apply." -SkippedBecause NotApplicable
        return
    }
    $value = Get-CfZoneSetting -ZoneId $Instance.Id -SettingId 'min_tls_version'
    if ($value -notin '1.0', '1.1', '1.2', '1.3') { throw "Unexpected minimum TLS version '$value'." }

    $zoneId = $Instance.Id
    Add-MtTestResultDetail -Result "Zone $zoneId has minimum visitor TLS version **$value**; expected **1.2** or higher. Per-hostname settings may differ."
    [version]$value -ge [version]'1.2'
}
