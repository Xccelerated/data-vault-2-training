-- Reference implementation used by tests/smoke_test.sh (see tests/README.md).
-- This is a complete, runnable Data Vault build for the webshop source, executed
-- twice by the smoke test to prove every load is idempotent (insert-only, no
-- duplicate hubs/links, satellites only grow on an actual change).

create schema if not exists raw_vault;
create schema if not exists business_vault;
create schema if not exists marts;
