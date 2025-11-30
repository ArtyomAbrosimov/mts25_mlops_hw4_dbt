{% macro amount_bucket(amount_column) %}
    CASE
        WHEN {{ amount_column }} < 10 THEN '0-10'
        WHEN {{ amount_column }} < 50 THEN '10-50'
        WHEN {{ amount_column }} < 100 THEN '50-100'
        WHEN {{ amount_column }} < 200 THEN '100-200'
        WHEN {{ amount_column }} < 500 THEN '200-500'
        ELSE '500+'
    END
{% endmacro %}