#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Resets only the disposable products table of this lab.
docker compose exec -T mysql mysql -ulab -plabpass products_db <<'SQL'
TRUNCATE TABLE products;
INSERT INTO products(name,price) VALUES ('Produit A',10.99),('Produit B',15.49),('Produit C',7.25);
SQL
