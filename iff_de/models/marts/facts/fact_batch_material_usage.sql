SELECT 
    fc.batch_id,
    production_date,
    raw_material_sk,
    component_pct,
    flavor_name_sk,
    component_pct*total_weight_kg as material_quantitiy_kg
FROM {{ ref('stg_formulation_components') }} fc
JOIN {{ ref('stg_batch_metadata') }} bm on fc.batch_sk = bm.batch_sk