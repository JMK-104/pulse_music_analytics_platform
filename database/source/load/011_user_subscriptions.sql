-- The purpose of this SQL script is to load the generated user subscription history data
-- from the source CSV file into the source.user_subscriptions table.
-- SQL query is formatted to be compatible with psql, giving it the ability to run on the command line.
-- To execute the script, open terminal and run the following command:
    -- psql -d pulse_music -f database/source/load/011_user_subscriptions.sql

\copy source.user_subscriptions (subscription_id, plan_name, billing_cycle, start_date, end_date, user_id, subscription_status, auto_renew, created_at, updated_at) FROM 'data/source/raw/user_subscriptions.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', NULL '');