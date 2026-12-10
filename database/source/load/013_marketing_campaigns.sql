-- The purpose of this SQL script is to load the generated marketing campaign data
-- from the source CSV file into the source.marketing_campaigns table.
-- SQL query is formatted to be compatible with psql, giving it the ability to run on the command line.
-- To execute the script, open terminal and run the following command:
    -- psql -d pulse_music -f database/source/load/013_marketing_campaigns.sql

\copy source.marketing_campaigns (campaign_id, campaign_name, channel, campaign_objective, start_date, end_date, budget, spend, impressions, clicks, conversions, created_at, updated_at) FROM 'data/source/raw/marketing_campaigns.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', NULL '');