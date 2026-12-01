function Get-CfR2ManagedDomainInstance {
    [CmdletBinding()]
    param()
    Get-CfR2BucketInstance -Exposure 'r2.dev'
}

function Test-CfR2ManagedDomain {
    <#
    .SYNOPSIS
    Reports whether an R2 bucket has its public r2.dev endpoint enabled.
    #>
    [MaesterTest(
        Id = 'MP.SE.CF.1009',
        Title = 'R2 buckets should have intentional r2.dev exposure',
        Severity = 'Medium',
        Service = 'SE.CF.Api',
        InstanceSource = 'Get-CfR2ManagedDomainInstance'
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
    $result = Invoke-CloudflareAPIRequest -Path "accounts/$accountId/r2/buckets/$($bucket.Name)/domains/managed" -Jurisdiction $bucket.Jurisdiction
    $enabled = $result.enabled
    if ($enabled -isnot [bool]) { throw "Cloudflare did not return a Boolean r2.dev enabled state for bucket $($bucket.Name)." }
    $detail = "R2 bucket $($bucket.Name) ($($bucket.Jurisdiction)): r2.dev enabled = **$enabled**; domain = $($result.domain)."
    if ($enabled -and $R2MustBePrivate) {
        Add-MtTestResultDetail -Result "$detail The must-be-private policy is violated."
        return $false
    }
    if ($enabled) {
        Add-MtTestResultDetail -Result "$detail Confirm that public access is intended and that the content is appropriate for anonymous visitors." -Investigate
        return $true
    }
    Add-MtTestResultDetail -Result $detail
    $true
}
