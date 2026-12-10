# Dimension Table — `dim_song`

## Business Purpose

The `dim_song` table stores descriptive information about individual songs available on the Pulse Music platform.

It serves as the primary content dimension for music listening analysis and allows analysts to evaluate performance by song attributes such as genre, release decade, explicit content status, artist, and album.

This dimension links music content to both `dim_artist` and `dim_album`.

---

## Grain

**One row represents one unique song.**

Example:

| song_key | title           | genre | release_decade |
| -------- | --------------- | ----- | -------------- |
| 1        | Blinding Lights | Pop   | 2020s          |
| 2        | Levitating      | Pop   | 2020s          |
| 3        | Midnight City   | Electronic | 2010s     |

---

## Source

Derived from the silver `songs` table during ETL.

---

## Primary Key

`song_key`

---

## Referenced By

* fact_listening

---

## References

* `artist_key` → dim_artist
* `album_key` → dim_album

---

## Column Definitions

| Column                 | Data Type        | Nullable |  PK |  FK | Default        | Description                                                                 |
| ---------------------- | ---------------- | :------: | :-: | :-: | -------------- | --------------------------------------------------------------------------- |
| song_key               | INTEGER          |    No    |  ✓  |     | Auto-generated | Surrogate key used throughout the warehouse.                                |
| song_id                | UUID             |    No    |     |     |                | Business identifier from the source system. Unique.                         |
| artist_key             | INTEGER          |    No    |     |  ✓  |                | Foreign key referencing the artist dimension.                               |
| album_key              | INTEGER          |    Yes   |     |  ✓  |                | Foreign key referencing the album dimension.                                |
| title                  | VARCHAR(255)     |    No    |     |     |                | Official song title.                                                        |
| genre                  | VARCHAR(50)      |    Yes   |     |     |                | Primary music genre classification.                                         |
| duration_seconds       | INTERVAL         |    No    |     |     |                | Total length of the song.                                                   |
| playback_completion_rate | DOUBLE PRECISION |  Yes   |     |     |                | Share of this song's plays that were completed, as a value from 0 to 1. NULL if the song has never been played. |
| release_date           | DATE             |    No    |     |     |                | Date the song was released.                                                 |
| release_decade         | VARCHAR(10)      |    No    |     |     |                | Decade of release derived from `release_date` (e.g., 2010s).                |
| explicit               | BOOLEAN          |    No    |     |     | FALSE          | Indicates whether the song contains explicit content.                       |
| is_active              | BOOLEAN          |    No    |     |     | TRUE           | Indicates whether the song is currently available on the platform.          |

---

## Business Rules

* Every song must have an associated artist.
* Album association is optional because some songs are released as standalone singles.
* Song duration must be greater than zero.
* Release date cannot occur in the future.
* `release_decade` is derived from `release_date` and must always agree with it.
* Genre values must be standardized during ETL. Genre is optional, because it is not recorded for every song.
* `playback_completion_rate` is calculated from listening activity (completed plays divided by total plays) and is not an attribute of the song's source record.
* Inactive songs remain in the dimension so that historical listening can still be analyzed.

---

## Data Quality Rules

| Rule                                         | Expected Result |
| -------------------------------------------- | --------------- |
| No duplicate song_id values                  | Pass            |
| Song title cannot be NULL                    | Pass            |
| Duration is between 30 and 900 seconds       | Pass            |
| Artist relationship exists                   | Pass            |
| Release date is valid                        | Pass            |
| Release decade matches release date          | Pass            |
| playback_completion_rate is between 0 and 1  | Pass            |

---

## Estimated Size

Approximately **10,000 rows**.
