-- The purpose of this SQL script is to create the "fact_subscription_event" table in the Pulse Music Analytics database gold schema.

DROP TABLE gold.fact_subscription_event;

CREATE TABLE gold.fact_subscription_event (
    subscription_event_key BIGINT GENERATED ALWAYS AS IDENTITY
        PRIMARY KEY,

    subscription_id UUID NOT NULL,

    date_key INTEGER NOT NULL,
    user_key INTEGER NOT NULL,
    plan_key INTEGER NOT NULL,

    event_type VARCHAR(50) NOT NULL,
    auto_renew BOOLEAN NOT NULL,

    CONSTRAINT fk_fact_subscription_event_date
        FOREIGN KEY (date_key)
        REFERENCES gold.dim_date(date_key),

    CONSTRAINT fk_fact_subscription_event_user
        FOREIGN KEY (user_key)
        REFERENCES gold.dim_user(user_key),

    CONSTRAINT fk_fact_subscription_event_plan
        FOREIGN KEY (plan_key)
        REFERENCES gold.dim_plan(plan_key),

    CONSTRAINT uq_fact_subscription_event
        UNIQUE (subscription_id, event_type)
)
;