-- Creating the project database with UTF-8 support for multilingual data
CREATE DATABASE if NOT EXISTS airbnb_market
    DEFAULT CHARACTER SET = 'utf8mb4'
    collate = 'utf8mb4_unicode_ci';
Use airbnb_market;

-- Creating a staging table for Berlin's geographical data
CREATE TABLE stg_neighbourhoods (
    neighbourhood_group VARCHAR(100),
    neighbourhood VARCHAR(150)
);

-- Importing neighbourhood data from the original CSV file
LOAD DATA LOCAL INFILE 'c:\\Users\\Lenovo\\OneDrive\\Desktop\\Air_bnb_Data\\neighbourhoods.csv'
INTO TABLE stg_neighbourhoods
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Previewing the imported records
SELECT * FROM stg_neighbourhoods limit 10;

-- Counting total records, unique districts and neighbourhood names
select count(*) as total_records,
    count(distinct neighbourhood_group) as total_districts,
    count(distinct neighbourhood) as total_neighbourhoods
 from stg_neighbourhoods;

-- Checking for duplicate district and neighbourhood combinations
 SELECT
    neighbourhood_group,
    neighbourhood,
    COUNT(*) AS frequency
FROM stg_neighbourhoods
GROUP BY neighbourhood_group, neighbourhood
HAVING COUNT(*) > 1;

-- Comparing total records with unique geographical combinations
SELECT COUNT(*) AS total_records,
       COUNT(DISTINCT neighbourhood_group, neighbourhood)
       AS unique_records
FROM stg_neighbourhoods;

-- Extracting unique district names while excluding missing and empty values
SELECT DISTINCT neighbourhood_group
FROM stg_neighbourhoods
WHERE neighbourhood_group IS NOT NULL
AND TRIM(neighbourhood_group) <> ''
ORDER BY neighbourhood_group;


-- Creating a staging table for daily listing availability
-- Dates and stay restrictions are initially stored as text for cleaning
CREATE TABLE stg_calendar (
    listing_id BIGINT,
    date VARCHAR(20),
    available CHAR(1),
    minimum_nights VARCHAR(20),
    maximum_nights VARCHAR(20)
);

-- Importing the complete calendar dataset
LOAD DATA LOCAL INFILE
'C:\\Users\\Lenovo\\OneDrive\\Desktop\\Air_bnb_Data\\calendar.csv'
INTO TABLE airbnb_market.stg_calendar
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Verifying the number of imported calendar records
SELECT COUNT(*) AS total_records
FROM airbnb_market.stg_calendar;

SELECT * FROM airbnb_market.stg_calendar
LIMIT 5;


USE airbnb_market;

-- Creating a staging table containing the required listing attributes
-- Most numerical and date attributes are stored as text before transformation
CREATE TABLE stg_listings (
    listing_id BIGINT,
    listing_name TEXT,
    host_id BIGINT,
    host_name VARCHAR(255),
    host_since VARCHAR(20),
    host_response_rate VARCHAR(20),
    host_acceptance_rate VARCHAR(20),
    host_is_superhost VARCHAR(10),
    host_identity_verified VARCHAR(10),
    neighbourhood VARCHAR(150),
    neighbourhood_group VARCHAR(100),
    latitude VARCHAR(30),
    longitude VARCHAR(30),
    property_type VARCHAR(150),
    room_type VARCHAR(100),
    accommodates VARCHAR(20),
    bathrooms VARCHAR(20),
    bedrooms VARCHAR(20),
    beds VARCHAR(20),
    price VARCHAR(50),
    minimum_nights VARCHAR(20),
    maximum_nights VARCHAR(20),
    availability_365 VARCHAR(20),
    number_of_reviews VARCHAR(20),
    first_review VARCHAR(20),
    last_review VARCHAR(20),
    review_scores_rating VARCHAR(20),
    instant_bookable VARCHAR(10),
    reviews_per_month VARCHAR(20)
);

-- Importing only the required attributes from the listings dataset.
-- SQL reads CSV fields according to their position in the file.
-- Unnecessary fields are assigned to @dummy variables instead of
-- being stored in the staging table.

LOAD DATA LOCAL INFILE
'C:\\Users\\Lenovo\\OneDrive\\Desktop\\Air_bnb_Data\\listings.csv'
INTO TABLE stg_listings
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    listing_id,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    listing_name,
    @dummy,
    @dummy,
    @dummy,
    host_id,
    @dummy,
    @dummy,
    @dummy,
    host_name,
    host_since,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    host_response_rate,
    host_acceptance_rate,
    host_is_superhost,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    host_identity_verified,
    @dummy,
    neighbourhood,
    neighbourhood_group,
    latitude,
    longitude,
    property_type,
    room_type,
    accommodates,
    bathrooms,
    @dummy,
    bedrooms,
    beds,
    @dummy,
    price,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    minimum_nights,
    maximum_nights,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    availability_365,
    @dummy,
    number_of_reviews,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    first_review,
    last_review,
    review_scores_rating,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    instant_bookable,
    @dummy,
    @dummy,
    @dummy,
    @dummy,
    reviews_per_month
);

-- Checking for warnings generated during data import
SHOW WARNINGS LIMIT 10;

-- Creating a staging table for historical customer reviews
CREATE TABLE stg_reviews (
    listing_id BIGINT,
    review_id BIGINT,
    review_date VARCHAR(20),
    reviewer_id BIGINT,
    reviewer_name VARCHAR(255),
    comments LONGTEXT
);

-- Importing review records, including customer feedback
LOAD DATA LOCAL INFILE
'C:\\Users\\Lenovo\\OneDrive\\Desktop\\Air_bnb_Data\\reviews.csv'
INTO TABLE stg_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SHOW WARNINGS LIMIT 10;

-- Verifying the total number of imported listings and reviews
SELECT COUNT(*) AS total_listings
FROM stg_listings;

SELECT COUNT(*) AS total_reviews
FROM stg_reviews;

-- Inspecting sample records before data transformation
SELECT * FROM stg_listings LIMIT 5;

SELECT * FROM stg_reviews LIMIT 5;