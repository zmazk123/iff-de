SELECT
    region_sk,
    any_value(region) as region
FROM {{ ref('stg_customer_orders') }}
WHERE region_sk is not NULL
GROUP BY region_sk