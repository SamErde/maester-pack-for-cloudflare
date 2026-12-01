function Test-CfAccountTwoFactorEnforcement {
    <#
    .SYNOPSIS
    Checks that Cloudflare requires two-factor authentication for account members.
    #>
    [MaesterTest(
        Id = 'MP.SE.CF.1006',
        Title = 'Account membership should require two-factor authentication',
        Severity = 'High',
        Service = 'SE.CF.Api'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [MaesterParameter(Setting = 'SeCf.DashboardSsoEnforced')]
        [bool] $DashboardSsoEnforced = $false
    )

    $accountId = (Get-MtConnectionState).AccountId
    if ($DashboardSsoEnforced) {
        Add-MtTestResultDetail -Result "Account $accountId is marked as using enforced dashboard SSO. Verify MFA at the identity provider." -SkippedBecause NotApplicable
        return
    }

    $account = Invoke-CloudflareAPIRequest -Path "accounts/$accountId"
    if ($account.id -ine $accountId -or $null -eq $account.settings.enforce_twofactor) {
        throw 'Cloudflare account details did not include the expected two-factor enforcement setting.'
    }
    $enforced = [bool]$account.settings.enforce_twofactor
    Add-MtTestResultDetail -Result "Account $accountId reports enforce_twofactor = **$enforced**."
    $enforced
}
