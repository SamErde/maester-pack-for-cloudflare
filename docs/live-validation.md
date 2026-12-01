# Protected live validation

The protected preflight passed on implementation head `04f83aff0b0ffed245b982f4124e37769543eead` with stable Maester 3.0.0 and no Error rows. PR #4 records private inspection of real R2 rows and the account, member, zone, R2 and WAF result shapes. A targeted private WAF recheck completed after the final change. The public record does not establish complete token inventory, Free Managed Ruleset evaluation or successful bucket reads in every FedRAMP jurisdiction. [Protected run](https://github.com/SamErde/maester-pack-for-cloudflare/actions/runs/46652239497) · [Merged implementation and sanitized findings](https://github.com/SamErde/maester-pack-for-cloudflare/pull/4)

## What the preflight verifies

The workflow installs the validated checkout, connects with a read-only API token and runs all twelve checks. It requires rows for the two account-wide checks and fails on any Error row. Failed, Investigate and Skipped rows can accompany a successful preflight. A successful run alone cannot establish which resources were visible or whether they met policy.

## Repeating validation after behavior changes

1. Follow the [permission matrix](discovery-permissions.md). Scope a short-lived token to one account and the intended zones. Store the token and account ID in the protected environment as `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID`.
2. Review the [workflow](../.github/workflows/live-cloudflare-validation.yml) and the exact candidate diff before allowing secrets. The current workflow accepts only a same-repository label event for PR #6, following the protected run for PR #4. For a future implementation PR, update that gate and the environment's permitted PR merge ref through the repository's review process. Verify required reviewer protection before applying the `cloudflare-live-validation` label and approving the job for the reviewed head.
3. Inspect the same revision privately using the [README walkthrough](../README.md#run-your-first-assessment). For a repeat on a candidate, check out its exact reviewed SHA before validating and installing. Compare account, member, account-owned token, zone, R2 and WAF rows with expected inventory. Record whether each family produced assessable rows. Check skipped jurisdictions and distinguish Free-plan applicability from positive paid-ruleset coverage.
4. Record the tested SHA, workflow outcome, private inspection conclusion and coverage limits. Keep tokens, raw responses, resource identifiers and detailed reports out of GitHub. Public failure diagnostics are limited to phases, check IDs, fixed R2 categories, jurisdictions and numeric codes.

Documentation and artwork changes reuse the reviewed implementation evidence. A change to API or executable behavior requires another protected run and private inspection.
