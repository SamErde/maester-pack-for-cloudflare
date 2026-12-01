function Get-CfR2CustomDomainInstance {
    [CmdletBinding()]
    param()
    Get-CfR2BucketInstance -Exposure 'custom-domain'
}

function Test-CfR2CustomDomains {
    <#
    .SYNOPSIS
    Reports enabled public custom domains for each R2 bucket.
    #>
    [MaesterTest(
        Id = 'MP.SE.CF.1010',
        Title = 'R2 buckets should have intentional custom-domain exposure',
        Severity = 'Medium',
        Service = 'SE.CF.Api',
        InstanceSource = 'Get-CfR2CustomDomainInstance'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        $Instance,
        [MaesterParameter(Setting = 'SeCf.R2MustBePrivate')]
        [bool] $R2MustBePrivate = $false
    )

    $bucket = $Instance.Data
    if ($bucket.Unavailable) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason $Instance.Data.Reason
        return
    }
    $accountId = (Get-MtConnectionState).AccountId
    $result = Invoke-CloudflareAPIRequest -Path "accounts/$accountId/r2/buckets/$($bucket.Name)/domains/custom" -Jurisdiction $bucket.Jurisdiction
    if ($null -eq $result.domains) { throw 'Cloudflare did not return the R2 custom domains list.' }
    foreach ($domain in @($result.domains)) {
        if ($null -eq $domain -or $domain.enabled -isnot [bool]) {
            throw "Cloudflare did not return a valid enabled state for an R2 custom domain on bucket $($bucket.Name)."
        }
    }
    $enabled = @($result.domains | Where-Object { $_.enabled -eq $true })
    $names = @($enabled | ForEach-Object { [string]$_.domain })
    $detail = "R2 bucket $($bucket.Name) ($($bucket.Jurisdiction)): $($enabled.Count) enabled custom domain(s)$(if ($names.Count) { ': ' + ($names -join ', ') }); total configured = $(@($result.domains).Count)."
    if ($enabled.Count -and $R2MustBePrivate) {
        Add-MtTestResultDetail -Result "$detail The must-be-private policy is violated."
        return $false
    }
    if ($enabled.Count) {
        Add-MtTestResultDetail -Result "$detail Confirm that each public domain is intended and appropriate." -Investigate
        return $true
    }
    Add-MtTestResultDetail -Result $detail
    $true
}
