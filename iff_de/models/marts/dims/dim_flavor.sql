select 
    md5(flavor_name) as flavor_name_id,
    flavor_name,
    any_value(category) as category,
    any_value(key_note) as key_note

from {{ ref('stg_batch_metadata') }}

group by flavor_name