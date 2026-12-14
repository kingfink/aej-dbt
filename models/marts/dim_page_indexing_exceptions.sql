select
    page_id,
    job_id,
    page_type,
    page_path,
    index_status,
    is_active_unindexed,
    is_regression,
    coverage_state,
    page_fetch_state,
    robots_txt_state,
    indexing_state,
    last_crawl_ts,
    google_canonical,
    user_canonical,
    is_canonical_mismatch,
    rich_results_verdict,
    rich_results_items,
    first_observed_indexed_date,
    last_observed_indexed_date,
    last_inspected_date,
    n_days_since_inspection
from {{ ref("dim_pages") }}
where is_active_unindexed or (is_regression and is_active_job_or_landing_page)
