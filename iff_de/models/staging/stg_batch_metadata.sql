/* Incremental implementation - can't implement due to billing on BQ. As the data gets larger it makes sense to do a incremental materialization as we save costs by only processing data for last few days instead of everything.
{{ config(
    materialized='incremental',
    unique_key='formulation_component_id',
    incremental_strategy='merge'
) }}*/

/*
Is key_note dependant on flavor_name or on specific batch??? If its dependant on flavour_name it may make sense to create a new table flavor(flavor_name, key_note)
*/

select 
    cast(batch_id as string) as batch_id,
    md5(cast(batch_id as string)) as batch_sk,
    date as production_date,
    trim(flavor_name) as flavor_name,
    md5(cast(flavor_name as string)) as flavor_name_sk,
    trim(category) as category,
    trim(key_note) as key_note,
    trim(facility) as facility,
    trim(supplier) as supplier,
    cast(total_weight_kg as decimal) as total_weight_kg,
    cast(cost_per_kg as decimal) as cost_per_kg,
    cast(moisture_pct as decimal) as moisture_pct,
    cast(ph as decimal) as ph,
    cast(yield_pct as decimal)/100 as yield_pct,
    ingestion_date as ingestion_date

from (
    {{ deduplicate_latest_batch(
        source('iff_data', 'batch_metadata'),
        'batch_id',
        'ingestion_date'
    ) }}
)