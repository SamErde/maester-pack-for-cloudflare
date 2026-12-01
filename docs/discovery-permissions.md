# Account discovery and read permissions

The run requires one 32-character account ID. The connector stores the API token only in Maester session state. `Invoke-CloudflareAPIRequest` accepts GET requests to approved Cloudflare API paths, checks the account ID in account paths, and allows zone paths only after a zone was returned by account-filtered discovery. Successful responses are cached for the connection, including pagination pages and R2 jurisdiction headers. Neither the pack nor its tests bypass that cache.

## Discovery

- Zones: [`GET /zones`](https://developers.cloudflare.com/api/resources/zones/methods/list/) with `account.id`, explicit zone types, and page-number pagination. When Cloudflare supplies a page number or page `count`, discovery checks it against the returned page; `total_count` is unfiltered and is not used to declare this account-filtered inventory complete. An optional Zone ID is verified against the account's returned zones. Each zone becomes its own result row. The inventory includes zones visible to the token, not necessarily every zone in the account.
- R2: [`GET /accounts/{account_id}/r2/buckets`](https://developers.cloudflare.com/api/resources/r2/subresources/buckets/methods/list/) with cursor pagination in each documented jurisdiction: default, EU, US, FedRAMP, and FedRAMP High. The required bucket array and reported total are checked on every page. A changed total, repeated cursor, or fewer distinct bucket names than the reported jurisdiction total produces an inventory-uncertain error, not a clean result. Cloudflare says the total can be eventually consistent for accounts with elevated bucket limits, so a count disagreement does not prove truncation; rerun or inspect it. An optional bucket name limits the rows after discovery. The same jurisdiction header is used to read its bucket domains. HTTP 403 with Cloudflare code 10003 on the first page of a FedRAMP jurisdiction, or HTTP 400 without a code on the first page of FedRAMP High, produces a Skipped row for that jurisdiction in each R2 check. Its reason says coverage there is unknown. Other denied or malformed reads remain errors. [Cloudflare describes FedRAMP access as separately available to Enterprise accounts](https://developers.cloudflare.com/r2/reference/partners/snowflake-regions/).
- Members and account-owned tokens: page-number pagination. Member discovery retains a reported total across later pages and errors if fewer members are returned, even when later responses omit that total. The token request includes expired tokens; its `total_count` is unfiltered, so the token pager continues past short pages and stops on an empty page. A missing permission causes the corresponding instance source to error. An empty list yields no per-resource rows; verify whether that is expected for the token's visibility.

## API token permissions

Cloudflare's permission names may vary in the token UI. The listed permissions are the minimum read capabilities supported by the referenced endpoints; confirm the final token scope against the actual account and zone set.

| Family | Endpoints | Read permission |
| --- | --- | --- |
| Zone discovery | `GET /zones` | Zone Read |
| Zone TLS and HTTPS | `GET /zones/{id}/settings/{setting}` | Zone Settings Read |
| DNSSEC | `GET /zones/{id}/dnssec` | DNS Read |
| Account enforcement and members | `GET /accounts/{id}`, `GET /accounts/{id}/members` | Account Settings Read |
| Account-owned token hygiene | `GET /accounts/{id}/tokens` | Account API Tokens Read |
| R2 inventory and public endpoints | `GET /accounts/{id}/r2/buckets` and bucket domain endpoints | Workers R2 Storage Metadata Read (or broader R2 Read if required by the token UI) |
| Account managed WAF | `GET /accounts/{id}/rulesets/phases/http_request_firewall_managed/entrypoint` | Account WAF Read or Account Rulesets Read |
| Zone managed WAF | `GET /zones/{id}/rulesets/phases/http_request_firewall_managed/entrypoint` | Zone WAF Read |

For API token inventory, Cloudflare documents that a token limited to `list_self` can see only the tokens it created; the pack cannot assert complete inventory from that view. Missing account WAF permission can prevent a zone row from establishing whether an account-level deployment applies. A 404 from a WAF phase entry point is treated as absent configuration; 401/403 and other API failures are errors. Transport errors report the HTTP status, a numeric Cloudflare error code when available, or the exception type; raw API messages and response bodies are not placed in result details.

## Interpretation

The checks read the Cloudflare API snapshot available to this token. Zone-level TLS settings do not prove effective settings for every hostname or request; configuration rules can change behavior. Full origin TLS passes the minimum check but does not validate the origin certificate. TLS 1.3 `zrt` passes but enables 0-RTT, which needs separate replay-risk review. DNSSEC is scored only for full, Cloudflare-authoritative zones. R2 public endpoints may be intentional; a Worker may expose a bucket without either endpoint. WAF expressions, account- and zone-level managed-phase skips, earlier custom-phase skips and custom ruleset references, and overrides need review against real traffic to establish effective coverage.
