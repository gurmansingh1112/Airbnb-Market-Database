-- Select the project database
use airbnb_market;
show tables;

-- Previewing important listing attributes before transformation
SELECT listing_id, host_id, neighbourhood,
       neighbourhood_group, room_type, price,
       availability_365, review_scores_rating
FROM stg_listings
LIMIT 10;

-- Comparing total listings with unique listings and hosts
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT listing_id) AS unique_listings,
    COUNT(DISTINCT host_id) AS unique_hosts
FROM stg_listings;

-- Checking for duplicate review IDs
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT review_id) AS unique_reviews
FROM stg_reviews;

-- Checking the uniqueness of listing and date combinations
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT listing_id, date) AS unique_records
FROM stg_calendar;

-- Identifying the most frequently duplicated review IDs
SELECT review_id, COUNT(*) AS frequency
FROM stg_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY frequency DESC
LIMIT 10;

-- Checking for missing review IDs before assigning the primary key
SELECT COUNT(*) AS missing_review_ids
FROM stg_reviews
WHERE review_id IS NULL;

-- Identifying missing values in important listing attributes
SELECT
    SUM(host_id IS NULL OR host_id = 0) AS missing_hosts,
    SUM(neighbourhood IS NULL OR TRIM(neighbourhood) = '') AS missing_neighbourhoods,
    SUM(price IS NULL OR TRIM(price) = '') AS missing_prices,
    SUM(review_scores_rating IS NULL OR TRIM(review_scores_rating) = '') AS missing_ratings
FROM stg_listings;

-- Examine listing ID lengths to understand their size distribution
SELECT
    LENGTH(listing_id) AS id_length,
    COUNT(*) AS frequency
FROM stg_listings
GROUP BY LENGTH(listing_id)
ORDER BY id_length;

-- Improving listing ID lookups during data validation
CREATE INDEX idx_stg_listing_id
ON stg_listings(listing_id);

-- Monitoring active database processes during large queries
show full PROCESSLIST;

-- Used during development to stop a long-running query
-- kill query 29;

-- Verifying that the staging index has been created
SHOW INDEX FROM airbnb_market.stg_listings;

-- Identifying reviews without a corresponding listing
SELECT COUNT(*) AS orphan_reviews
FROM stg_reviews r
LEFT JOIN stg_listings l
    ON r.listing_id = l.listing_id
WHERE l.listing_id IS NULL;

-- Identifying calendar records without a corresponding listing
SELECT COUNT(*) AS orphan_calendar_records
FROM stg_calendar c
LEFT JOIN stg_listings l
    ON c.listing_id = l.listing_id
WHERE l.listing_id IS NULL;

-- Checking whether duplicate review IDs belong to different listings
SELECT review_id,
       COUNT(*) AS frequency,
       COUNT(DISTINCT listing_id) AS different_listings
FROM stg_reviews
GROUP BY review_id
HAVING COUNT(DISTINCT listing_id) > 1
LIMIT 20;

-- Summarising the total records across all staging tables
SELECT
    (SELECT COUNT(*) FROM stg_listings) AS listings,
    (SELECT COUNT(*) FROM stg_reviews) AS reviews,
    (SELECT COUNT(*) FROM stg_calendar) AS calendar,
    (SELECT COUNT(*) FROM stg_neighbourhoods) AS neighbourhoods;

-- Checking for inconsistent information associated with the same host ID
SELECT host_id
FROM stg_listings
GROUP BY host_id
HAVING COUNT(DISTINCT host_name) > 1
    OR COUNT(DISTINCT host_is_superhost) > 1
    OR COUNT(DISTINCT host_identity_verified) > 1;

-- Verifying that listings can be matched with their respective hosts
-- and neighbourhoods before insertion into the final table
SELECT
    COUNT(*) AS total_listings,
    COUNT(n.neighbourhood_id) AS matched_neighbourhoods,
    COUNT(h.host_id) AS matched_hosts
FROM stg_listings s
LEFT JOIN boroughs b
    ON TRIM(s.neighbourhood_group) = b.borough_name
LEFT JOIN neighbourhoods n
    ON TRIM(s.neighbourhood) = n.neighbourhood_name
    AND b.borough_id = n.borough_id
LEFT JOIN hosts h
    ON s.host_id = h.host_id;

-- Inspecting raw values before converting them into appropriate data types
SELECT
    price,
    bathrooms,
    bedrooms,
    beds,
    first_review,
    last_review,
    review_scores_rating,
    instant_bookable,
    reviews_per_month
FROM stg_listings
LIMIT 20;

-- Checking whether bathrooms and instant booking attributes contain usable data
SELECT
    COUNT(*) AS total_records,
    COUNT(NULLIF(TRIM(bathrooms), '')) AS populated_bathrooms,
    COUNT(NULLIF(TRIM(instant_bookable), '')) AS populated_instant_bookable
FROM stg_listings;

-- Removing attributes that contain no usable data from the final schema
ALTER TABLE listings
DROP COLUMN bathrooms,
DROP COLUMN instant_bookable;

-- Verifying the updated structure of the listings table
DESCRIBE listings;