/* Incremental implementation - can't implement due to billing on BQ. As the data gets larger it makes sense to do a incremental materialization as we save costs by only processing data for last few days instead of everything.
{{ config(
    materialized='incremental',
    unique_key='formulation_component_id',
    incremental_strategy='merge'
) }}*/

/*
Careful:

There is an issue here. We have multiple material-supllier prices in the same day, but we dont know which one is the latest. date column should be date+time!!
*/

select 
    md5(date || rm_code || supplier) as raw_material_price_id, -- Custom key "date+rm_code" to represent a price in a day. We also add supplier to the grain as we should track prices by suppliers.
    date as date,
    cast(rm_code as string) as rm_code,
    md5(cast(rm_code as string)) as raw_material_sk,
    trim(rm_name) as rm_name,
    cast(market_price_usd_per_kg as decimal) as market_price_usd_per_kg,
    trim(supplier) as supplier,
    ingestion_date as ingestion_date

from (
    {{ deduplicate_latest_batch(
        source('iff_data', 'raw_material_prices'),
        'date, rm_code, supplier',
        'ingestion_date'
    ) }}
)