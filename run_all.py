"""
Execute all 10 SQL analytical queries against ali_music database.
Prints results to console and saves CSV files to output/.
"""
import psycopg2
import os
import time

DB_CONFIG = {
    'host': 'localhost', 'port': 5432, 'dbname': 'ali_music',
    'user': 'postgres', 'password': 'admin123',
    # Increase work_mem for large aggregations
    'options': '-c work_mem=512MB'
}

BASE_DIR = os.path.dirname(__file__)
QUERY_DIR = os.path.join(BASE_DIR, 'queries')
OUTPUT_DIR = os.path.join(BASE_DIR, 'output')
os.makedirs(OUTPUT_DIR, exist_ok=True)

QUERIES = [
    ('01_platform_overview',   'Platform Core Metrics (COUNT DISTINCT + JOIN)'),
    ('02_daily_active_users',  'Daily Active Users by Month (CTE + DATE_TRUNC)'),
    ('03_artist_ranking',      'Top 20 Artists by Play Count (RANK window)'),
    ('04_pareto_analysis',     'Pareto Distribution (SUM OVER cumulative)'),
    ('05_weekly_trend',        'Weekly Behavior Pattern (EXTRACT DOW)'),
    ('06_user_segmentation',   'User Activity Segmentation (NTILE quintile)'),
    ('07_mom_growth',          'Month-over-Month Growth (LAG window)'),
    ('08_artist_moving_avg',   'Artist 7-day/30-day Moving Avg (ROWS BETWEEN)'),
    ('09_artist_loyalty',      'Listener Loyalty & Super Fans (HAVING filter)'),
    ('10_conversion_funnel',   'Play->Download->Favorite Funnel (CTE + UNION)'),
]


def run_one(cur, file_stem, description):
    """Execute one SQL file and return results."""
    filepath = os.path.join(QUERY_DIR, f'{file_stem}.sql')
    if not os.path.exists(filepath):
        print(f'  [SKIP] File not found: {filepath}')
        return None, None, 0

    with open(filepath, 'r', encoding='utf-8') as f:
        sql = f.read()

    start = time.time()
    cur.execute(sql)
    rows = cur.fetchall()
    elapsed = time.time() - start

    colnames = [desc[0] for desc in cur.description]
    return colnames, rows, elapsed


def main():
    conn = psycopg2.connect(**DB_CONFIG)
    cur = conn.cursor()

    # Disable pager, enable timing
    print("ALI MUSIC PLATFORM - SQL DATA ANALYSIS")
    print("=" * 65)
    print(f"{'#':3s} {'Query':30s} {'Rows':>8s} {'Time':>8s}")
    print("-" * 65)

    all_results = []

    for file_stem, description in QUERIES:
        colnames, rows, elapsed = run_one(cur, file_stem, description)

        if colnames is None:
            continue

        n_rows = len(rows)
        print(f"{file_stem[:2]:3s} {description:30s} {n_rows:>8,d} {elapsed:>7.1f}s")

        # Save CSV
        csv_path = os.path.join(OUTPUT_DIR, f'{file_stem}.csv')
        with open(csv_path, 'w', encoding='utf-8') as out:
            out.write(','.join(colnames) + '\n')
            for row in rows:
                out.write(','.join(
                    str(v).replace('"', '""') if v is not None else ''
                    for v in row
                ) + '\n')

        all_results.append((file_stem, description, colnames, rows))

    cur.close()
    conn.close()

    print("-" * 65)
    print(f"\nAll results saved to: {OUTPUT_DIR}/")
    print("=" * 65)

    # Print detail for each query
    for file_stem, description, colnames, rows in all_results:
        print(f"\n{'='*65}")
        print(f"Q{file_stem[:2]}: {description}")
        print(f"{'='*65}")
        print(f"Fields: {', '.join(colnames)}")
        print(f"Rows: {len(rows)}")
        print("-" * 40)
        for row in rows[:10]:
            print('  ' + ' | '.join(
                str(v)[:35] if v is not None else 'NULL'
                for v in row
            ))
        if len(rows) > 10:
            print(f'  ... ({len(rows) - 10} more rows)')


if __name__ == '__main__':
    main()
