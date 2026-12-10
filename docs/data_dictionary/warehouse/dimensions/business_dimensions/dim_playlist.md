# Dimension Table — `dim_playlist`

## Business Purpose

The `dim_playlist` table stores descriptive information about playlists available on the Pulse Music platform.

It supports analysis of playlist engagement, discovery behavior, and the impact of algorithmic versus user-created playlists.

---

## Grain

**One row represents one playlist.**

Example:

| playlist_key | playlist_name   | creator_type |
| ------------ | --------------- | ------------ |
| 1            | Discover Weekly | Algorithmic  |
| 2            | Workout Hits    | Editorial    |
| 3            | User Favorites  | User         |

---

## Source

Derived from the silver `playlists` table during ETL.

---

## Primary Key

`playlist_key`

---

## Referenced By

* fact_listening

---

## Column Definitions

| Column               | Data Type    | Nullable |  PK |  FK | Default        | Description                                            |
| -------------------- | ------------ | :------: | :-: | :-: | -------------- | ------------------------------------------------------ |
| playlist_key         | INTEGER      |    No    |  ✓  |     | Auto-generated | Surrogate key used throughout the warehouse.           |
| playlist_id          | UUID         |    No    |     |     |                | Business identifier from the source system. Unique.    |
| playlist_name        | VARCHAR(255) |    No    |     |     |                | Playlist title.                                        |
| playlist_description | TEXT         |    Yes   |     |     |                | Free-text description of the playlist.                 |
| creator_type         | VARCHAR(50)  |    No    |     |     |                | Type of playlist creator.                              |
| public               | BOOLEAN      |    No    |     |     | TRUE           | Indicates whether the playlist is publicly accessible. |
| creation_date        | DATE         |    No    |     |     |                | Date the playlist was created.                         |

---

## Business Rules

Supported creator types:

* User
* Editorial
* Algorithmic

Additional rules:

* Playlist IDs must be unique.
* Playlist description is optional, and is left empty for a sizeable share of playlists.
* Public playlists may be surfaced in recommendations.
* Algorithmic playlists do not have a human creator.
* Creation date cannot occur in the future.

---

## Data Quality Rules

| Rule                              | Expected Result |
| --------------------------------- | --------------- |
| No duplicate playlist_id values   | Pass            |
| Playlist name cannot be NULL      | Pass            |
| Creator type uses approved values | Pass            |
| Creation date is valid            | Pass            |

---

## Estimated Size

Approximately **3,000 rows**.
