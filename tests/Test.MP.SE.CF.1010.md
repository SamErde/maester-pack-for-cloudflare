# R2 buckets should have intentional custom-domain exposure

This check reads each bucket's [custom domains](https://developers.cloudflare.com/api/resources/r2/subresources/buckets/subresources/domains/subresources/custom/methods/list/). No enabled domain passes. An enabled domain is **Investigate** by default, or **Fail** when `SeCf.R2MustBePrivate` is `true`.

Review every enabled domain and disable unneeded public access in the R2 bucket settings. A domain row without a boolean `enabled` value is an error, because its exposure cannot be classified. This check does not inspect Worker routes or prove that bucket objects are sensitive.
