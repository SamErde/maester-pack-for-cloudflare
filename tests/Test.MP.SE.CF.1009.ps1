function Get-CfR2ManagedDomainInstance {
    [CmdletBinding()]
    param()
    foreach ($bucket in (Get-CfBuckets)) {
        $title = if ($bucket.Unavailable) { "R2 $($bucket.Jurisdiction) jurisdiction inventory unavailable" } else { "R2 bucket $($bucket.Name) r2.dev exposure" }
        $id = if ($bucket.Unavailable) { "$($bucket.Jurisdiction).access-unavailable" } else { "$($bucket.Jurisdiction).$($bucket.Name)" }
        [pscustomobject]@{ Id = $id; Title = $title; Data = $bucket }
    }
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
        $responseCode = "HTTP $($bucket.HttpStatus)$(if ($bucket.ApiCode) { ", Cloudflare code $($bucket.ApiCode)" })"
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "R2 $($bucket.Jurisdiction) jurisdiction bucket inventory could not be read ($responseCode). Bucket coverage is incomplete; verify whether this jurisdiction is available to the account."
        return
    }
    $accountId = (Get-MtConnectionState).AccountId
    $result = Invoke-CloudflareAPIRequest -Path "accounts/$accountId/r2/buckets/$($bucket.Name)/domains/managed" -Jurisdiction $bucket.Jurisdiction
    if ($null -eq $result.enabled) { throw 'Cloudflare did not return the r2.dev enabled state.' }
    $enabled = [bool]$result.enabled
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
