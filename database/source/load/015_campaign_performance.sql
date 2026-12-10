-- The purpose of this SQL script is to load the generated campaign performance data
-- from the source CSV file into the source.campaign_performance table.
-- Requires source.marketing_campaigns to be loaded first (foreign key on campaign_id).
-- SQL query is formatted to be compatible with psql, giving it the ability to run on the command line.
-- To execute the script, open terminal and run the following command:
    -- psql -d pulse_music -f database/source/load/015_campaign_performance.sql

\copy source.campaign_performance (performance_id, campaign_id, performance_date, spend, impressions, clicks, conversions, created_at) FROM 'data/source/raw/campaign_performance.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', NULL '');
