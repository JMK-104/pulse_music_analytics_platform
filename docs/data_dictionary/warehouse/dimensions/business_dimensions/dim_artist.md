# Dimension Table — `dim_artist`

## Business Purpose

The `dim_artist` table stores descriptive information about music artists available on the Pulse Music platform.

It supports analysis of content performance, artist popularity, genre trends, and geographic trends.

---

## Grain

**One row represents one artist.**

Example:

| artist_key | artist_name     | primary_genre |
| ---------- | --------------- | ------------- |
| 1          | The Midnight    | Electronic    |
| 2          | Aurora          | Pop           |
| 3          | Imagine Dragons | Alternative   |

---

## Source

Derived from the silver `artists` table during ETL.

---

## Primary Key

`artist_key`

---

## Referenced By

* dim_song
* dim_album

---

## Column Definitions

| Column            | Data Type    | Nullable |  PK |  FK | Default        | Description                                                         |
| ----------------- | ------------ | :------: | :-: | :-: | -------------- | ------------------------------------------------------------------- |
| artist_key        | INTEGER      |    No    |  ✓  |     | Auto-generated | Surrogate key used throughout the warehouse.                        |
| artist_id         | UUID         |    No    |     |     |                | Business identifier from the source system. Unique.                 |
| artist_name       | VARCHAR(255) |    No    |     |     |                | Official artist name.                                               |
| artist_country    | VARCHAR(100) |    Yes   |     |     |                | Artist's country of origin.                                         |
| primary_genre     | VARCHAR(50)  |    Yes   |     |     |                | Main genre the artist is associated with.                           |
| is_active         | BOOLEAN      |    No    |     |     | TRUE           | Indicates whether the artist is currently active on the platform.   |
| active_start_date | DATE         |    No    |     |     |                | Date the artist's active period began.                              |
| active_end_date   | DATE         |    Yes   |     |     |                | Date the artist's active period ended. NULL while the artist is active. |

---

## Business Rules

* Each artist must have a unique `artist_id`.
* Artist names must be standardized during ETL.
* An artist may have many albums and many songs.
* Artist country and primary genre are optional, because they are not recorded for every artist.
* `active_end_date` must be NULL when `is_active` is TRUE, and must not be earlier than `active_start_date`.
* Active dates cannot be in the future.

---

## Data Quality Rules

| Rule                                          | Expected Result |
| --------------------------------------------- | --------------- |
| No duplicate artist_id values                 | Pass            |
| Artist name cannot be NULL                    | Pass            |
| Artist country uses standardized values       | Pass            |
| Primary genre uses standardized values        | Pass            |
| active_end_date is not before active_start_date | Pass          |

---

## Estimated Size

Approximately **500 rows**.
