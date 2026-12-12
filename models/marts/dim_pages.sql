with
    page_paths as (
        select page_path
        from {{ ref("stg_google_search_console__url_impressions") }}

        union all

        select page_path
        from {{ ref("stg_posthog__events") }}
        where page_path is not null

        union all

        select page_path
        from {{ ref("stg_google_search_console__url_inspections") }}
    ),

    pages as (
        select distinct
            {{ dbt_utils.generate_surrogate_key(["page_path"]) }} as page_id,
            page_path,
            {{ get_page_type("page_path") }} as page_type
        from page_paths
    ),

    history as (
        select
            page_path,
            count(*) as n_inspections,
            min(snapshot_date) as first_inspected_date,
            min(
                if(index_status = "indexed", snapshot_date, null)
            ) as first_observed_indexed_date,
            max(
                if(index_status = "indexed", snapshot_date, null)
            ) as last_observed_indexed_date
        from {{ ref("stg_google_search_console__url_inspections") }}
        group by 1
    ),

    latest as (
        select i.*, max(i.snapshot_date) over () as latest_snapshot_date
        from {{ ref("stg_google_search_console__url_inspections") }} as i
        where i.snapshot_date is not null
        qualify
            row_number() over (partition by i.page_path order by i.snapshot_date desc)
            = 1
    ),

    indexing as (
        select
            p.page_id,
            j.job_id,
            p.page_type,
            p.page_path,
            coalesce(j.is_active, p.page_type != "job") as is_priority_page,
            l.inspection_url,
            l.index_status,
            l.index_verdict,
            l.coverage_state,
            l.robots_txt_state,
            l.indexing_state,
            l.page_fetch_state,
            l.last_crawl_ts,
            l.google_canonical,
            l.user_canonical,
            l.is_canonical_mismatch,
            l.crawled_as,
            l.rich_results_verdict,
            l.rich_results_items,
            l.snapshot_date as last_inspected_date,
            l.inspected_ts as last_inspected_ts,
            date_diff(
                l.latest_snapshot_date, l.snapshot_date, day
            ) as n_days_since_inspection,
            h.n_inspections,
            h.first_inspected_date,
            h.first_observed_indexed_date,
            h.last_observed_indexed_date
        from pages as p
        left join latest as l on p.page_path = l.page_path
        left join history as h on p.page_path = h.page_path
        left join
            {{ ref("dim_jobs") }} as j
            on {{ get_organization_slug("p.page_path") }} = j.organization_slug
            and {{ get_job_slug("p.page_path") }} = j.job_slug
    )

select
    *,
    coalesce(
        index_status = "not_indexed" and is_priority_page, false
    ) as is_active_unindexed,
    coalesce(
        index_status = "not_indexed" and first_observed_indexed_date is not null, false
    ) as is_regression
from indexing
