# Pulse Music Analytics Platform — End-to-End Data Warehouse & ETL Pipeline

> An end-to-end, medallion-architecture data engineering pipeline and dimensional data warehouse built in **Python** and **PostgreSQL** to model, validate, and analyze user streaming, subscriptions, payments, and marketing performance for a music & podcast streaming platform.

---

## Table of Contents
1. [Project Overview](#project-overview)
2. [Key Engineering Highlights](#key-engineering-highlights)
3. [Architecture & Data Flow](#architecture--data-flow)
4. [Data Model (Medallion & Star Schema)](#data-model-medallion--star-schema)
5. [ETL Orchestration & Fault Tolerance](#etl-orchestration--fault-tolerance)
6. [Data Quality & Validation Framework](#data-quality--validation-framework)
7. [Repository Structure](#repository-structure)
8. [Getting Started](#getting-started)
9. [Sample Analytical Use Cases](#sample-analytical-use-cases)
10. [Future Enhancements](#future-enhancements)

---

## Project Overview

The **Pulse Music Analytics Platform** solves a core data engineering problem: transforming raw, multi-domain operational event streams (track plays, podcast listening, user sessions, recurring subscriptions, multi-currency payments, and ad campaigns) into a trusted, analytics-ready star schema.

To simulate production conditions without relying on trivial toy datasets, the project includes a synthetic data generation engine producing realistic, referentially consistent relational records across 15+ entities, followed by a multi-stage ETL pipeline with automated quality gates at every layer.

### Business Questions Supported
* **Engagement & Content Performance:** Which genres, artists, and podcasts drive the highest completion rates and session lengths across device types and playback sources?
* **Subscription & Revenue Analytics:** How do free-to-paid conversions, plan tiers (`Free`, `Student`, `Premium`, `Family`), and multi-currency payments (normalized to USD) trend over time?
* **Marketing Attribution & ROI:** What are the CTR, conversion rates, CPC, and cost-per-acquisition across acquisition channels and campaigns?

---

## Key Engineering Highlights

* **Medallion Architecture (`Bronze` → `Silver` → `Gold`):** Clear separation between raw ingestion, cleansed/standardized operational entities, and an analytics-optimized star schema.
* **Dimensional Modeling:** Designed a 19-table Gold star schema featuring **6 fact tables** and **13 conformed/snowflake dimensions**, including **SCD Type 2** historical tracking on `dim_user` and point-in-time multi-currency USD normalization on `fact_payment`.
* **Automated Data Quality Gates:** Built SQL-based validation suites enforcing business rules, transformation accuracy, referential integrity, and Silver-to-Gold row/metric reconciliation before warehouse publication.
* **Dependency-Aware Orchestration:** Structured pipeline execution with stage checkpoints, parallelizable domain loads, idempotent `ON CONFLICT` upserts, and transient-error retry policies.

---

## Architecture & Data Flow

```text
┌──────────────────────┐
│  Synthetic Data Gen  │  (Python: Users, Catalog, Streams, Billing, Marketing)
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│     BRONZE LAYER     │  Raw ingestion + schema & completeness checks
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│     SILVER LAYER     │  Deduplication, standardization, FX & duration rules
└──────────┬───────────┘
           │  [Quality Gate: Silver Business Rules & Orphan Checks]
           ▼
┌──────────────────────┐
│   GOLD DIMENSIONS    │  Reference dims -> Hierarchy dims -> SCD Type 2 User dim
└──────────┬───────────┘
           │  [Quality Gate: Surrogate Key & Uniqueness Checks]
           ▼
┌──────────────────────┐
│      GOLD FACTS      │  Fact tables loaded with point-in-time key lookups
└──────────-───────────┘
             [Quality Gate: FK Resolution, Math & Silver-to-Gold Reconciliation]
```

*(Replace with your ERD diagram path once added to `docs/`, e.g., `![Gold Star Schema ERD](docs/Pulse.jpg)`)*

---

## Data Model (Medallion & Star Schema)

### 1. Bronze Layer (`bronze.*`)
* Stores raw source extracts with minimal transformation alongside ingestion metadata (`ingestion_timestamp`, `source_system`, `ingestion_date`).

### 2. Silver Layer (`silver.*`)
* **15 normalized operational tables** covering Users, Artists, Albums, Songs, Playlists, Podcasts, Podcast Episodes, Sessions, Song & Podcast Listening History, User Subscriptions, Payments, Marketing Campaigns, Daily Campaign Performance, and Exchange Rates.
* Enforces data typing, whitespace/casing normalization (`LOWER(BTRIM(email))`), derived fields (`release_decade`, generated `session_length_minutes`), and database-level `CHECK` / `UNIQUE` constraints.

### 3. Gold Layer (`gold.*` — Star Schema)
* **Fact Tables (6):**
  * `fact_listening` & `fact_podcast_play` — Granular playback events with `seconds_played`, `completed_flag`, and `skipped_flag`.
  * `fact_sessions` — Session-level duration, song count, and podcast count.
  * `fact_payment` — Multi-currency transactions converted to `usd_amount` using point-in-time `exchange_rate_to_usd` (`LEFT JOIN LATERAL`), tracking `successful_flag` and `refunded_flag`.
  * `fact_subscription_event` — Lifecycle state transitions (`auto_renew`, plan changes).
  * `fact_campaign_performance` — Daily impressions, clicks, conversions, and spend.
* **Dimension Tables (13):**
  * **SCD Type 2:** `dim_user` (`effective_start_timestamp`, `effective_end_timestamp`) enabling accurate point-in-time attribution of user demographics and location on historical facts.
  * **Conformed & Hierarchy Dimensions:** `dim_date`, `dim_time`, `dim_device`, `dim_plan`, `dim_source`, `dim_payment_method`, `dim_playlist`, `dim_campaign`, plus `dim_artist` → `dim_album` → `dim_song` and `dim_podcast` → `dim_episode`.

---

## ETL Orchestration & Fault Tolerance

The pipeline is designed around strict dependency ordering and controlled parallelism:

```text
Source Extraction ──► Bronze Load ──► [Bronze Validation]
                                             │
                                             ▼
Gold Dimensions ◄── [Silver Validation] ◄── Silver Transformation
       │
       ▼
[Dimension Validation] ──► Gold Facts ──► [Warehouse Validation] ──► Publish Warehouse
```

1. **Parallel Execution:** Independent Bronze extracts and Silver domain cleanses run concurrently; Gold dimensions load in dependency tiers (reference dimensions first, followed by parent entities like `dim_artist`/`dim_podcast`, then child entities `dim_album`/`dim_song`/`dim_episode`) before fact loading begins.
2. **Idempotency:** Gold loads use deterministic surrogate/business key lookups and `INSERT ... ON CONFLICT DO UPDATE` upserts so failed runs can be safely re-executed without duplicating facts.
3. **Failure & Retry Policy:** Transient infrastructure errors (database connectivity, network timeouts) retry automatically, while data quality or schema violations halt downstream promotion immediately to prevent partial or corrupt warehouse publication.

---

## Data Quality & Validation Framework

Every pipeline stage is gated by automated SQL validation suites returning structured `PASS` / `FAIL` audit results:

* **Completeness & Schema Checks:** Verifies required fields (`user_id`, `email`, `song_id`, `payment_id`, etc.) and expected column structures prior to transformation.
* **Business Rule Enforcement:** Validates playback bounds (`0 <= seconds_played <= duration_seconds`), non-negative session durations, chronological date ranges (`end_date >= start_date`), non-future release dates, and marketing funnel consistency (`conversions <= clicks <= impressions`).
* **Transformation Accuracy:** Audits `release_decade` derivation, `session_length_minutes` rounding, CTR/CPC/conversion rate calculations, and USD currency conversion math (`ABS(usd_amount - ROUND(original_amount * exchange_rate_to_usd, 2)) <= 0.01`).
* **Referential Integrity & Reconciliation:** Confirms 100% surrogate key resolution across all Gold fact-to-dimension joins, checks SCD Type 2 non-overlapping windows, and reconciles Silver-to-Gold row counts and metric sums (`amount`, `seconds_played`).

---

## Repository Structure

```text
pulse-music-analytics/
├── data/                                               # Python scripts generating synthetic relational datasets
│   ├── source
│   │   ├── generators/
│   │   │   ├── python generator files...
│   │   └── raw/
│   │       └── raw data csv files...
│   │                
├── database/
│   ├── setup/
│   │   ├── 001_create_database.sql
│   │   ├── 002_create_schemsa.sql
│   │   ├── 003_create_extensions.sql
│   │   └── deploy_database.sql
│   │
│   ├── source/
│   │   ├── constraints/
│   │   │   ├── 001_foreign_keys.sql
│   │   │   └── 002_check_constraints.sql
│   │   ├── data_validation/
│   │   │   └── source data validation sql files...
│   │   ├── ddl/
│   │   │   └── source data ddl sql files...
│   │   ├── deployment_validation/
│   │   │   └── deployment validation sql files...
│   │   ├── indexes/
│   │   │   └── 001_indexes.sql
│   │   ├── load/
│   │   │   └── source data load sql files...
│   │   ├── triggers/
│   │   │   └── source data trigger files...
│   │   └── deploy_source_database.sql                    # Sub-orchestrator for source data layer
│   │
│   ├── warehouse/
│   │   ├── bronze/
│   │   │   ├── ddl/
│   │   │   │   ├── bronze sql ddl files...
│   │   │   ├── load/
│   │   │   │   ├── bronze sql loading files...
│   │   │   └── validation/
│   │   │       └── bronze sql validation files...
│   │   ├── silver/
│   │   │   ├── ddl/
│   │   │   │   ├── silver sql ddl files...
│   │   │   ├── load/
│   │   │   │   ├── silver sql loading files...
│   │   │   └── validation/
│   │   │       └── silver sql validation files...
│   │   ├── gold/
│   │   │   ├── ddl/
│   │   │   │   ├── dimensions/
│   │   │   │   │   └── gold sql dimension ddl files...
│   │   │   │   └── facts/
│   │   │   │       └── gold sql fact ddl files...
│   │   │   ├── load/
│   │   │   │   ├── dimensions/
│   │   │   │   │   └── gold sql dimension loading files...
│   │   │   │   └── facts/
│   │   │   │       └── gold sql fact loading files...
│   │   │   └── validation/
│   │   │       └── gold sql validation files...
│   │   └── deploy_analytics_database.sql                  # Sub-orchestrator for Bronze-Silver-Gold layers
│   │
├── docs/
│   ├── data_dictionary/
│   │   ├── source/
│   │   │   └── source system data dictionary files...
│   │   ├── warehouse/
│   │   │   ├── dimesions/
│   │   │   │   ├── business_dimensions/
│   │   │   │   │   ├── dim_album.md
│   │   │   │   │   ├── dim_artist.md
│   │   │   │   │   ├── dim_dim_campaign.md
│   │   │   │   │   ├── dim_episode.md
│   │   │   │   │   ├── dim_playlist.md
│   │   │   │   │   ├── dim_podcast.md
│   │   │   │   │   └── dim_song.md
│   │   │   │   ├── reference_dimensions/
│   │   │   │   │   ├── dim_date.md
│   │   │   │   │   ├── dim_device.md
│   │   │   │   │   ├── dim_payment_method.md
│   │   │   │   │   ├── dim_plan.md
│   │   │   │   │   ├── dim_source.md
│   │   │   │   │   └── dim_time.md
│   │   │   │   └── user_dimensions/
│   │   │   │       └── dim_user.md
│   │   │   └── facts/
│   │   │       ├── fact_campaign_performance.md
│   │   │       ├── fact_listening.md
│   │   │       ├── fact_payment.md
│   │   │       ├── fact_podcast_play.md
│   │   │       ├── fact_session.md
│   │   │       └── fact_subscription_event.md
│   │   │
│   ├── data_generation/
│   │   └── source_data_generation_spec.md
│   ├── diagrams/
│   │   └── Pulse.png
│   └── etl/
│       ├── bronze_layer_mapping.md
│       ├── silver_layer_mapping.md
│       ├── gold_layer_mapping.md
│       ├── data_quality_and_validation.md
│       └── etl_mapping_specification.md
│
└── README.md
```

---

## Getting Started

### Prerequisites
* PostgreSQL 14+
* Python 3.10+ (`psycopg2` / `sqlalchemy`, `pandas`, `faker`)

### Quickstart
```bash
# 1. Clone the repository
git clone https://github.com/JMK-104/pulse-music-analytics.git
cd pulse-music-analytics


# 2. Generate and load synthetic source data
In your code editor, navigate to pulse_music_analytics in terminal then run the following command:

python -m data.source.generators.generate_source_data

Raw csv data will generate and save at pulse_music_analytics/data/source/raw/


# 3. Initialize Database and Begin ETL orchestration
psql -U postgres -f database/setup/001_create_database.sql
psql -U postgres -d pulse_music -f database/setup/deploy_database.sql
```

---

## Sample Analytical Use Cases

* **Monthly Recurring Revenue (MRR) & Refund Impact:** Aggregating `fact_payment.usd_amount` by `dim_plan` and `dim_date` while filtering `successful_flag` and `refunded_flag`.
* **Skip Rate vs. Completion Rate by Discovery Source:** Joining `fact_listening` with `dim_source` (`Search`, `Playlist`, `Library`, `Recommendation`) and `dim_song` to measure user engagement by recommendation surface.
* **Cohort Retention & Device Migration:** Tracking active user sessions across `Smartphone`, `Desktop`, `Tablet`, and `Smart Speaker` via `fact_sessions` and `dim_device`.

---

## Future Enhancements

* [ ] Migrate local Python runner to an **Apache Airflow** DAG with Slack/email alerting on checkpoint failures.
* [ ] Add **dbt** tests and auto-generated lineage documentation alongside the raw SQL validation suite.
* [ ] Implement incremental watermark-based loading (`ingestion_timestamp`) for high-volume fact tables (`fact_listening`, `fact_sessions`).