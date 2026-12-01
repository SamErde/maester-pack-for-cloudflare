function Get-CfR2CustomDomainInstance {
    [CmdletBinding()]
    param()
    foreach ($bucket in (Get-CfBuckets)) {
        $title = if ($bucket.Unavailable) { "R2 $($bucket.Jurisdiction) jurisdiction inventory unavailable" } else { "R2 bucket $($bucket.Name) custom-domain exposure" }
        $id = if ($bucket.Unavailable) { "$($bucket.Jurisdiction).access-unavailable" } else { "$($bucket.Jurisdiction).$($bucket.Name)" }
        [pscustomobject]@{ Id = $id; Title = $title; Data = $bucket }
    }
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
        $responseCode = "HTTP $($bucket.HttpStatus)$(if ($bucket.ApiCode) { ", Cloudflare code $($bucket.ApiCode)" })"
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "R2 $($bucket.Jurisdiction) jurisdiction bucket inventory could not be read ($responseCode). Bucket coverage is incomplete; verify whether this jurisdiction is available to the account."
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
