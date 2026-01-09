/* Incremental implementation - can't implement due to billing on BQ. As the data gets larger it makes sense to do a incremental materialization as we save costs by only processing data for last few days instead of everything.
{{ config(
    materialized='incremental',
    unique_key='formulation_component_id',
    incremental_strategy='merge'
) }}*/

select 
    md5(date || batch_id || panelist_id) as panel_rating_id, -- Custom key "date+batch_id+panelist_id" to represent an evaluation in a batch. We include the date as we may need time series?
    date as evaluation_date,
    cast(batch_id as string) as batch_id,
    md5(cast(batch_id as string)) as batch_sk,
    cast(panelist_id as string) as panelist_id,
    trim(region) as region,
    cast(intensity as decimal) as intensity,
    cast(preference as decimal) as preference,
    cast(off_note as decimal) as off_note,
    trim(comments) as comments,
    ingestion_date as ingestion_date

from (
    {{ deduplicate_latest_batch(
        source('iff_data', 'panel_ratings'),
        'date, batch_id, panelist_id',
        'ingestion_date'
    ) }}
)