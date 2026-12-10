# Dimension Table — `dim_podcast`

## Business Purpose

The `dim_podcast` table stores descriptive information about podcast shows available on the Pulse Music platform.

It supports podcast-level analysis including audience growth, category performance, and publisher, language and country trends.

---

## Grain

**One row represents one podcast show.**

Example:

| podcast_key | podcast_name      | category   | language |
| ----------- | ----------------- | ---------- | -------- |
| 1           | The Daily Byte    | Technology | English  |
| 2           | Science Explained | Science    | English  |
| 3           | Business Weekly   | Business   | English  |

---

## Source

Derived from the silver `podcasts` table during ETL.

---

## Primary Key

`podcast_key`

---

## Referenced By

* dim_episode

---

## Column Definitions

| Column       | Data Type    | Nullable |  PK |  FK | Default        | Description                                                         |
| ------------ | ------------ | :------: | :-: | :-: | -------------- | ------------------------------------------------------------------- |
| podcast_key  | INTEGER      |    No    |  ✓  |     | Auto-generated | Surrogate key used throughout the warehouse.                        |
| podcast_id   | UUID         |    No    |     |     |                | Business identifier from the source system. Unique.                 |
| podcast_name | VARCHAR(255) |    No    |     |     |                | Podcast title.                                                      |
| category     | VARCHAR(100) |    Yes   |     |     |                | Primary podcast category.                                           |
| publisher    | VARCHAR(255) |    Yes   |     |     |                | Organization or individual publisher.                               |
| language     | VARCHAR(50)  |    No    |     |     |                | Primary language of the podcast.                                    |
| country      | VARCHAR(100) |    Yes   |     |     |                | Country the podcast is produced in or primarily targets.            |
| is_active    | BOOLEAN      |    No    |     |     | TRUE           | Indicates whether the podcast is currently available on the platform. |

---

## Business Rules

* Each podcast must have a unique `podcast_id`.
* Category values must be standardized.
* Category and country are optional, because they are not recorded for every podcast.
* A podcast may contain many episodes.
* Inactive podcasts remain in the dimension so that historical listening can still be analyzed.

---

## Data Quality Rules

| Rule                                     | Expected Result |
| ---------------------------------------- | --------------- |
| No duplicate podcast_id values           | Pass            |
| Podcast name cannot be NULL              | Pass            |
| Category, when present, uses approved values | Pass        |
| Language cannot be NULL                  | Pass            |

---

## Estimated Size

Approximately **250 rows**.
