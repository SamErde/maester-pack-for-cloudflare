function Get-CfR2BucketInstance {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateSet('r2.dev', 'custom-domain')]
        [string] $Exposure
    )

    foreach ($bucket in (Get-CfBuckets)) {
        if ($bucket.Unavailable) {
            $id = "$($bucket.Jurisdiction).access-unavailable"
            $title = "R2 $($bucket.Jurisdiction) jurisdiction inventory unavailable"
        } else {
            $id = "$($bucket.Jurisdiction).$($bucket.Name)"
            $title = "R2 bucket $($bucket.Name) $Exposure exposure"
        }
        [pscustomobject]@{ Id = $id; Title = $title; Data = $bucket }
    }
}
