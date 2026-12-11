select
    i.url_inspection_id,
    i.snapshot_date,
    p.page_id,
    j.job_id,
    i.index_status,
    i.index_verdict,
    i.coverage_state,
    i.page_fetch_state,
    i.last_crawl_ts,
    i.google_canonical,
    i.user_canonical,
    i.rich_results_verdict,
    i.inspected_ts,
    1 as n_inspections,
    coalesce(
        array_length(json_query_array(i.rich_results_items)), 0
    ) as n_rich_results_types
from {{ ref("stg_google_search_console__url_inspections") }} as i
left join {{ ref("dim_pages") }} as p on i.page_path = p.page_path
left join
    {{ ref("dim_jobs") }} as j
    on i.organization_slug = j.organization_slug
    and i.job_slug = j.job_slug
