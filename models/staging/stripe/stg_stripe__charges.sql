select
    {{ dbt_utils.generate_surrogate_key(["'stripe'", "id"]) }} as charge_id,
    id as source_charge_id,
    if(
        customer is null,
        null,
        {{ dbt_utils.generate_surrogate_key(["'stripe'", "customer"]) }}
    ) as customer_id,
    lower(currency) as currency,
    status,
    amount,
    amount_refunded,
    coalesce(refunded, false) as is_refunded,
    coalesce(disputed, false) as is_disputed,
    timestamp_seconds(created) as created_ts,
    timestamp_millis(cast(cast(_dlt_load_id as float64) * 1000 as int64)) as loaded_ts
from {{ source("stripe", "charge") }}
where id is not null
