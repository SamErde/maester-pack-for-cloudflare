function Get-CfZone1005Instance {
    [CmdletBinding()]
    param()
    foreach ($zone in (Get-CfZones)) {
        [pscustomobject]@{ Id = $zone.id; Title = "DNSSEC should be active for $($zone.name)"; Data = $zone }
    }
}

function Test-CfDnssecActive {
    <#
    .SYNOPSIS
    Checks that DNSSEC is active for a Cloudflare-authoritative zone.
    #>
    [MaesterTest(
        Id       = 'MP.SE.CF.1005',
        Title    = 'DNSSEC should be active for the authoritative zone',
        Severity = 'High',
        Service  = 'SE.CF.Api',
        InstanceSource = 'Get-CfZone1005Instance'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param($Instance)

    $zoneId = $Instance.Id
    if ($Instance.Data.type -ne 'full') {
        Add-MtTestResultDetail -Result "Zone $zoneId is type **$($Instance.Data.type)**; DNSSEC applicability needs separate assessment." -SkippedBecause NotApplicable
        return
    }
    $result = Invoke-CloudflareAPIRequest -Path "zones/$zoneId/dnssec"
    $status = [string]$result.status
    if ($status -notin 'active', 'pending', 'disabled', 'pending-disabled', 'error') {
        throw "Unexpected DNSSEC status '$status'."
    }

    Add-MtTestResultDetail -Result "Zone $zoneId has DNSSEC status **$status**; expected **active**. This check assumes Cloudflare is authoritative for the zone."
    $status -eq 'active'
}
