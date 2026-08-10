-- ============================================================
-- Ali Music Analysis - Database Setup
-- Creates tables and imports CSV data into PostgreSQL
-- ============================================================

-- Drop existing tables if re-running
DROP TABLE IF EXISTS user_actions;
DROP TABLE IF EXISTS songs;

-- ============================================================
-- Table 1: Song & Artist Metadata
-- ============================================================
CREATE TABLE songs (
    song_id         VARCHAR(64) PRIMARY KEY,
    artist_id       VARCHAR(64) NOT NULL,
    publish_time    INT,              -- YYYYMMDD format
    song_init_plays INT DEFAULT 0,
    language        INT,              -- language code
    gender          INT               -- artist gender code
);

-- Index for artist-level queries
CREATE INDEX idx_songs_artist ON songs(artist_id);

-- ============================================================
-- Table 2: User Action Logs (main fact table)
-- ============================================================
CREATE TABLE user_actions (
    id              BIGSERIAL PRIMARY KEY,
    user_id         VARCHAR(64) NOT NULL,
    song_id         VARCHAR(64) NOT NULL REFERENCES songs(song_id),
    action_time     BIGINT,           -- Unix timestamp
    action_type     SMALLINT NOT NULL CHECK (action_type IN (1, 2, 3)),
    action_date     DATE NOT NULL
);

-- Indexes for common query patterns
CREATE INDEX idx_actions_date     ON user_actions(action_date);
CREATE INDEX idx_actions_user     ON user_actions(user_id);
CREATE INDEX idx_actions_song     ON user_actions(song_id);
CREATE INDEX idx_actions_type     ON user_actions(action_type);
CREATE INDEX idx_actions_date_type ON user_actions(action_date, action_type);

-- ============================================================
-- Import CSV data (run from psql with appropriate paths)
-- ============================================================
-- NOTE: Copy these CSV files to a location PostgreSQL can read,
-- or use \copy from client side:
--
-- \copy songs FROM 'data/mars_tianchi_songs.csv' WITH (FORMAT csv);
-- \copy user_actions(user_id, song_id, action_time, action_type, action_date)
--       FROM 'data/mars_tianchi_user_actions.csv' WITH (FORMAT csv);

-- Verify row counts
SELECT 'songs' AS table_name, COUNT(*) AS row_count FROM songs
UNION ALL
SELECT 'user_actions', COUNT(*) FROM user_actions;
