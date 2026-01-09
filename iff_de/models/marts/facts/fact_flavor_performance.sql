WITH batch_dim AS (
    SELECT
        b.batch_id,
        f.flavor_name_id,
        DATE_TRUNC(b.production_date, MONTH) AS month,
        b.total_weight_kg,
        b.cost_per_kg
    FROM {{ ref('stg_batch_metadata') }} b
    JOIN {{ ref('dim_flavor') }} f
      ON b.flavor_name_sk = f.flavor_name_id
),

batch_preferences AS (
    SELECT
        pr.batch_id,
        AVG(pr.preference) AS avg_preference,
        AVG(pr.intensity) AS avg_intensity,
        AVG(pr.off_note) AS avg_off_note,
        COUNT(*) AS rating_count
    FROM {{ ref('stg_panel_ratings') }} pr
    GROUP BY pr.batch_id
),

batch_enriched AS (
    SELECT
        d.flavor_name_id,
        d.month,
        d.batch_id,
        d.total_weight_kg,
        d.cost_per_kg,
        p.avg_preference,
        p.avg_intensity,
        p.avg_off_note,
        p.rating_count
    FROM batch_dim d
    JOIN batch_preferences p
      ON d.batch_id = p.batch_id
),

flavor_month_agg AS (
    SELECT
        flavor_name_id,
        month,

        AVG(avg_preference) AS avg_preference_score,
        AVG(avg_intensity) AS avg_intensity,
        AVG(avg_off_note) AS avg_off_note,
        SUM(rating_count) AS total_ratings,

        SUM(cost_per_kg * total_weight_kg)
          / NULLIF(SUM(total_weight_kg), 0) AS avg_cost_per_kg,

        COUNT(DISTINCT batch_id) AS batch_count,
        SUM(total_weight_kg) AS total_volume_kg

    FROM batch_enriched
    GROUP BY flavor_name_id, month
)

SELECT *
FROM flavor_month_agg