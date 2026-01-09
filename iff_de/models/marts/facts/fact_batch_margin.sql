WITH avg_material_costs AS(
    SELECT
        raw_material_sk,
        AVG(market_price_usd_per_kg) as avg_market_price_usd_per_kg -- Im assuming the average price of suppliers is sufficient to calculate approx. cost
    FROM {{ ref('stg_raw_material_prices') }}
    GROUP BY raw_material_sk
),

formulation_component_prices AS(
    select 
        batch_sk,
        component_pct,
        avg_market_price_usd_per_kg
    FROM {{ ref('stg_formulation_components') }} fc
    JOIN avg_material_costs amc on fc.raw_material_sk = amc.raw_material_sk
),

average_sell_prices as(
    SELECT
        batch_sk,
        avg(price_per_kg) as avg_price_per_kg
    FROM {{ ref('stg_customer_orders') }}
    GROUP BY batch_sk
)

select
    any_value(batch_id) as batch_id,
    bm.batch_sk,
    any_value(production_date) as production_date,
    any_value(flavor_name_sk) as flavor_name_sk,
    any_value(total_weight_kg) as total_weight_kg,
    any_value(cost_per_kg) as production_cost_per_kg,
    SUM(fcp.avg_market_price_usd_per_kg * fcp.component_pct) as avg_component_market_price_usd_per_kg,
    (any_value(cost_per_kg)+SUM(fcp.avg_market_price_usd_per_kg * fcp.component_pct)) as cost_usd_per_kg, -- This should be rewritten without logic duplication
    any_value(asp.avg_price_per_kg) as average_sell_price,
    any_value(asp.avg_price_per_kg) - (any_value(cost_per_kg)+SUM(fcp.avg_market_price_usd_per_kg * fcp.component_pct)) as margin_usd_per_kg -- This should be rewritten without logic duplication
FROM {{ ref('stg_batch_metadata') }} bm
JOIN formulation_component_prices fcp on fcp.batch_sk = bm.batch_sk
JOIN average_sell_prices asp on asp.batch_sk = bm.batch_sk
group by bm.batch_sk