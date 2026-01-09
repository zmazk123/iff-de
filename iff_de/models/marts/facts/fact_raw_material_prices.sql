SELECT
 s.rm_code,
 any_value(s.raw_material_sk) as raw_material_sk,
 s.date,
 AVG(market_price_usd_per_kg) as avg_market_price_usd_per_kg

FROM {{ ref('stg_raw_material_prices') }} s

GROUP BY s.rm_code, s.date