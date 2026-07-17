#!/usr/bin/env bash
# End-to-end smoke test for the Data Vault reference implementation in tests/sql/.
#
# Uses a small deterministic fixture (tests/fixtures/) instead of the live
# webshop simulator: the simulator lives in a separate, private
# Xccelerated/webshop repo cloned over SSH (see Taskfile get/webshop), which a
# CI runner has no credentials for, and its continuous background activity
# would make row counts a moving target anyway. The fixture exercises the
# same schema/edge cases and keeps this test fast, deterministic, and
# runnable with nothing but Docker.
#
# What it proves:
#   1. every raw_vault/business_vault table loads at least one row
#   2. re-running the exact same load a second time changes nothing
#      (true insert-only idempotency - a bug here would surface as a
#      duplicate-key error, since hubs/links have unique/primary key
#      constraints on their hash keys)
#   3. after a genuinely new customer appears and a product's price changes,
#      re-running the load grows hub_customer and sat_product by exactly 1
#      row each, and does NOT touch hub_product (same business key, new
#      descriptive version only)
set -euo pipefail
cd "$(dirname "$0")/.."

COMPOSE="docker compose"
PSQL="$COMPOSE exec -T database psql -U webshop -d webshop -v ON_ERROR_STOP=1"

cleanup() {
  echo "--- tearing down ---"
  $COMPOSE down -v >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "--- starting Postgres ---"
$COMPOSE up -d

echo "--- waiting for Postgres to accept connections ---"
for _ in $(seq 1 30); do
  if $COMPOSE exec -T database pg_isready -U webshop -d webshop >/dev/null 2>&1; then
    break
  fi
  sleep 1
done
$COMPOSE exec -T database pg_isready -U webshop -d webshop

apply() {
  echo "applying $1"
  $PSQL < "$1"
}

run_vault_load() {
  for f in tests/sql/*.sql; do
    apply "$f"
  done
}

TABLES="raw_vault.hub_customer raw_vault.hub_product raw_vault.hub_order raw_vault.hub_payment_provider raw_vault.hub_category raw_vault.link_customer_order raw_vault.link_order_item raw_vault.link_customer_payment_provider raw_vault.link_product_category raw_vault.link_category_hierarchy raw_vault.sat_customer raw_vault.sat_product raw_vault.sat_order raw_vault.sat_order_item raw_vault.sat_payment_provider raw_vault.sat_category raw_vault.eff_sat_customer_payment_provider business_vault.pit_customer"

counts() {
  for t in $TABLES; do
    n=$($COMPOSE exec -T database psql -U webshop -d webshop -t -A -c "select count(*) from $t;" | tr -d '[:space:]')
    echo "$t=$n"
  done
}

get_count() {
  # $1 = counts blob, $2 = table name
  echo "$1" | grep "^$2=" | cut -d= -f2
}

echo "=== seeding fixture source data ==="
apply tests/fixtures/schema.sql
apply tests/fixtures/seed.sql

echo "=== pass 1: build raw vault + business vault from scratch ==="
run_vault_load
counts_1="$(counts)"
echo "$counts_1"

echo "=== checking every table loaded at least one row ==="
fail=0
for t in $TABLES; do
  n=$(get_count "$counts_1" "$t")
  if [ "${n:-0}" -eq 0 ]; then
    echo "FAIL: $t loaded zero rows" >&2
    fail=1
  fi
done
[ "$fail" -eq 0 ] || exit 1
echo "OK - every table has at least one row"

echo "=== pass 2: re-run the exact same load (idempotency check) ==="
run_vault_load
counts_2="$(counts)"

if [ "$counts_1" = "$counts_2" ]; then
  echo "OK - row counts identical after re-running every load with no source changes"
else
  echo "FAIL: row counts changed on a no-op re-run - loads are not idempotent" >&2
  diff <(echo "$counts_1") <(echo "$counts_2") || true
  exit 1
fi

echo "=== pass 3: mutate source (new customer + product price change), reload ==="
apply tests/fixtures/mutate.sql
run_vault_load
counts_3="$(counts)"

hub_customer_1=$(get_count "$counts_1" "raw_vault.hub_customer")
hub_customer_3=$(get_count "$counts_3" "raw_vault.hub_customer")
hub_product_1=$(get_count "$counts_1" "raw_vault.hub_product")
hub_product_3=$(get_count "$counts_3" "raw_vault.hub_product")
sat_product_1=$(get_count "$counts_1" "raw_vault.sat_product")
sat_product_3=$(get_count "$counts_3" "raw_vault.sat_product")

fail=0
if [ "$((hub_customer_1 + 1))" -ne "$hub_customer_3" ]; then
  echo "FAIL: hub_customer expected $((hub_customer_1 + 1)), got $hub_customer_3 (new customer wasn't picked up)" >&2
  fail=1
fi
if [ "$hub_product_1" -ne "$hub_product_3" ]; then
  echo "FAIL: hub_product changed ($hub_product_1 -> $hub_product_3) - a price change should never create a new hub row" >&2
  fail=1
fi
if [ "$((sat_product_1 + 1))" -ne "$sat_product_3" ]; then
  echo "FAIL: sat_product expected $((sat_product_1 + 1)), got $sat_product_3 (price change wasn't historized)" >&2
  fail=1
fi
[ "$fail" -eq 0 ] || exit 1
echo "OK - new customer created exactly one new hub_customer row, price change created exactly one new sat_product row, hub_product untouched"

echo "All smoke tests passed."
