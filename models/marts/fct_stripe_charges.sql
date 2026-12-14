select
    c.charge_id,
    c.source_charge_id,
    c.currency,
    c.status,
    c.email_address,
    c.amount,
    c.amount_refunded,
    c.is_refunded,
    c.is_disputed,
    c.created_ts
from {{ ref("stg_stripe__charges") }} as c
