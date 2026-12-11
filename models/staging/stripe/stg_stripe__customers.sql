select
    {{ dbt_utils.generate_surrogate_key(["'stripe'", "id"]) }} as customer_id,
    id as source_customer_id,
    {{ normalize_email_address("email") }} as email_address,
    lower(currency) as currency,
    coalesce(delinquent, false) as is_delinquent,
    timestamp_seconds(created) as created_ts,
    timestamp_millis(cast(cast(_dlt_load_id as float64) * 1000 as int64)) as loaded_ts
from {{ source("stripe", "customer") }}
where id is not null
