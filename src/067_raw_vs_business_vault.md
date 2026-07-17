# Raw Vault vs Business Vault

## Raw Vault

- Hubs, links, and satellites loaded **exactly** as received from source
- No business rules, no derived columns, no calculations, no filtering
- If two source systems disagree, both versions are captured (with different `record_source`), rather than one being "corrected"
- This is what makes the raw vault fully auditable - you can always answer "what did the source system say, and when"

## Business Vault

- Extends the raw vault, but never replaces or duplicates its core hubs/links/satellites
- Where derived/computed structures live:
  - PIT tables, bridge tables (previous chapter)
  - Computed/derived satellites (e.g. a `sat_customer_lifetime_value` calculated from orders)
  - Business-rule-driven same-as links or reference/lookup resolution
- Business rules **are** allowed here, unlike the raw vault - this is intentional, so that when a business rule changes, you only reprocess the Business Vault, not the entire raw history

## Why separate them at all?

- If you mix business rules into your raw load, a change in business logic forces you to reload/reinterpret history - expensive, and it destroys your audit trail
- Keeping them separate means: raw vault = "what happened", business vault = "what we currently believe that means"

## Try it yourself

Which of the following belongs in the raw vault vs the business vault, and why?

- A satellite that stores `product.price` exactly as it changes in source
- A calculated `is_vip_customer` flag based on total lifetime spend
- A PIT table snapshotting customer satellites daily
- A same-as link merging two duplicate customer records that were manually identified as the same person

## Links

- [The Business Data Vault](https://www.red-gate.com/blog/data-vault-series-the-business-data-vault/)
