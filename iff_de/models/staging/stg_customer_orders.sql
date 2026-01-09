/* Incremental implementation - can't implement due to billing on BQ. As the data gets larger it makes sense to do a incremental materialization as we save costs by only processing data for last few days instead of everything.
{{ config(
    materialized='incremental',
    unique_key='formulation_component_id',
    incremental_strategy='merge'
) }}*/
select 
    cast(order_id as string) as order_id,
    order_date as order_date,
    due_date as due_date,
    trim(customer) as customer,
    md5(cast(customer as string)) as customer_sk,
    trim(region) as region,
    md5(cast(region as string)) as region_sk,
    cast(batch_id as string) as batch_id,
    md5(cast(batch_id as string)) as batch_sk,
    cast(qty_kg as decimal) as qty_kg,
    cast(price_per_kg as decimal) as price_per_kg,
    ingestion_date as ingestion_date

from (
    {{ deduplicate_latest_batch(
        source('iff_data', 'customer_orders'),
        'order_id',
        'ingestion_date'
    ) }}
)