{# dlt only creates a column once some row has a value, so use whichever email columns the raw table has. #}
{% set email_sources = [] %}
{% if execute %}
    {% set raw_columns = (
        adapter.get_columns_in_relation(source("stripe", "charge"))
        | map(attribute="name")
        | list
    ) %}
    {% for column in ["billing_details__email", "receipt_email"] %}
        {% if column in raw_columns %} {% do email_sources.append(column) %} {% endif %}
    {% endfor %}
{% endif %}

select
    {{ dbt_utils.generate_surrogate_key(["'stripe'", "id"]) }} as charge_id,
    id as source_charge_id,
    lower(currency) as currency,
    status,
    {{
        normalize_email_address(
            "nullif("
            ~ (
                "coalesce(" ~ email_sources | join(", ") ~ ")"
                if email_sources
                else "cast(null as string)"
            )
            ~ ", '')"
        )
    }} as email_address,
    amount,
    amount_refunded,
    coalesce(refunded, false) as is_refunded,
    coalesce(disputed, false) as is_disputed,
    timestamp_seconds(created) as created_ts,
    timestamp_millis(cast(cast(_dlt_load_id as float64) * 1000 as int64)) as loaded_ts
from {{ source("stripe", "charge") }}
where id is not null
