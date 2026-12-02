# Release record

## v0.1.0 historical procedure

[Issue #1](https://github.com/SamErde/maester-pack-for-cloudflare/issues/1) tracked the twelve first-release checks and is closed with its [release receipt](https://github.com/SamErde/maester-pack-for-cloudflare/issues/1#issuecomment-7333526648). [PR #4](https://github.com/SamErde/maester-pack-for-cloudflare/pull/4) merged the implementation and its reviewed live evidence. The published [v0.1.0 release](https://github.com/SamErde/maester-pack-for-cloudflare/releases/tag/v0.1.0) points to `645fb5035cacb42cad669ac21d44fedaebae392b`; its installation smoke test and [public listing](https://packs.maester.cloud/p/se.cf) were verified. At the December 1, 2026 pre-release review the pack was still untagged and unlisted. The following checklist records that first-release process.

## Before the maintainer's decision

1. Run `Test-MtPack -Path .` on stable Maester 3.0.0. Require a valid pack with zero errors and warnings.
2. Run the [synthetic suite](../validation/README.md) and verify the PR checks on the final head.
3. Record the protected preflight SHA and run link. Separately record the privately inspected SHA, check families inspected and any targeted recheck on a later SHA. Identify how each revision was established and mark any unverified SHA as unknown. When reusing evidence, compare those revisions with the candidate and explain which observations still apply. Revalidate changes to executable or API behavior using the [live validation procedure](live-validation.md). Record limits on token visibility, Free default deployment visibility, paid WAF coverage and unavailable R2 jurisdictions.
4. Assess review feedback, resolve addressed findings and merge through the PR. Verify the push-to-main validation on the exact merged candidate, then record the merged SHA, pack version, validations and remaining coverage limits. Present this receipt to the maintainer for a release decision.

## After release approval

1. Confirm the candidate SHA still matches the decision and the manifest. Create the GitHub release tagged `v0.1.0` at that exact SHA. Verify the tag resolves to it and the GitHub release is published as the latest stable release.
2. In a fresh PowerShell 7.4+ session with stable Maester installed, use an empty private project directory. Run `Install-MtPack SamErde/maester-pack-for-cloudflare -Scope Project` and review the prompt. Maester normally enforces a 72-hour cooldown. Wait for eligibility, or explicitly use `-IncludeRecent` for an approved immediate smoke test. Confirm the lock file identifies `samerde.cloudflare`, code `SE.CF`, the release commit and version `0.1.0`. Connect and run the installed pack using that tag's README. [Pack installation](https://maester.dev/docs/commands/Install-MtPack/)
3. After successful release installation and authorization to list the pack, sign in to [Publish a pack](https://packs.maester.cloud/publish) as the repository owner. Select the public repository, check the latest release and review the scan before publishing. Follow any pending index review on the status page. Verify the public listing, version, twelve check IDs, banner and install command. The pack GUID is `7a6908b6-f3ec-4722-9169-bce8547e549a`; the code is `SE.CF`.

## v0.1.1 patch release

[Issue #26](https://github.com/SamErde/maester-pack-for-cloudflare/issues/26) tracks the version and documentation update. [PR #25](https://github.com/SamErde/maester-pack-for-cloudflare/pull/25) merged the authentication fixes to main at `d5d901a31eef383baf0709555dc77b65160573be`. Its [protected validation](https://github.com/SamErde/maester-pack-for-cloudflare/actions/runs/46796706188) and private read-only inspection ran on `7a7496c9d49767a70b4ae4e08e8691fbd0eaa7f9`; the merged commit has the same tree. The [main-push validation](https://github.com/SamErde/maester-pack-for-cloudflare/actions/runs/46798632809) passed. Private tenant details remain outside GitHub.

For a version-and-documentation-only candidate, compare executable files and API behavior with PR #25, reuse its protected and private evidence, and validate the new manifest with stable Maester 3.0.0 strict `Test-MtPack` (zero errors and warnings). Require normal PR checks, which run the synthetic suite automatically. Assess review feedback, merge through the PR and verify the push-to-main check on the exact merge commit. If executable or API behavior changes, repeat the [live validation procedure](live-validation.md).

Present the merged SHA, manifest version, checks and evidence comparison to the maintainer for a release decision. After approval, tag that exact commit `v0.1.1`, publish it as the latest stable GitHub release and leave v0.1.0 untouched. In a fresh private project, install the tagged release with `-IncludeRecent` if Maester's cooldown applies, and verify the lock file's pack ID, version, commit and digest. A second live Cloudflare assessment is unnecessary when executable behavior is unchanged. Verify the [Maester Packs listing](https://packs.maester.cloud/p/se.cf) updates to v0.1.1 with all twelve check IDs, the selected banner and `Install-MtPack SamErde/maester-pack-for-cloudflare`.
