
use airbnb_market;

-- Storing Berlin's administrative districts with unique names
create table boroughs (
    borough_id INT AUTO_INCREMENT PRIMARY KEY,
    borough_name VARCHAR(100) NOT NULL UNIQUE
);

-- Storing neighbourhoods and link them to their respective boroughs
CREATE TABLE neighbourhoods (
    neighbourhood_id INT AUTO_INCREMENT PRIMARY KEY,
    neighbourhood_name VARCHAR(100) NOT NULL,
    borough_id INT NOT NULL,
    FOREIGN KEY (borough_id) REFERENCES boroughs(borough_id),
    UNIQUE (borough_id, neighbourhood_name)
);

-- Store host information, performance metrics and verification status
CREATE TABLE hosts (
    host_id BIGINT PRIMARY KEY,
    host_name VARCHAR(255),
    host_since DATE,
    host_response_rate DECIMAL(5,2),
    host_acceptance_rate DECIMAL(5,2),
    host_is_superhost BOOLEAN,
    host_identity_verified BOOLEAN
);

-- Store property details, pricing, availability and review metrics
CREATE TABLE listings (
    listing_id BIGINT PRIMARY KEY,
    listing_name TEXT,
    host_id BIGINT NOT NULL,
    neighbourhood_id INT NOT NULL,
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    property_type VARCHAR(150),
    room_type VARCHAR(100),
    accommodates INT,
    bathrooms DECIMAL(4,1),
    bedrooms INT,
    beds INT,
    price DECIMAL(12,2),
    minimum_nights INT,
    maximum_nights INT,
    availability_365 INT,
    number_of_reviews INT,
    first_review DATE,
    last_review DATE,
    review_scores_rating DECIMAL(4,2),
    instant_bookable BOOLEAN,
    reviews_per_month DECIMAL(10,2),

    -- Link each listing to its host
    FOREIGN KEY (host_id)
        REFERENCES hosts(host_id),

    -- Link each listing to its geographical location
    FOREIGN KEY (neighbourhood_id)
        REFERENCES neighbourhoods(neighbourhood_id)
);

-- Store historical customer reviews associated with each listing
CREATE TABLE reviews (
    review_id BIGINT PRIMARY KEY,
    listing_id BIGINT NOT NULL,
    review_date DATE NOT NULL,
    reviewer_id BIGINT,
    reviewer_name VARCHAR(255),
    comments LONGTEXT,

    FOREIGN KEY (listing_id)
        REFERENCES listings(listing_id)
);

-- Store daily availability and stay restrictions for each listing
create table calendar (
    listing_id BIGINT NOT NULL,
    date DATE NOT NULL,
    available BOOLEAN,
    minimum_nights INT,
    maximum_nights INT,

    -- Prevent duplicate calendar records for the same listing and date
    primary key (listing_id, date),

    foreign key (listing_id)
        REFERENCES listings(listing_id)
);

-- Verify that all database tables have been created
SHOW TABLES;

-- Inspect sample records from each table after data insertion
select * from boroughs limit 5;
select * from neighbourhoods limit 5;
select * from hosts limit 5;
select * from listings limit 5;
select * from reviews limit 5;
select * from calendar limit 5;