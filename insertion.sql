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

DESCRIBE hosts;

SELECT
    host_id,
    host_name,
    host_since,
    host_response_rate,
    host_acceptance_rate,
    host_is_superhost,
    host_identity_verified
FROM stg_listings
LIMIT 20;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT host_id) AS unique_hosts,
    COUNT(NULLIF(TRIM(host_since), '')) AS populated_host_since,
    COUNT(NULLIF(TRIM(host_response_rate), '')) AS populated_response_rate,
    COUNT(NULLIF(TRIM(host_acceptance_rate), '')) AS populated_acceptance_rate
FROM stg_listings;

ALTER TABLE hosts
    DROP COLUMN host_since,
    DROP COLUMN host_response_rate,
    DROP COLUMN host_acceptance_rate;

DESCRIBE hosts;

INSERT INTO hosts (
    host_id,
    host_name,
    host_is_superhost,
    host_identity_verified
)
SELECT DISTINCT
    host_id,
    NULLIF(TRIM(host_name), ''),
    CASE
        WHEN host_is_superhost = 't' THEN 1
        WHEN host_is_superhost = 'f' THEN 0
        ELSE NULL
    END,
    CASE
        WHEN host_identity_verified = 't' THEN 1
        WHEN host_identity_verified = 'f' THEN 0
        ELSE NULL
    END
FROM stg_listings
WHERE host_id IS NOT NULL;

SELECT COUNT(*) FROM hosts;

SELECT * FROM hosts LIMIT 10;

Describe listings;


-- Staging se clean data final listings table mein daalna hai
-- Staging se clean data final listings mein daalna hai
INSERT INTO listings (
    listing_id, listing_name, host_id, neighbourhood_id,
    latitude, longitude, property_type, room_type,
    accommodates, bedrooms, beds, price,
    minimum_nights, maximum_nights, availability_365,
    number_of_reviews, first_review, last_review,
    review_scores_rating, reviews_per_month
)
SELECT
    s.listing_id,
    s.listing_name,
    s.host_id,
    n.neighbourhood_id,
    NULLIF(s.latitude, ''),
    NULLIF(s.longitude, ''),
    s.property_type,
    s.room_type,
    NULLIF(s.accommodates, ''),
    NULLIF(s.bedrooms, ''),
    NULLIF(s.beds, ''),
    -- Price se dollar aur comma hata rahe hain
    NULLIF(REPLACE(REPLACE(s.price, '$', ''), ',', ''), ''),
    -- Khaali values ko NULL bana rahe hain
    NULLIF(s.minimum_nights, ''),
    NULLIF(s.maximum_nights, ''),
    NULLIF(s.availability_365, ''),
    NULLIF(s.number_of_reviews, ''),
    NULLIF(s.first_review, ''),
    NULLIF(s.last_review, ''),
    NULLIF(s.review_scores_rating, ''),
    NULLIF(s.reviews_per_month, '')
FROM stg_listings s
-- Naam match karke neighbourhood ID le rahe hain
JOIN boroughs b
ON TRIM(s.neighbourhood_group) = b.borough_name
JOIN neighbourhoods n
ON TRIM(s.neighbourhood) = n.neighbourhood_name
AND b.borough_id = n.borough_id;

-- Check karna hai ki saari 12376 listings insert hui hain
SELECT COUNT(*) FROM listings;

-- Check karna hai ki cleaned data sahi dikh raha hai
SELECT * FROM listings LIMIT 5;

-- Total reviews aur unique review IDs compare karni hain
-- Taaki duplicate IDs ka pata chale

SELECT
    COUNT(*) AS total_reviews,
    COUNT(DISTINCT review_id) AS unique_reviews
FROM stg_reviews;

-- Missing review IDs check karni hain
SELECT COUNT(*)
FROM stg_reviews
WHERE review_id IS NULL;

-- Repeated review IDs ka sample dekhna hai
SELECT review_id, COUNT(*) AS total
FROM stg_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
LIMIT 5;

-- Final table ka structure dekhna hai
DESCRIBE reviews;

-- Har review ID ka ek hi record insert karna hai
INSERT INTO reviews (
    review_id, listing_id, review_date,
    reviewer_id, reviewer_name, comments
)
SELECT
    review_id, listing_id, review_date,
    reviewer_id, reviewer_name, comments
FROM (
    SELECT *,
        -- Same ID wale records ko numbering deni hai
        ROW_NUMBER() OVER (
            PARTITION BY review_id
            ORDER BY review_date DESC
        ) AS rn
    FROM stg_reviews
) AS r
-- Har ID ka sirf pehla record lena hai
WHERE rn = 1;

-- Total inserted reviews check karne hain
SELECT COUNT(*) FROM reviews;

-- Calendar ke columns check karne hain insertion ke liye
DESCRIBE calendar;

-- Total calendar records check karne hain
SELECT COUNT(*) FROM stg_calendar;

-- Staging se calendar ka data final table mein daalna hai
INSERT INTO calendar (
    listing_id, date, available,
    minimum_nights, maximum_nights
)
SELECT
    listing_id,
    date,
    -- Available hai toh 1, nahi toh 0
    CASE
        WHEN available = 't' THEN 1
        WHEN available = 'f' THEN 0
        ELSE NULL
    END,
    -- Khaali values ko NULL banana hai
    NULLIF(minimum_nights, ''),
    NULLIF(maximum_nights, '')
FROM stg_calendar;


-- Check karna hai ki saare records insert hue
SELECT COUNT(*) FROM calendar;

-- Sample data check karna hai
SELECT * FROM calendar LIMIT 5;