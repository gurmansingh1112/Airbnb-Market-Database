Use airbnb_market;
Select b.borough_name,n.neighbourhood_name, COUNT(l.listing_id) as total_listings from boroughs b inner join neighbourhoods n
on b.borough_id = n.borough_id inner join 
listings l on n.neighbourhood_id = l.neighbourhood_id 
group by b.borough_name,n.neighbourhood_name
order by total_listings desc 
limit 10;

Select b.borough_name,n.neighbourhood_name, avg(l.price) as avg_price,COUNT(l.listing_id) as total_listings  from boroughs b inner join neighbourhoods n
on b.borough_id = n.borough_id inner join 
listings l on n.neighbourhood_id = l.neighbourhood_id 
group by b.borough_name,n.neighbourhood_name
order by avg_price desc 
limit 10;


Select b.borough_name,n.neighbourhood_name,l.room_type, avg(l.price) as avg_price,COUNT(l.listing_id) as total_listings  from boroughs b inner join neighbourhoods n
on b.borough_id = n.borough_id inner join 
listings l on n.neighbourhood_id = l.neighbourhood_id 
group by b.borough_name,n.neighbourhood_name
order by avg_price desc 
limit 10;

select h.host_id, h.host_name, COUNT(l.listing_id) as total_listings from hosts h inner join listings l on h.host_id = l.host_id
group by h.host_id, h.host_name
order by total_listings desc
limit 10;

-- Compare the performance of superhosts and normal hosts
SELECT
    CASE
        WHEN h.host_is_superhost = 1 THEN 'Superhost'
        ELSE 'Normal Host'
    END AS host_type,
    COUNT(l.listing_id) AS total_listings,
    ROUND(AVG(l.price), 2) AS avg_price,
    ROUND(AVG(l.review_scores_rating), 2) AS avg_rating
FROM hosts h
JOIN listings l
ON h.host_id = l.host_id
-- Exclude hosts with an unknown superhost status
WHERE h.host_is_superhost IS NOT NULL
GROUP BY h.host_is_superhost;

-- Create price categories and compare their ratings
SELECT
    CASE
        WHEN l.price < 100 THEN 'Budget'
        WHEN l.price < 200 THEN 'Mid-range'
        WHEN l.price < 300 THEN 'Premium'
        ELSE 'Luxury'
    END AS price_category,
    COUNT(l.listing_id) AS total_listings,
    ROUND(AVG(l.review_scores_rating), 2) AS avg_rating
FROM listings l
-- Exclude listings with missing prices
WHERE l.price IS NOT NULL
GROUP BY price_category
ORDER BY total_listings DESC;

-- Check Airbnb availability for each month
SELECT
    YEAR(date) AS year,
    MONTH(date) AS month,
    COUNT(*) AS total_listing_days,
    SUM(available) AS available_days,
    ROUND(AVG(available) * 100, 2) AS availability_pct
FROM calendar
WHERE available IS NOT NULL
GROUP BY YEAR(date), MONTH(date)
ORDER BY year, month;

-- Check how many reviews were submitted in each month
SELECT
    MONTH(review_date) AS month,
    COUNT(*) AS total_reviews
FROM reviews
GROUP BY MONTH(review_date)
ORDER BY month;

-- Find locations with affordable prices and good ratings
SELECT
    b.borough_name,
    n.neighbourhood_name,
    ROUND(AVG(l.price), 2) AS avg_price,
    ROUND(AVG(l.review_scores_rating), 2) AS avg_rating,
    COUNT(*) AS total_listings
FROM listings l
JOIN neighbourhoods n
ON l.neighbourhood_id = n.neighbourhood_id
JOIN boroughs b
ON n.borough_id = b.borough_id
WHERE l.price IS NOT NULL
AND l.review_scores_rating IS NOT NULL
GROUP BY b.borough_name, n.neighbourhood_name
-- Require a good average rating and a sufficient number of listings
HAVING AVG(l.review_scores_rating) >= 4.7
AND COUNT(*) >= 20
ORDER BY avg_price ASC
LIMIT 10;


-- Compare each listing's price with the average for its area and room type
WITH price_comparison AS (
    SELECT
        listing_id,
        listing_name,
        neighbourhood_id,
        room_type,
        price,
        AVG(price) OVER (
            PARTITION BY neighbourhood_id, room_type
        ) AS avg_local_price
    FROM listings
    WHERE price IS NOT NULL
)
SELECT
    listing_id,
    listing_name,
    room_type,
    price,
    ROUND(avg_local_price, 2) AS avg_local_price,
    -- Calculate how many percent above the local average the price is
    ROUND(
        (price - avg_local_price) / NULLIF(avg_local_price, 0) * 100, 2
    ) AS price_difference_pct
FROM price_comparison
-- Find listings that are more than 50% above the average
WHERE price > avg_local_price * 1.5
ORDER BY price_difference_pct DESC
LIMIT 20;

-- Count the total listings for each host
WITH host_counts AS (
    SELECT host_id, COUNT(*) AS listing_count
    FROM listings
    GROUP BY host_id
)
SELECT
    -- Categorize hosts based on their number of listings
    CASE
        WHEN listing_count = 1 THEN 'Single-listing Host'
        WHEN listing_count <= 5 THEN 'Small Operator'
        ELSE 'Large Operator'
    END AS host_category,
    COUNT(*) AS total_hosts,
    SUM(listing_count) AS total_listings,
    -- Calculate the market share for each category
    ROUND(SUM(listing_count) * 100.0 /
        (SELECT COUNT(*) FROM listings), 2) AS market_share_pct
FROM host_counts
GROUP BY host_category
ORDER BY total_listings DESC;

-- Count listings for each host in every neighbourhood
WITH host_counts AS (
    SELECT
        neighbourhood_id,
        host_id,
        COUNT(*) AS total_listings
    FROM listings
    GROUP BY neighbourhood_id, host_id
),
ranked_hosts AS (
    -- Rank hosts within each neighbourhood
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY neighbourhood_id
            ORDER BY total_listings DESC, host_id
        ) AS host_rank
    FROM host_counts
)
-- Select the top three hosts in each neighbourhood
SELECT
    n.neighbourhood_name,
    h.host_name,
    r.total_listings,
    r.host_rank
FROM ranked_hosts r
JOIN neighbourhoods n
ON r.neighbourhood_id = n.neighbourhood_id
JOIN hosts h
ON r.host_id = h.host_id
WHERE r.host_rank <= 3
ORDER BY n.neighbourhood_name, r.host_rank;


-- Find listings that have no reviews
SELECT
    l.listing_id,
    l.listing_name,
    l.room_type,
    l.price
FROM listings l
LEFT JOIN reviews r
ON l.listing_id = r.listing_id
WHERE r.review_id IS NULL;

-- Check availability in July 2027 for each neighbourhood
EXPLAINw
SELECT
    b.borough_name,
    n.neighbourhood_name,
    COUNT(DISTINCT l.listing_id) AS total_listings,
    ROUND(AVG(c.available) * 100, 2) AS availability_pct
FROM calendar c
JOIN listings l
ON c.listing_id = l.listing_id
JOIN neighbourhoods n
ON l.neighbourhood_id = n.neighbourhood_id
JOIN boroughs b
ON n.borough_id = b.borough_id
WHERE c.date >= '2027-07-01'
AND c.date < '2027-08-01'
AND c.available IS NOT NULL
GROUP BY b.borough_name, n.neighbourhood_name
HAVING COUNT(DISTINCT l.listing_id) >= 20
ORDER BY availability_pct ASC;  