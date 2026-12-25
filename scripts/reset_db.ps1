$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
$sql = "TRUNCATE TABLE products; INSERT INTO products(name,price) VALUES ('Produit A',10.99),('Produit B',15.49),('Produit C',7.25);"
$sql | docker compose exec -T mysql mysql -ulab -plabpass products_db
if ($LASTEXITCODE -ne 0) { throw "Reset failed" }
