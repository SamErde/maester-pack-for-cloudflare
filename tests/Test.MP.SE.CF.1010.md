# R2 buckets should have intentional custom-domain exposure

This check reads each bucket's [custom domains](https://developers.cloudflare.com/api/resources/r2/subresources/buckets/subresources/domains/subresources/custom/methods/list/). No enabled domain passes. An enabled domain is **Investigate** by default, or **Fail** when `SeCf.R2MustBePrivate` is `true`.

In an unfiltered run, if Cloudflare denies the first bucket-list request for a FedRAMP jurisdiction with HTTP 403 and code 10003, or returns HTTP 400 without an API code for FedRAMP High, the check reports a **Skipped** row for that jurisdiction. The skip reason states that bucket coverage is incomplete; it does not assert that the jurisdiction has no buckets. A bucket-name filter omits jurisdiction markers and errors if the named bucket was not found. Other inventory failures remain errors.

Review every enabled domain and disable unneeded public access in the R2 bucket settings. A domain row without a boolean `enabled` value is an error, because its exposure cannot be classified. This check does not inspect Worker routes or prove that bucket objects are sensitive. An enabled custom domain may still require authentication through a separate access policy. [Public bucket controls](https://developers.cloudflare.com/r2/buckets/public-buckets/)

<!--- Results --->
%TestResult%
