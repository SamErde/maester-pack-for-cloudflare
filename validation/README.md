# Synthetic pack validation

Maester scans PowerShell code files inside a pack and requires function-only top-level code. The synthetic runner is stored as `Invoke-SyntheticPackTests.ps1.txt` so it is not loaded as pack code. Run it from the pack root in a fresh PowerShell 7.4+ process with Maester 3.0 installed:

```powershell
& ([scriptblock]::Create((Get-Content validation/Invoke-SyntheticPackTests.ps1.txt -Raw)))
```

The runner replaces `Invoke-RestMethod` with a process-local synthetic responder and removes it in `finally`. It never sends Cloudflare requests. It validates `Test-MtPack`, then calls `Invoke-MtTest` for 52 scenarios covering account, zone, member, token, R2, and WAF outcomes; pagination boundaries and incomplete inventories; malformed API data; denied permissions and sanitized transport diagnostics; internal, paused, and inactive zone applicability; SSO; and resource filters. Every scenario checks its exact row count and expected error IDs. The baseline asserts outcomes for all twelve checks, cache reuse, and the documented environment-variable token route.

The runner does not meet the live read-only release gate. That gate requires a separately provided account ID and least-privilege Cloudflare token, inspection of resulting rows, and no committed token or sensitive API payload.

The `Validate Cloudflare pack` GitHub workflow runs this same runner on pull requests and pushes to main with Maester 3.0 stable. It does not deploy or release the pack.

The separate [live validation guide](../docs/live-validation.md) explains the GitHub environment and PR label used for a credential-backed API preflight. That public workflow withholds result details; private inspection is still required for the release gate.
