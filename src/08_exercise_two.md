# Exercise Two

## Business Vault: PIT tables and a Data Mart

1. Build a PIT table, `business_vault.pit_customer`, snapshotting `sat_customer` daily for the last 30 days (or since you started loading, whichever is shorter)
2. Build a PIT table, `business_vault.pit_product`, snapshotting `sat_product` the same way - `price` and `discount_percent` change, so this should let you answer "what did this product cost on date X" with a simple lookup instead of a satellite scan
3. On top of both PIT tables, build a simple star-schema style data mart table, `marts.fct_order_item`, joining `link_order_item` + `sat_order_item` + the relevant PIT snapshots, so a single query gives you order line items with the customer and product detail that was current *at the time of the order*
4. Compare: write the same query directly against the raw satellites (no PIT tables) and note the difference in complexity

Stretch Goal:

- Build a bridge table resolving the full `customer -> order -> order_item -> product -> category` path, and use it to answer "how many distinct categories has each customer purchased from" in a single join instead of chaining every link/hub together by hand
