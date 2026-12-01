# R2 buckets should have intentional r2.dev exposure

This check reads the [R2 managed domain](https://developers.cloudflare.com/api/resources/r2/subresources/buckets/subresources/domains/subresources/managed/methods/list/) for every discovered bucket. A Boolean `enabled` value of false passes. True is **Investigate** by default because a public bucket can be intentional. Setting `SeCf.R2MustBePrivate` to `true` makes it **Fail**. A missing or non-Boolean value produces an **Error** under either policy.

In an unfiltered run, if Cloudflare denies the first bucket-list request for a FedRAMP jurisdiction with HTTP 403 and code 10003, or returns HTTP 400 without an API code for FedRAMP High, the check reports a **Skipped** row for that jurisdiction. The skip reason states that bucket coverage is incomplete; it does not assert that the jurisdiction has no buckets. A bucket-name filter omits jurisdiction markers and errors if the named bucket was not found. Other inventory failures remain errors.

Cloudflare's r2.dev endpoint is publicly accessible when enabled. Disable it in the bucket's Public Development URL settings if it is not needed. A disabled endpoint does not prove that no other public route, such as a custom domain or Worker, exposes the bucket. [Public bucket controls](https://developers.cloudflare.com/r2/buckets/public-buckets/)

<!--- Results --->
%TestResult%
