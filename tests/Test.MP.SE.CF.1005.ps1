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
    if ($Instance.Data.type -notin 'full', 'secondary') {
        Add-MtTestResultDetail -Result "Zone $zoneId is type **$($Instance.Data.type)**; DNSSEC applicability needs separate assessment." -SkippedBecause NotApplicable
        return
    }
    $result = Invoke-CloudflareAPIRequest -Path "zones/$zoneId/dnssec"
    $status = [string]$result.status
    if ($Instance.Data.type -eq 'secondary') {
        $presigned = $result.dnssec_presigned
        $multiSigner = $result.dnssec_multi_signer
        $presignedEnabled = $presigned -is [bool] -and $presigned
        $multiSignerEnabled = $multiSigner -is [bool] -and $multiSigner
        $mode = if ($presignedEnabled -and $multiSignerEnabled) {
            'The pre-signed and multi-signer flags conflict because both are enabled.'
        } elseif ($presignedEnabled) {
            'Pre-signed mode is enabled.'
        } elseif ($multiSignerEnabled) {
            'Multi-signer mode is enabled.'
        } elseif ($status -eq 'active' -and $presigned -is [bool] -and $multiSigner -is [bool]) {
            'Both mode flags are false, consistent with live signing.'
        } else {
            'The signing mode is undetermined.'
        }
        if ([string]::IsNullOrWhiteSpace($status)) { $status = 'unreported' }
        Add-MtTestResultDetail -Result "Secondary zone $zoneId reports DNSSEC status **$status**. $mode Verify the parent NS and DS records and compare the primary DNSKEY with the keys served by the delegated nameservers." -Investigate
        return $true
    }
    if ($status -notin 'active', 'pending', 'disabled', 'pending-disabled', 'error') {
        throw "Unexpected DNSSEC status '$status'."
    }

    Add-MtTestResultDetail -Result "Zone $zoneId has DNSSEC status **$status**; expected **active**. This check assumes Cloudflare is authoritative for the zone."
    $status -eq 'active'
}
