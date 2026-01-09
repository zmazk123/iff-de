WITH unified AS(
select 
    md5(rm_code) as raw_material_id,
    rm_code as rm_code,
    rm_name as rm_name,
    null as rm_desc

from {{ ref('stg_raw_material_prices') }}
UNION DISTINCT
select 
    md5(rm_code) as raw_material_id,
    rm_code as rm_code,
    rm_name as rm_name,
    rm_desc as rm_desc

from {{ ref('stg_formulation_components') }}
)

SELECT
    md5(rm_code) as raw_material_id,
    rm_code,
    ANY_VALUE(rm_name) AS rm_name,
    ANY_VALUE(rm_desc) AS rm_desc
FROM unified
WHERE rm_code IS NOT NULL
GROUP BY rm_code