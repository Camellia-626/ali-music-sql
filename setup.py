"""
Database setup: create tables and import CSV data into PostgreSQL.
Run once to initialize the database.
"""
import psycopg2
import os
import sys
from datetime import datetime

# --- Config ---
DB_CONFIG = {
    'host': 'localhost',
    'port': 5432,
    'dbname': 'ali_music',
    'user': 'postgres',
    'password': 'admin123'
}

# Paths to CSV files
DATA_DIR = os.path.join(os.path.dirname(__file__), '..',
                        'ali-music-analysis', 'data', 'raw')
ACTIONS_CSV = os.path.join(DATA_DIR, 'mars_tianchi_user_actions.csv')
SONGS_CSV = os.path.join(DATA_DIR, 'mars_tianchi_songs.csv')


def connect():
    """Connect to PostgreSQL."""
    return psycopg2.connect(**DB_CONFIG)


def create_tables(conn):
    """Create tables with proper schemas and indexes."""
    cur = conn.cursor()

    cur.execute("DROP TABLE IF EXISTS user_actions CASCADE;")
    cur.execute("DROP TABLE IF EXISTS songs CASCADE;")

    cur.execute("""
        CREATE TABLE songs (
            song_id         VARCHAR(64) PRIMARY KEY,
            artist_id       VARCHAR(64) NOT NULL,
            publish_time    INT,
            song_init_plays INT DEFAULT 0,
            language        INT,
            gender          INT
        );
        CREATE INDEX idx_songs_artist ON songs(artist_id);
    """)

    cur.execute("""
        CREATE TABLE user_actions (
            id              BIGSERIAL PRIMARY KEY,
            user_id         VARCHAR(64) NOT NULL,
            song_id         VARCHAR(64) NOT NULL REFERENCES songs(song_id),
            action_time     BIGINT,
            action_type     SMALLINT NOT NULL CHECK (action_type IN (1, 2, 3)),
            action_date     DATE NOT NULL
        );
        CREATE INDEX idx_actions_date     ON user_actions(action_date);
        CREATE INDEX idx_actions_user     ON user_actions(user_id);
        CREATE INDEX idx_actions_song     ON user_actions(song_id);
        CREATE INDEX idx_actions_type     ON user_actions(action_type);
        CREATE INDEX idx_actions_date_type ON user_actions(action_date, action_type);
    """)

    conn.commit()
    cur.close()
    print("[OK] Tables created with indexes.")


def import_songs(conn):
    """Import songs CSV using COPY (fast bulk load)."""
    cur = conn.cursor()
    print("Importing songs...")
    with open(SONGS_CSV, 'r', encoding='utf-8') as f:
        cur.copy_expert(
            "COPY songs (song_id, artist_id, publish_time, song_init_plays, "
            "language, gender) FROM STDIN WITH (FORMAT csv);",
            f
        )
    conn.commit()
    cur.execute("SELECT COUNT(*) FROM songs;")
    count = cur.fetchone()[0]
    cur.close()
    print(f"  [OK] {count:,} songs imported.")


def import_actions(conn):
    """Import user actions CSV using COPY (fast bulk load)."""
    cur = conn.cursor()
    print("Importing user actions (1.4GB, ~2 minutes)...")
    with open(ACTIONS_CSV, 'r', encoding='utf-8') as f:
        cur.copy_expert(
            "COPY user_actions (user_id, song_id, action_time, action_type, "
            "action_date) FROM STDIN WITH (FORMAT csv);",
            f
        )
    conn.commit()
    cur.execute("SELECT COUNT(*) FROM user_actions;")
    count = cur.fetchone()[0]
    cur.close()
    print(f"  [OK] {count:,} user actions imported.")


def deduplicate(conn):
    """Remove duplicate rows and report stats."""
    cur = conn.cursor()
    cur.execute("SELECT COUNT(*) FROM user_actions;")
    before = cur.fetchone()[0]

    cur.execute("""
        DELETE FROM user_actions
        WHERE id IN (
            SELECT id FROM (
                SELECT id,
                       ROW_NUMBER() OVER (
                           PARTITION BY user_id, song_id, action_time,
                                        action_type, action_date
                           ORDER BY id
                       ) AS rn
                FROM user_actions
            ) t
            WHERE t.rn > 1
        );
    """)
    conn.commit()

    cur.execute("SELECT COUNT(*) FROM user_actions;")
    after = cur.fetchone()[0]
    print(f"  Dedup: {before - after:,} rows removed, {after:,} rows remain.")
    cur.close()


def main():
    print("=" * 60)
    print("Ali Music Database Setup")
    print("=" * 60)

    conn = connect()
    conn.autocommit = False

    print("\n[1/4] Creating tables...")
    create_tables(conn)

    print("\n[2/4] Importing songs...")
    import_songs(conn)

    print("\n[3/4] Importing user actions...")
    import_actions(conn)

    print("\n[4/4] Removing duplicates...")
    deduplicate(conn)

    conn.close()
    print("\nSetup complete.")


if __name__ == '__main__':
    main()
