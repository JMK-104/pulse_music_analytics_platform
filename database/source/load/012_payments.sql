-- The purpose of this SQL script is to load the generated payment history data
-- from the source CSV file into the source.payments table.
-- SQL query is formatted to be compatible with psql, giving it the ability to run on the command line.
-- To execute the script, open terminal and run the following command:
    -- psql -d pulse_music -f database/source/load/012_payments.sql

\copy source.payments (payment_id, payment_timestamp, amount, currency, payment_method, subscription_id, user_id, payment_status, created_at) FROM 'data/source/raw/payments.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',', NULL '');