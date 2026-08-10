# Ali Music Platform - SQL Data Analysis

> Business-focused SQL analysis of music streaming user behavior (15.8M+ records)

## Overview

This project analyzes user behavior data from the Ali Music platform
using **PostgreSQL**, demonstrating SQL skills relevant to data analyst roles:
multi-table JOINs, window functions, CTEs, funnel analysis, user segmentation,
and business metric calculation.

## Dataset

- **Source**: [Alibaba Tianchi](https://tianchi.aliyun.com/dataset/137324)
- **Scale**: 15,884,087 user actions, 536,024 users, 100 artists
- **Period**: March - August 2015 (6 months)
- **Actions**: Play (type=1), Download (type=2), Favorite (type=3)

## Database Schema

```sql
songs (song_id PK, artist_id, publish_time, song_init_plays, language, gender)

user_actions (id PK, user_id, song_id FK->songs, action_time,
              action_type CHECK(1,2,3), action_date)
```

## Queries (10 analytical SQL scripts)

| # | Query | SQL Skills Demonstrated |
|---|-------|------------------------|
| 01 | Platform Overview | COUNT DISTINCT, CASE, ratio calculation |
| 02 | Daily Active Users | DATE_TRUNC, CTE, subquery |
| 03 | Artist Ranking | RANK() window function, JOIN, GROUP BY |
| 04 | Pareto Analysis | SUM() OVER cumulative, ROW_NUMBER, CASE |
| 05 | Weekly Trend | EXTRACT(DOW), multi-dimension aggregation |
| 06 | User Segmentation | NTILE(5), histogram, user profiling |
| 07 | MoM Growth Rate | LAG() window function, growth calculation |
| 08 | Artist Moving Avg | ROWS BETWEEN window clause, per-artist trend |
| 09 | Artist Loyalty | COUNT DISTINCT with HAVING, loyalty metrics |
| 10 | Conversion Funnel | CTE chain, UNION ALL funnel, conversion rate |

## Tech Stack

- **Database**: PostgreSQL 18
- **Scripting**: Python 3.13 + psycopg2
- **Data Volume**: 15.8M rows imported via COPY (bulk load)

## Quick Start

### Prerequisites
- PostgreSQL 18+
- Python 3.13+
- The CSV dataset files in `../ali-music-analysis/data/raw/`

### Setup

```bash
# 1. Install Python dependencies
pip install psycopg2-binary

# 2. Create database & import data (~2 minutes for 1.4GB)
python setup.py

# 3. Run all 10 analytical queries
python run_all.py
```

Results are saved as CSV files in `output/`.

## Key Findings

- **Head concentration**: Top 5% artists account for ~30% of total plays
- **Weekly pattern**: Clear weekday-weekend behavior difference
- **Conversion**: Play->Download ~16%, Play->Favorite ~1%
- **User skew**: Median user has 6 actions; top user has 8,956 (power-law distribution)
- **Growth trend**: Monthly actions show clear temporal patterns across the 6-month period

## Project Structure

```
ali-music-sql/
├── README.md
├── setup.sql           # DDL reference (table schemas)
├── setup.py            # Database setup & data import
├── run_all.py          # Execute all queries, save CSV output
├── queries/
│   ├── 01_platform_overview.sql
│   ├── 02_daily_active_users.sql
│   ├── 03_artist_ranking.sql
│   ├── 04_pareto_analysis.sql
│   ├── 05_weekly_trend.sql
│   ├── 06_user_segmentation.sql
│   ├── 07_mom_growth.sql
│   ├── 08_artist_moving_avg.sql
│   ├── 09_artist_loyalty.sql
│   └── 10_conversion_funnel.sql
└── output/             # Query results as CSV
```
