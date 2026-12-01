# First release decision

[Issue #1](https://github.com/SamErde/maester-pack-for-cloudflare/issues/1) tracks the twelve first-release checks. [PR #4](https://github.com/SamErde/maester-pack-for-cloudflare/pull/4) merged the implementation and its reviewed live evidence. Manifest version `0.1.0` is the proposed first release, with tag `v0.1.0`. At the December 1, 2026 pre-release review the pack was untagged and unlisted.

## Before the maintainer's decision

1. Run `Test-MtPack -Path .` on stable Maester 3.0.0. Require a valid pack with zero errors and warnings.
2. Run the [synthetic suite](../validation/README.md) and verify the PR checks on the final head.
3. Record the protected preflight SHA and run link. Separately record the privately inspected SHA, check families inspected and any targeted recheck on a later SHA. Identify how each revision was established and mark any unverified SHA as unknown. When reusing evidence, compare those revisions with the candidate and explain which observations still apply. Revalidate changes to executable or API behavior using the [live validation procedure](live-validation.md). Record limits on token visibility, Free default deployment visibility, paid WAF coverage and unavailable R2 jurisdictions.
4. Assess review feedback, resolve addressed findings and merge through the PR. Verify the push-to-main validation on the exact merged candidate, then record the merged SHA, pack version, validations and remaining coverage limits. Present this receipt to the maintainer for a release decision.

## After release approval

1. Confirm the candidate SHA still matches the decision and the manifest. Create the GitHub release tagged `v0.1.0` at that exact SHA. Verify the tag resolves to it and the GitHub release is published as the latest stable release.
2. In a fresh PowerShell 7.4+ session with stable Maester installed, use an empty private project directory. Run `Install-MtPack SamErde/maester-pack-for-cloudflare -Scope Project` and review the prompt. Maester normally enforces a 72-hour cooldown. Wait for eligibility, or explicitly use `-IncludeRecent` for an approved immediate smoke test. Confirm the lock file identifies `samerde.cloudflare`, code `SE.CF`, the release commit and version `0.1.0`. Connect and run the installed pack using the README. [Pack installation](https://maester.dev/docs/commands/Install-MtPack/)
3. After successful release installation and authorization to list the pack, sign in to [Publish a pack](https://packs.maester.cloud/publish) as the repository owner. Select the public repository, check the latest release and review the scan before publishing. Follow any pending index review on the status page. Verify the public listing, version, twelve check IDs, banner and install command. The pack GUID is `7a6908b6-f3ec-4722-9169-bce8547e549a`; the code is `SE.CF`.
