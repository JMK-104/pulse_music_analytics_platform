# Dimension Table — `dim_episode`

## Business Purpose

The `dim_episode` table stores descriptive information about individual podcast episodes.

It allows analysts to evaluate podcast performance at the episode level and connect listening behavior to podcast shows.

---

## Grain

**One row represents one podcast episode.**

Example:

| episode_key | episode_title                         | episode_number |
| ----------- | ------------------------------------- | -------------- |
| 1           | Episode 001: The Future of AI         | 1              |
| 2           | Episode 002: Climate Change Explained | 2              |

---

## Source

Derived from the silver `podcast_episodes` table during ETL.

---

## Primary Key

`episode_key`

---

## Referenced By

* fact_podcast_play

---

## References

* `podcast_key` → dim_podcast

---

## Column Definitions

| Column           | Data Type    | Nullable |  PK |  FK | Default        | Description                                                        |
| ---------------- | ------------ | :------: | :-: | :-: | -------------- | ------------------------------------------------------------------ |
| episode_key      | INTEGER      |    No    |  ✓  |     | Auto-generated | Surrogate key used throughout the warehouse.                       |
| episode_id       | UUID         |    No    |     |     |                | Business identifier from the source system. Unique.                |
| podcast_key      | INTEGER      |    No    |     |  ✓  |                | Foreign key referencing the podcast dimension.                     |
| episode_title    | VARCHAR(255) |    No    |     |     |                | Episode title.                                                     |
| duration_seconds | INTERVAL     |    No    |     |     |                | Episode duration.                                                  |
| episode_number   | INTEGER      |    Yes   |     |     |                | Position of the episode within its podcast, where recorded.        |
| release_date     | DATE         |    No    |     |     |                | Episode publication date.                                          |
| is_explicit      | BOOLEAN      |    No    |     |     | FALSE          | Indicates whether the episode contains explicit content.           |
| is_active        | BOOLEAN      |    No    |     |     | TRUE           | Indicates whether the episode is currently available on the platform. |

---

## Business Rules

* Every episode belongs to exactly one podcast.
* Episode duration must be greater than zero.
* Release date cannot occur in the future.
* Episode IDs must be unique.
* Episode number is optional, because it is not recorded for every episode.
* Inactive episodes remain in the dimension so that historical listening can still be analyzed.

---

## Data Quality Rules

| Rule                           | Expected Result |
| ------------------------------ | --------------- |
| No duplicate episode_id values | Pass            |
| Podcast relationship exists    | Pass            |
| Duration is valid              | Pass            |
| Release date is valid          | Pass            |

---

## Estimated Size

Approximately **2,500 rows**.
