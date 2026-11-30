# Synthetic pack validation

Maester scans PowerShell code files inside a pack and requires function-only top-level code. The synthetic runner is stored as `Invoke-SyntheticPackTests.ps1.txt` so it is not loaded as pack code. Run it from the pack root in a fresh PowerShell 7.4+ process with Maester 3.0 installed:

```powershell
& ([scriptblock]::Create((Get-Content validation/Invoke-SyntheticPackTests.ps1.txt -Raw)))
```

The runner replaces `Invoke-RestMethod` with a process-local synthetic responder and removes it in `finally`. It never sends Cloudflare requests. It validates `Test-MtPack`, then calls `Invoke-MtTest` for twelve scenarios: a mixed-result account with paginated zones, members, tokens, and R2 buckets; missing permissions; empty inventories; an API error; a truncated member page; a must-be-private R2 policy; absent WAF entry points; WAF skips and overrides; account managed-phase exceptions; unresolved custom ruleset references; dashboard SSO applicability; and optional zone/bucket filters. The baseline also checks that zone discovery is cached across tests and that the documented environment-variable token route connects.

The runner does not meet the live read-only release gate. That gate requires a separately provided account ID and least-privilege Cloudflare token, inspection of resulting rows, and no committed token or sensitive API payload.

The `Validate Cloudflare pack` GitHub workflow runs this same runner on pull requests and pushes to main with Maester 3.0 stable. It does not deploy or release the pack.
