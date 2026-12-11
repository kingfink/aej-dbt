select
    c.customer_id,
    es.subscriber_id,
    c.source_customer_id,
    c.email_address,
    c.currency,
    c.is_delinquent,
    c.created_ts
from {{ ref("stg_stripe__customers") }} as c
left join
    {{ ref("dim_email_subscribers") }} as es on c.email_address = es.email_address
