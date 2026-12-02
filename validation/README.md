# Synthetic pack validation

Maester scans PowerShell code files inside a pack and requires function-only top-level code. The synthetic runner is stored as `Invoke-SyntheticPackTests.ps1.txt` so it is not loaded as pack code. Run it from the pack root in a fresh PowerShell 7.4+ process with Maester 3.0 installed:

```powershell
Import-Module Maester -RequiredVersion 3.0.0
& ([scriptblock]::Create((Get-Content validation/Invoke-SyntheticPackTests.ps1.txt -Raw)))
```

The ordinary CI job also runs static analysis with PSScriptAnalyzer 1.25.0.
From the pack root, reproduce that step with:

```powershell
Import-Module PSScriptAnalyzer -RequiredVersion 1.25.0
& ([scriptblock]::Create((Get-Content validation/Invoke-StaticAnalysis.ps1.txt -Raw)))
```

The gate scans every `.ps1` file in `connector/`, `helpers/` and `tests/`,
and every `.ps1.txt` validation runner. It fails on PowerShell parse errors,
all analyzer errors, and warnings for `PSAvoidUsingInvokeExpression`,
`PSAvoidUsingPlainTextForPassword` and `PSUsePSCredentialType`. Other existing
style warnings are reviewed separately; they are not a count-based CI baseline.

The runner uses synthetic Cloudflare responses and stable Maester 3.0.0. It requires `Test-MtPack` to report a valid pack with zero errors and warnings. The 158 named scenarios include the original 53 and 105 additional cases. Native-check cases exercise `Invoke-MtTest` and verify the expected row count and error IDs. Focused boundary cases exercise connection reset and transport error sanitization, the cache directly, and the public preflight failure path with synthetic commands in an isolated PowerShell process.

The added cases cover Boolean and numeric API fields, incomplete inventories, secondary signing modes, optional membership status, mixed Free and paid zones, rule ordering and exception targets, and the public diagnostic contract. The auth cases assert that a failed connection cannot retain old state, that transport exceptions omit raw details, and that the live preflight rejects a disconnected or all-skipped run. Each successful scenario writes one completion line. The fixture runner removes its mock and clears the synthetic connection in `finally`.

To reproduce a single case in the same fresh session, pass its catalog name to the runner. For example:

```powershell
$runner = [scriptblock]::Create((Get-Content validation/Invoke-SyntheticPackTests.ps1.txt -Raw))
& $runner -ScenarioName 'S3-cache-null', 'F5-mixed-visible-targets'
```

Use `-ContinueOnFailure` to exercise every selected case during a regression comparison. The runner reports the failing names and throws after completion. The ordinary CI workflow uses the full suite on pull requests and pushes to main. See [live validation](../docs/live-validation.md) for the protected preflight and private inventory review.
