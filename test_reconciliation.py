import sqlite3
from pathlib import Path
def run():
    db = sqlite3.connect(":memory:")
    db.executescript(Path(__file__).with_name("reconciliation.sql").read_text())
    totals = tuple(db.execute("SELECT (SELECT SUM(amount_cents) FROM source_payment), (SELECT SUM(amount_cents) FROM ledger_payment)").fetchone())
    assert totals == (28000, 28000), totals
    actual = db.execute("SELECT payment_id, source_rows, ledger_rows, delta_cents, status FROM payment_reconciliation ORDER BY payment_id").fetchall()
    expected = [
        ("P01",1,1,0,"OK"),
        ("P02",1,1,-1000,"AMOUNT_MISMATCH"),
        ("P03",1,0,-5000,"MISSING_FROM_LEDGER"),
        ("P04",1,2,0,"DUPLICATE_ID"),
        ("P05",1,1,0,"OK"),
        ("P06",0,1,6000,"UNEXPECTED_IN_LEDGER"),
    ]
    assert actual == expected, actual
    assert sum(row[3] for row in actual) == 0
    assert sum(row[4] != "OK" for row in actual) == 4
    # Edge case: repeated source keys should also be detected.
    db.execute("INSERT INTO source_payment VALUES ('P01',500)")
    assert db.execute("SELECT status FROM payment_reconciliation WHERE payment_id='P01'").fetchone()[0] == "DUPLICATE_ID"
    db.close()
    print("PASS: equal totals, six keys, four exceptions, and duplicate-source edge case.")
if __name__ == "__main__":
    run()
