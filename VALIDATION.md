# Validation results

Validated on 11 December 2026 against Microsoft SQL Server 2022, version 16.0.1000.6, using Windows authentication and sqlcmd. All seven reviewed exercise files executed successfully against the synthetic SQLPortfolioDemo database.

## Checks that passed

- Marketplace eligibility returns P001 and mixed-channel P002; products with no active Marketplace variant are excluded.
- The sales report has six date/seller/product/channel groups, total quantity 14 and total gross line value 117.
- Two invoices at the same reporting grain merge into one row with quantity 5 and amount 56.
- Injecting a duplicate item-weight record makes the actual report reject the ambiguous join; the probe rolls back afterward.
- Missing item weight remains NULL and is accompanied by a missing-weight line count.
- Two distinct customers sharing a display name remain separate in the customer summary.
- A customer with no orders and an unsold product appear in the respective anti-join outputs.
- Exercise 1 rolls back its update: both original synthetic NKA labels remain present afterward.

The Python verifier executes the actual exercise scripts with sqlcmd, then checks the business invariants above. It does not merely check that files contain SQL keywords.

## Reproduce

Run 00_setup_demo.sql once, then:

```powershell
python verify_demo.py --server lpc:localhost
```

Use your own server name if required. The setup refuses to overwrite an existing database; repeat runs should execute the exercise scripts and verifier only.

## Scope and limitations

Validation uses a deliberately small, newly authored synthetic schema. The original Hospital, Northwind and Sepidar backups were not restored or used during this verification. Source-specific column mapping, production data volume/performance, permissions, invoice status, units, discounts, tax and returns are outside this validation. The reviewed solutions include explicitly documented corrections; preserved original homework files are references, not verified executable entry points. No business impact or production deployment is claimed.
