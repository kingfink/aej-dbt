select
    c.charge_id,
    c.source_charge_id,
    c.customer_id,
    c.currency,
    c.status,
    1 as n_charges,
    c.amount as sum_amount,
    c.amount_refunded as sum_amount_refunded,
    c.is_refunded,
    c.is_disputed,
    c.created_ts
from {{ ref("stg_stripe__charges") }} as c
