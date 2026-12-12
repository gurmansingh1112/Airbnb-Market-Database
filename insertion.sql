use airbnb_market;

INSERT INTO boroughs (borough_name)
SELECT DISTINCT TRIM(neighbourhood_group)   
FROM stg_neighbourhoods
WHERE neighbourhood_group IS NOT NULL
AND TRIM(neighbourhood_group) <> '';

#code explanation:
#INSERT INTO table_b (column_x, column_y)
#SELECT column_a, column_b
#FROM table_a;

#Is technique ko INSERT INTO ... SELECT kehte hain.

select * from boroughs;

INSERT INTO neighbourhoods (neighbourhood_name, borough_id)
SELECT DISTINCT
    TRIM(s.neighbourhood),
    b.borough_id
FROM stg_neighbourhoods s
JOIN boroughs b
    ON TRIM(s.neighbourhood_group) = b.borough_name
WHERE s.neighbourhood IS NOT NULL
AND TRIM(s.neighbourhood) <> '';

select * from neighbourhoods;