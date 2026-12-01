# R2 buckets should have intentional custom-domain exposure

This check reads each bucket's [custom domains](https://developers.cloudflare.com/api/resources/r2/subresources/buckets/subresources/domains/subresources/custom/methods/list/). No enabled domain passes. An enabled domain is **Investigate** by default, or **Fail** when `SeCf.R2MustBePrivate` is `true`.

If Cloudflare denies the first bucket-list request for a FedRAMP jurisdiction with HTTP 403 and code 10003, or returns HTTP 400 without an API code for FedRAMP High, the check reports a **Skipped** row for that jurisdiction. The skip reason states that bucket coverage is incomplete; it does not assert that the jurisdiction has no buckets. Other inventory failures remain errors.

Review every enabled domain and disable unneeded public access in the R2 bucket settings. A domain row without a boolean `enabled` value is an error, because its exposure cannot be classified. This check does not inspect Worker routes or prove that bucket objects are sensitive.
