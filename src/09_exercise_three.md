# Exercise Three

## Advanced patterns

1. **Hierarchical link**: build `link_category_hierarchy` off `category.parent`, and write a recursive query (`WITH RECURSIVE`) that returns the full category path (e.g. `Electronics > Audio > Headphones`) for any product
2. **Effectivity satellite**: build one for `link_customer_payment_provider` that tracks when a customer's payment method relationship started/ended. Simulate an "end" by picking a handful of rows and treating them as no-longer-active - what does your load logic need to check before writing an `effective_to`?
3. **Same-as link**: pick a handful of customers with near-duplicate emails/names (or synthesize a couple by hand), and build a Business Vault same-as link that marks them as the same underlying person, without altering anything in `hub_customer` or `sat_customer`
4. **Business rule change without reloading history**: add a new business rule to your `is_vip_customer` style calculated satellite (from [Raw Vault vs Business Vault](./067_raw_vs_business_vault.md)) and confirm you only need to reprocess the Business Vault, not `raw_vault`, to see the new rule reflected historically

- Explore automation options once the manual pattern feels natural:
  - **[AutomateDV](https://github.com/Datavault-UK/automate-dv)** (formerly `dbtvault`): generates hub/link/satellite DDL+DML from metadata, using dbt - this is what most real Data Vault implementations use instead of hand-written SQL
  - **[datavault4dbt](https://github.com/ScalefreeCOM/datavault4dbt)**: Scalefree's take on the same idea, including built-in PIT/bridge/staging support
  - if you've been through [dbt-training](https://github.com/Xccelerated/dbt-training), try re-implementing `hub_customer` and `sat_customer` using one of these packages, and compare against your hand-written version
- [Data Vault Alliance](https://datavaultalliance.com/) and [dv2.org](https://www.dv2.org/) for the full methodology beyond what's covered in this book
