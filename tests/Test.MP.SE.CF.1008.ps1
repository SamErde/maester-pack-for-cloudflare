function Get-CfToken1008Instance {
    [CmdletBinding()]
    param()
    $accountId = (Get-MtConnectionState).AccountId
    foreach ($token in (Get-CfPagedItems -Path "accounts/$accountId/tokens?include_expired=true" -TotalCountIsUnfiltered)) {
        if ($token.id -notmatch '^[0-9a-fA-F]{32}$') { throw 'Cloudflare returned an account-owned token without a valid ID.' }
        $name = if ($token.name) { [string]$token.name } else { [string]$token.id }
        [pscustomobject]@{ Id = $token.id; Title = "Account-owned token $name should meet hygiene limits"; Data = $token }
    }
}

function Test-CfAccountTokenHygiene {
    <#
    .SYNOPSIS
    Checks expiry and inactivity of each account-owned Cloudflare API token.
    #>
    [MaesterTest(
        Id = 'MP.SE.CF.1008',
        Title = 'Account-owned API tokens should expire and be used regularly',
        Severity = 'Medium',
        Service = 'SE.CF.Api',
        InstanceSource = 'Get-CfToken1008Instance'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        $Instance,
        [MaesterParameter(Setting = 'SeCf.TokenMaxLifetimeDays')]
        [ValidateRange(1, 36500)]
        [int] $TokenMaxLifetimeDays = 365,
        [MaesterParameter(Setting = 'SeCf.TokenInactivityDays')]
        [ValidateRange(1, 36500)]
        [int] $TokenInactivityDays = 90
    )

    $token = $Instance.Data
    $name = if ($token.name) { [string]$token.name } else { [string]$token.id }
    if ($token.status -in 'disabled', 'expired') {
        Add-MtTestResultDetail -Result "Token $name has status **$($token.status)**; the active-token policy does not apply." -SkippedBecause NotApplicable
        return
    }
    if ($token.status -ne 'active') { throw "Unexpected status for token $name." }

    $problems = [System.Collections.Generic.List[string]]::new()
    $unknown = [System.Collections.Generic.List[string]]::new()
    $now = [datetimeoffset]::UtcNow
    $issued = if ($token.issued_on) { [datetimeoffset]$token.issued_on } else { $null }
    if ($token.expires_on) {
        $expiry = [datetimeoffset]$token.expires_on
        if ($expiry -le $now) { $problems.Add('expiry is in the past') }
        if ($issued -and ($expiry - $issued).TotalDays -gt $TokenMaxLifetimeDays) {
            $problems.Add("lifetime exceeds $TokenMaxLifetimeDays days")
        } elseif (-not $issued) {
            $unknown.Add('issuance time was not returned')
        }
    } else {
        $problems.Add('no expiry was returned')
    }

    $lastActivity = if ($token.last_used_on) { [datetimeoffset]$token.last_used_on } else { $issued }
    if ($lastActivity) {
        if (($now - $lastActivity).TotalDays -gt $TokenInactivityDays) {
            $problems.Add("last use or issuance is older than $TokenInactivityDays days")
        }
    } else {
        $unknown.Add('no last-use or issuance time was returned')
    }

    $observed = "Token $name ($($token.id)): status=$($token.status), issued=$($token.issued_on), expires=$($token.expires_on), last used=$($token.last_used_on)."
    if ($problems.Count -gt 0) {
        Add-MtTestResultDetail -Result "$observed Problems: $($problems -join '; ')."
        return $false
    }
    if ($unknown.Count -gt 0) {
        Add-MtTestResultDetail -Result "$observed Cannot fully assess: $($unknown -join '; ')." -Investigate
        return $true
    }
    Add-MtTestResultDetail -Result "$observed Lifetime and inactivity are within configured limits."
    $true
}
