# Tests

Two layers, cheapest first:

- `lint_sql.py` - dependency-free static check (balanced quotes/parens, every statement terminated, no empty files) over `sql/` and `fixtures/`. No Docker needed. Run with `python3 tests/lint_sql.py tests/sql`, or `task lint`.
- `smoke_test.sh` - spins up Postgres via `docker compose`, seeds it with the deterministic fixture in `fixtures/` (not the live webshop simulator - see the comment at the top of the script for why), then runs every file in `sql/` end-to-end and checks:
  1. every raw_vault/business_vault table loads at least one row
  2. re-running the exact same load a second time is a true no-op (proves insert-only + change-detection is working; a bug here surfaces as a primary-key violation, not a silent duplicate)
  3. after a new customer shows up and a product's price changes, the next load grows `hub_customer` and `sat_product` by exactly one row each, and leaves `hub_product` untouched

Run with `task test` (runs the lint first, then the smoke test), or directly: `bash tests/smoke_test.sh`. Needs Docker; this is exactly what `.github/workflows/tests.yml` runs on every push/PR.

`sql/` doubles as a complete, working reference implementation of the raw vault + a first business vault table (PIT). It's kept separate from the teaching snippets inlined in `src/*.md` so the book's exercises aren't spoiled by a ready-made answer key, while still giving the test suite (and CI) something real to execute.
