# Source review and adaptations

The original seven files were selected from homework bearing Vajiheh Montazertorbati's name. Source hashes are recorded in reference/source_manifest.json. Their inclusion documents coursework provenance, rather than claiming that later fixture construction or review fixes were present in the original submissions.

| Exercise | Original behavior or issue | Reviewed solution |
| --- | --- | --- |
| 1 | Original UPDATE changed NULL allergies to NKA; the prompt asks for NKA to NULL. YEAR(birth_date) was used for birth-year selection. | Corrected update direction; transaction always rolls back; uses a half-open date interval. NULL allergy means missing/unspecified information, not medical confirmation that a person has no allergy. |
| 2 | Percentage used an unguarded denominator. Some intermediate outputs omitted the group identifier. | Labels channels consistently, preserves the NULL group and uses NULLIF against an empty denominator. |
| 3 | First customer/order query began from Orders with LEFT JOIN; not an exact expression of matching customers with orders if orphan orders exist. | Uses an explicit INNER JOIN for matches and LEFT JOIN for all customers; detects missing relationships using keys. |
| 4 | Grouping by name can merge different people. Final source query repeated global dates across customer rows, while the written requirement describes a global summary. | Groups by stable customer identifier plus name; supplies a separate one-row global summary. The prompt's stated 824-row expectation conflicts with its global wording; this ambiguity is documented. |
| 5 | RIGHT JOIN plus a product-name WHERE clause effectively restricted matching rows. NOT IN required NULL filtering. Original output returned IDs rather than business invoice numbers. | Makes the matching JOIN explicit; supplies IN and NULL-safe NOT EXISTS alternatives; labels invoice references as identifiers. |
| 6 | HAVING COUNT(*) = SUM(Marketplace flag), after filtering active rows, selects products whose ALL active variants are Marketplace. | Implements the prompt's AT LEAST ONE active Marketplace variant. Mixed-channel P002 is an explicit validation case. |
| 7 | Grouping by invoice number and customer split the required date/seller/product/channel grain. ISNULL(weight,0) hid missing weights; one-to-many ExtraData could duplicate sales. | Aggregates at requested grain; reports missing weight explicitly; rejects ambiguous metadata; adds seller/channel identifiers. |

The conversion-factor field and synthetic schema are demo adaptations. Actual Sepidar schema mapping, source permissions, discount/return treatment, invoice status filtering and business-unit semantics remain necessary before using these queries for real financial reporting. No real patient or customer records are included.
