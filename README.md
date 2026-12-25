# SQL Payment Reconciliation Lab: Equal Totals, Four Exceptions

A 15-minute hands-on data engineering exercise from Data Role Labs / Jmaptech. All records are fictional; amounts use integer cents, not floating-point currency. The SQL is written and tested for **SQLite**, with no external services or dependencies.

## Scenario

A payment processor and its downstream ledger each report $280.00. Can you approve the batch? No: an amount mismatch, an omitted payment, a duplicate identifier and an unexpected record cancel out in the total. Your task is to reconcile individual business keys before releasing the batch.

## Run it

1. Clone or download this repository.
2. With Python 3 installed, run the automated verification:

```bash
python test_reconciliation.py
```

Expected output:

```text
PASS: equal totals, six keys, four exceptions, and duplicate-source edge case.
```

Or run `reconciliation.sql` in the SQLite CLI to inspect results. The script initializes its own two synthetic tables and a reconciliation view; use a disposable database.

## Expected exceptions

| Payment | Source rows | Ledger rows | Source cents | Ledger cents | Delta cents | Classification |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| P02 | 1 | 1 | 7000 | 6000 | -1000 | AMOUNT_MISMATCH |
| P03 | 1 | 0 | 5000 | 0 | -5000 | MISSING_FROM_LEDGER |
| P04 | 1 | 2 | 4000 | 4000 | 0 | DUPLICATE_ID |
| P06 | 0 | 1 | 0 | 6000 | 6000 | UNEXPECTED_IN_LEDGER |

P01 and P05 match. Both totals are 28,000 cents; signed deltas net to zero. The batch must still be investigated.

## How the SQL works

- Aggregate each source to the payment key before joining. This prevents a many-to-many join from multiplying amounts when keys repeat.
- Build the union of keys from both sources; use two left joins to retain missing and unexpected records.
- Count rows and compare cents separately. A zero delta is not an all-clear if cardinality is wrong.
- Return one primary status per key. In production, store independent flags as well so a duplicate does not mask another exception. Define the expected grain and batch scope first, since genuine split settlements may legitimately contain multiple ledger rows.

## Extend the exercise

Try adding a repeated source payment or changing P06 to a different amount. Then add a second dataset for currencies or batch dates, and reconcile by the correct composite business key. Why is a simple sum comparison inadequate?

## Further practice

The example here is complete and free. For an additional synthetic Snowflake-style payment replay and collision lab, [get the free Data Role Labs download](https://nkouassi.gumroad.com/l/free-snowflake-payments-lab?utm_source=github&utm_medium=organic_repo&utm_campaign=data_role_labs&utm_content=payment_reconciliation_lab). Jmaptech publishes that resource; the paid packs are optional.

*Generated with AI assistance and validated locally using Python’s built-in SQLite module; not executed on Snowflake or SQL Server.*
