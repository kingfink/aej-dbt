-- Priority pages Google has not indexed, or that lost indexed status.
-- Pages with a missing or failed inspection have index_status = 'unknown' (or a stale
-- last_inspected_date) and are deliberately not listed as unindexed.
select
    page_path,
    page_type,
    job_id,
    index_status,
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
from {{ ref("dim_page_indexing") }}
where is_active_unindexed or (is_regression and is_priority_page)
order by is_regression desc, last_observed_indexed_date desc, page_path
