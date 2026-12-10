# Dimension Table — `dim_album`

## Business Purpose

The `dim_album` table stores descriptive information about music albums available on the Pulse Music platform.

It supports album-level analysis including listening performance, release trends by decade, label performance, and comparisons between album formats.

---

## Grain

**One row represents one album.**

Example:

| album_key | album_name             | album_type | release_decade |
| --------- | ---------------------- | ---------- | -------------- |
| 1         | Random Access Memories | LP         | 2010s          |
| 2         | Future Nostalgia       | LP         | 2020s          |
| 3         | Discovery              | LP         | 2000s          |

---

## Source

Derived from the silver `albums` table during ETL.

---

## Primary Key

`album_key`

---

## References

* `artist_key` → dim_artist

---

## Referenced By

* dim_song

---

## Column Definitions

| Column         | Data Type    | Nullable |  PK |  FK | Default        | Description                                                     |
| -------------- | ------------ | :------: | :-: | :-: | -------------- | --------------------------------------------------------------- |
| album_key      | INTEGER      |    No    |  ✓  |     | Auto-generated | Surrogate key used throughout the warehouse.                    |
| album_id       | UUID         |    No    |     |     |                | Business identifier from the source system. Unique.             |
| album_name     | VARCHAR(255) |    No    |     |     |                | Official album title.                                           |
| album_type     | VARCHAR(50)  |    No    |     |     |                | Album format classification (LP, EP, Single).                   |
| release_date   | DATE         |    No    |     |     |                | Date the album was released.                                    |
| release_decade | VARCHAR(10)  |    No    |     |     |                | Decade of release derived from `release_date` (e.g., 1990s).    |
| label_name     | VARCHAR(255) |    Yes   |     |     |                | Record label that released the album.                           |
| artist_key     | INTEGER      |    No    |     |  ✓  |                | Foreign key referencing the artist dimension.                   |

---

## Business Rules

* Each album must have a unique `album_id`.
* Every album belongs to one artist.
* Album type must be one of the supported categories:

  * LP
  * EP
  * Single
* Release date cannot occur in the future.
* `release_decade` is derived from `release_date` and must always agree with it.
* Record label is optional, because it is not recorded for every album.
* An album may contain multiple songs.

---

## Data Quality Rules

| Rule                                      | Expected Result |
| ----------------------------------------- | --------------- |
| No duplicate album_id values              | Pass            |
| Album name cannot be NULL                 | Pass            |
| Release date is valid                     | Pass            |
| Release decade matches release date       | Pass            |
| Album type matches approved values        | Pass            |
| Artist relationship exists                | Pass            |

---

## Estimated Size

Approximately **1,500 rows**.
