# Dimension Table — `dim_campaign`

## Business Purpose

The `dim_campaign` table stores descriptive information about the marketing campaigns used to acquire and engage Pulse Music users.

This dimension enables analysis of marketing performance across channels and campaign objectives when combined with `fact_campaign_performance`.

---

## Grain

**One row represents one marketing campaign.**

Example:

| campaign_key | campaign_name           | channel      | objective   |
| ------------ | ----------------------- | ------------ | ----------- |
| 1            | Summer Premium Upgrade  | social media | Acquisition |
| 2            | Fresh Sounds Engagement | email        | Retention   |
| 3            | Next Wave Discovery     | search       | Engagement  |

---

## Source

Derived from the silver `marketing_campaigns` table during ETL.

---

## Primary Key

`campaign_key`

---

## Referenced By

* fact_campaign_performance

---

## Column Definitions

| Column        | Data Type    | Nullable |  PK |  FK | Default        | Description                                                              |
| ------------- | ------------ | :------: | :-: | :-: | -------------- | ------------------------------------------------------------------------ |
| campaign_key  | INTEGER      |    No    |  ✓  |     | Auto-generated | Surrogate key used throughout the warehouse.                             |
| campaign_id   | UUID         |    No    |     |     |                | Business identifier from the source system. Unique.                      |
| campaign_name | VARCHAR(255) |    No    |     |     |                | Name of the marketing campaign. Not guaranteed to be unique.             |
| channel       | VARCHAR(100) |    No    |     |     |                | Marketing channel used (e.g., social media, email, search, display).     |
| objective     | VARCHAR(100) |    Yes   |     |     |                | Primary goal of the campaign (e.g., Acquisition, Retention).             |

---

## Business Rules

* Each campaign must have a unique `campaign_id`.
* Campaign names are descriptive labels and do not include a year. Two campaigns may share a name, so `campaign_id` (or `campaign_key`) must be used to identify a campaign.
* Campaign channels are standardized during ETL (trimmed and lowercased). Missing channels are recorded as `unknown`.
* Supported channels: Social Media, Email, Search, Display, Influencer, Affiliate, In-App.
* Supported objectives: Acquisition, Retention, Engagement, Conversion, Brand Awareness.
* Campaign objective is optional, because it is not recorded for every campaign.
* Campaign dates, budget and lifetime totals are not stored here. Daily results are stored in `fact_campaign_performance`.

---

## Data Quality Rules

| Rule                                    | Expected Result |
| --------------------------------------- | --------------- |
| No duplicate campaign_id values         | Pass            |
| Campaign name cannot be NULL            | Pass            |
| Channel cannot be NULL                  | Pass            |
| Channel must use approved values        | Pass            |
| Objective, when present, uses approved values | Pass       |

---

## Estimated Size

Approximately **150 rows**.
