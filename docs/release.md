# First release procedure

Issue [#1](https://github.com/SamErde/maester-pack-for-cloudflare/issues/1) is the release plan. Keep the repository untagged and the pack unlisted until these gates are complete:

1. `Test-MtPack -Path .` is valid with no errors or warnings on Maester 3.0 stable.
2. The synthetic `Invoke-MtTest` runner passes, including pagination, cache behavior, missing permissions, empty inventories, API failures, policy outcomes, SSO, and WAF skips/overrides. The pull-request validation workflow is green on the exact release commit.
3. Run the pack against a real Cloudflare account using an explicit account ID and least-privilege read-only token. Inspect account, member, token, zone, R2, and WAF rows and investigate any unexpected result or API shape. Do not commit the token, response payloads, or sensitive report details.
4. Review and resolve material PR feedback, then verify checks on the resulting head. Merge through the PR.
5. Create the first GitHub release and version tag only from the reviewed, merged commit. Confirm that `Install-MtPack SamErde/maester-pack-for-cloudflare` installs that release.
6. Use [packs.maester.cloud/publish](https://packs.maester.cloud/publish) to select this public repository, check its latest release, and publish it to the Maester Packs index. This registers its existing GUID and `SE.CF` code to the repository owner. Confirm its index page or status page.

The index reads the latest GitHub release. Publishing the repository or merging the development PR alone does not register the pack. No release or index action should occur before the live gate and reviewed PR are complete.
