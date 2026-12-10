-- Source schema containing raw ingested data
CREATE SCHEMA IF NOT EXISTS source;

-- Bronze schema containing unaltered data from source schema
CREATE SCHEMA IF NOT EXISTS bronze;

--  Silver shcema containing cleaned and standardized data from bronze schema
CREATE SCHEMA IF NOT EXISTS silver;

-- Gold schema containing aggregated and business-ready data from silver schema
CREATE SCHEMA IF NOT EXISTS gold;