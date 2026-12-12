with
    inspections as (
        select
            cast(snapshot_date as date) as snapshot_date,
            cast(inspected_at as timestamp) as inspected_ts,
            {{ normalize_page_path("inspection_url") }} as page_path,
            inspection_url,
            upper(index_verdict) as index_verdict,
            coverage_state,
            robots_txt_state,
            indexing_state,
            page_fetch_state,
            cast(last_crawl_time as timestamp) as last_crawl_ts,
            google_canonical,
            user_canonical,
            crawled_as,
            upper(rich_results_verdict) as rich_results_verdict,
            rich_results_items,
            timestamp_seconds(cast(cast(_dlt_load_id as float64) as int64)) as loaded_ts
        from {{ source("google_search_console_url_inspection", "url_inspections") }}
    ),

    deduplicated as (
        select *
        from inspections
        where page_path is not null
        qualify
            row_number() over (
                partition by page_path, snapshot_date
                order by inspected_ts desc, inspection_url
            )
            = 1
    )

select
    {{ dbt_utils.generate_surrogate_key(["page_path", "snapshot_date"]) }}
    as url_inspection_id,
    snapshot_date,
    inspected_ts,
    page_path,
    {{ get_organization_slug("page_path") }} as organization_slug,
    {{ get_job_slug("page_path") }} as job_slug,
    inspection_url,
    case
        when index_verdict = "PASS"
        then "indexed"
        when index_verdict in ("FAIL", "NEUTRAL", "PARTIAL")
        then "not_indexed"
        else "unknown"
    end as index_status,
    index_verdict,
    coverage_state,
    robots_txt_state,
    indexing_state,
    page_fetch_state,
    last_crawl_ts,
    google_canonical,
    user_canonical,
    google_canonical != user_canonical as is_canonical_mismatch,
    crawled_as,
    rich_results_verdict,
    rich_results_items,
    loaded_ts
from deduplicated
