# What is Data Vault 2.0?

## A step back: where it sits in the warehouse

- Data Vault is a modeling methodology for the **integration and historization layer** of a warehouse (the "raw" layer), not the reporting layer
- Consumers (BI tools, analysts) still typically read from a data mart (often a star schema) built **on top of** the vault
- Think of it as: `Sources -> Staging -> Data Vault (Raw + Business) -> Data Marts`

![Warehouse layers](img/warehouse_layers.svg)

## Data Vault 2.0

- Created by Dan Linstedt; "2.0" adds hash keys, methodology/best practices, and NoSQL/big-data compatibility on top of the original Data Vault 1.0 modeling patterns
- Three core table types, each with one job:
  - **Hubs**: a list of unique business keys for a core business concept (customer, product, order)
  - **Links**: the relationships/transactions between business keys (a customer placing an order)
  - **Satellites**: the descriptive, historized detail hanging off a hub or link (a customer's name and email, over time)
- Everything is **insert-only** - nothing is ever updated or deleted in the raw vault
  - This is what gives you full history and a complete audit trail for free
- Structure (hubs/links) is loaded independently of descriptive detail (satellites), so everything can be loaded **in parallel**, from any number of source systems, without waiting on each other

## Not just modeling

- Data Vault 2.0 is as much a methodology as it is a model: standardized naming conventions, standardized loading patterns, and an agile approach to building the warehouse incrementally
- Because hubs/links/satellites are so mechanical and repetitive to build, most real implementations generate the DDL/DML from metadata (e.g. the dbt package [AutomateDV](https://github.com/Datavault-UK/automate-dv), formerly `dbtvault`) - we'll write it by hand in this book so the pattern sticks, but know that automation exists once you're comfortable

## How this compares to a Star Schema

![Star schema vs Data Vault](img/star_vs_vault.svg)

## Data Vault Project Structure

- **Raw Vault**: hubs, links, satellites loaded exactly as received from source - no business rules applied
- **Business Vault**: derived/calculated structures (PIT tables, bridge tables, computed satellites) that sit on top of the raw vault to make querying easier, without changing the raw vault itself
- **Data Marts**: the star schemas / wide tables that consumers actually query, generated from the vault
