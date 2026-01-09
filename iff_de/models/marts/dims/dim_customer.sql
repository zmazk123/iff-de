SELECT
    customer_sk,
    any_value(customer) as customer_name
FROM {{ ref('stg_customer_orders') }}
WHERE customer_sk is not NULL
GROUP BY customer_sk
