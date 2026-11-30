function Test-CfDnssecActive {
    <#
    .SYNOPSIS
    Checks that DNSSEC is active for a Cloudflare-authoritative zone.
    #>
    [MaesterTest(
        Id       = 'MP.SE.CF.1005',
        Title    = 'DNSSEC should be active for the authoritative zone',
        Severity = 'High',
        Service  = 'SE.CF.Api'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $zoneId = (Get-MtConnectionState).ZoneId
    $result = Invoke-CloudflareAPIRequest -Path "zones/$zoneId/dnssec"
    $status = [string]$result.status
    if ($status -notin 'active', 'pending', 'disabled', 'pending-disabled', 'error') {
        throw "Unexpected DNSSEC status '$status'."
    }

    Add-MtTestResultDetail -Result "Zone $zoneId has DNSSEC status **$status**; expected **active**. This check assumes Cloudflare is authoritative for the zone."
    $status -eq 'active'
}
