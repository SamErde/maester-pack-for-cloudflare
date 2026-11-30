# R2 buckets should have intentional r2.dev exposure

This check reads the [R2 managed domain](https://developers.cloudflare.com/api/resources/r2/subresources/buckets/subresources/domains/subresources/managed/methods/list/) for every discovered bucket. Disabled passes. Enabled is **Investigate** by default because a public bucket can be intentional; setting `SeCf.R2MustBePrivate` to `true` makes it **Fail**.

Cloudflare's r2.dev endpoint is publicly accessible when enabled. Disable it in the bucket's Public Development URL settings if it is not needed. A disabled endpoint does not prove that no other public route, such as a custom domain or Worker, exposes the bucket.
