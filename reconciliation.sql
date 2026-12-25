DROP TABLE IF EXISTS source_payment;
DROP TABLE IF EXISTS ledger_payment;
CREATE TABLE source_payment(payment_id TEXT NOT NULL, amount_cents INTEGER NOT NULL);
CREATE TABLE ledger_payment(payment_id TEXT NOT NULL, amount_cents INTEGER NOT NULL);
INSERT INTO source_payment VALUES
 ('P01',10000),('P02',7000),('P03',5000),('P04',4000),('P05',2000);
INSERT INTO ledger_payment VALUES
 ('P01',10000),('P02',6000),('P04',3000),('P04',1000),('P05',2000),('P06',6000);
DROP VIEW IF EXISTS payment_reconciliation;
CREATE VIEW payment_reconciliation AS
WITH s AS (
 SELECT payment_id, COUNT(*) AS row_count, SUM(amount_cents) AS amount_cents
 FROM source_payment GROUP BY payment_id
), l AS (
 SELECT payment_id, COUNT(*) AS row_count, SUM(amount_cents) AS amount_cents
 FROM ledger_payment GROUP BY payment_id
), ids AS (
 SELECT payment_id FROM s UNION SELECT payment_id FROM l
)
SELECT ids.payment_id, COALESCE(s.row_count,0) AS source_rows,
 COALESCE(l.row_count,0) AS ledger_rows,
 COALESCE(s.amount_cents,0) AS source_cents,
 COALESCE(l.amount_cents,0) AS ledger_cents,
 COALESCE(l.amount_cents,0)-COALESCE(s.amount_cents,0) AS delta_cents,
 CASE
 WHEN s.payment_id IS NULL THEN 'UNEXPECTED_IN_LEDGER'
 WHEN l.payment_id IS NULL THEN 'MISSING_FROM_LEDGER'
 WHEN s.row_count > 1 OR l.row_count > 1 THEN 'DUPLICATE_ID'
 WHEN s.amount_cents <> l.amount_cents THEN 'AMOUNT_MISMATCH'
 ELSE 'OK' END AS status
FROM ids LEFT JOIN s ON ids.payment_id=s.payment_id
LEFT JOIN l ON ids.payment_id=l.payment_id;
SELECT * FROM payment_reconciliation WHERE status <> 'OK' ORDER BY payment_id;
SELECT (SELECT SUM(amount_cents) FROM source_payment) AS source_total_cents,
 (SELECT SUM(amount_cents) FROM ledger_payment) AS ledger_total_cents;
