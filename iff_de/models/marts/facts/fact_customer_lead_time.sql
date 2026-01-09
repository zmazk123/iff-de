SELECT
    order_id,
    order_date,
    due_date,
    production_date as fullfilment_date, -- Since we don't have other info on fulfillment date I'm using production date from batch metadata
    customer_sk,
    region_sk,
    DATE_DIFF(due_date, order_date, DAY) as requested_lead_time_days,
    DATE_DIFF(production_date, order_date, DAY) as actual_lead_time_days,
    IF(DATE_DIFF(production_date, order_date, DAY) < DATE_DIFF(due_date, order_date, DAY), true, false) as on_time_flag
FROM {{ ref('stg_customer_orders') }} co
JOIN {{ ref('stg_batch_metadata') }} bm ON co.batch_sk = bm.batch_sk