{% test is_between(model, column_name, from, to) %}

select *
from {{ model }}
where {{ column_name }} NOT BETWEEN {{ from }} AND {{ to }}

{% endtest %}