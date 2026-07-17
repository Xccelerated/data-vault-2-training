# Before Data Vault: 3NF and Star Schemas Alone Weren't Enough

What were people running into?

- **3NF (Third Normal Form) warehouses**
  - Highly normalized, integrated, but slow to change and expensive to query
  - Adding a new source system often means re-modeling half the warehouse
- **Star schemas / Kimball dimensional models**
  - Great for reporting, but conformed dimensions are built for a specific business process
  - History is handled per-dimension (SCD Type 2), which gets messy once you need full auditability
  - Hard to load in parallel - dimensions and facts have tight, order-dependent dependencies
- **Common pain points across both**
  - Business rules get baked into the model early, so when the rule changes, you re-load history
  - No clean way to track exactly which source system said what, and when
  - Onboarding a new source often means a redesign, not an extension
  - Auditors and regulators want to know: what did we know, and when did we know it?

Data Vault 2.0 (Dan Linstedt) was designed to directly address these: separate the **structure** of the business (keys and relationships, which rarely change) from the **descriptive detail** (which changes constantly) from the **business rules** (which change even more constantly). That separation is what makes the model resilient to change and fully auditable.
