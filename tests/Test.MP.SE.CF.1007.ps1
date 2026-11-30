function Get-CfMember1007Instance {
    [CmdletBinding()]
    param()
    $accountId = (Get-MtConnectionState).AccountId
    foreach ($member in (Get-CfPagedItems -Path "accounts/$accountId/members")) {
        if ($member.id -notmatch '^[0-9a-fA-F]{32}$') { throw 'Cloudflare returned an account member without a valid ID.' }
        $name = if ($member.user.email) { [string]$member.user.email } else { [string]$member.id }
        [pscustomobject]@{ Id = $member.id; Title = "Account member $name should use MFA"; Data = $member }
    }
}

function Test-CfMemberMfa {
    <#
    .SYNOPSIS
    Checks Cloudflare two-factor status for each accepted account member.
    #>
    [MaesterTest(
        Id = 'MP.SE.CF.1007',
        Title = 'Account members should use MFA',
        Severity = 'High',
        Service = 'SE.CF.Api',
        InstanceSource = 'Get-CfMember1007Instance'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        $Instance,
        [MaesterParameter(Setting = 'SeCf.DashboardSsoEnforced')]
        [bool] $DashboardSsoEnforced = $false
    )

    $member = $Instance.Data
    $name = if ($member.user.email) { [string]$member.user.email } else { [string]$member.id }
    if ($member.status -ne 'accepted') {
        Add-MtTestResultDetail -Result "Member $name has invitation status **$($member.status)**; MFA cannot be assessed until acceptance." -SkippedBecause NotApplicable
        return
    }
    if ($DashboardSsoEnforced) {
        Add-MtTestResultDetail -Result "Member $name is covered by the operator's enforced dashboard SSO assertion. Verify MFA at the identity provider." -SkippedBecause NotApplicable
        return
    }
    if ($null -eq $member.user.two_factor_authentication_enabled) {
        throw "Cloudflare did not return a two-factor status for member $name."
    }
    $enabled = [bool]$member.user.two_factor_authentication_enabled
    Add-MtTestResultDetail -Result "Member $name reports two_factor_authentication_enabled = **$enabled**. This API field does not assess API token authentication."
    $enabled
}
