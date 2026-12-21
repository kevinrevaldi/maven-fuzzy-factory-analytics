"""Load Maven Fuzzy Factory CSVs into a local SQLite database."""
import csv
import os
import sqlite3

TABLES = {
    "orders": "orders.csv",
    "order_items": "order_items.csv",
    "order_item_refunds": "order_item_refunds.csv",
    "products": "products.csv",
    "website_sessions": "website_sessions.csv",
    "website_pageviews": "website_pageviews.csv",
}


def main() -> None:
    db_path = "data/toy-store.db"
    if os.path.exists(db_path):
        os.remove(db_path)
    con = sqlite3.connect(db_path)
    cur = con.cursor()
    for table, filename in TABLES.items():
        with open(f"data/toy-store/{filename}", newline="", encoding="utf-8") as f:
            reader = csv.reader(f)
            header = next(reader)
            cols = ", ".join(f'"{h}" TEXT' for h in header)
            cur.execute(f"CREATE TABLE {table} ({cols})")
            placeholders = ",".join("?" * len(header))
            cur.executemany(f"INSERT INTO {table} VALUES ({placeholders})", reader)
        count = cur.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
        print(f"{table}: {count:,} rows")
    con.commit()
    con.close()
    print(f"Database written to {db_path}")


if __name__ == "__main__":
    main()
