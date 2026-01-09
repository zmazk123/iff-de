/* Incremental implementation - can't implement due to billing on BQ. As the data gets larger it makes sense to do a incremental materialization as we save costs by only processing data for last few days instead of everything.
{{ config(
    materialized='incremental',
    unique_key='formulation_component_id',
    incremental_strategy='merge'
) }}*/

select 
    md5(batch_id || rm_code) as formulation_component_id, -- Custom key "batch_id+rm_code" to represent a raw material in a batch
    cast(batch_id as string) as batch_id,
    md5(cast(batch_id as string)) as batch_sk,
    cast(rm_code as string) as rm_code,
    md5(cast(rm_code as string)) as raw_material_sk,
    trim(rm_name) as rm_name,
    trim(rm_desc) as rm_desc,
    cast(component_pct as decimal)/100 as component_pct,
    ingestion_date as ingestion_date

from (
    {{ deduplicate_latest_batch(
        source('iff_data', 'formulation_components'),
        'batch_id, rm_code',
        'ingestion_date'
    ) }}
)