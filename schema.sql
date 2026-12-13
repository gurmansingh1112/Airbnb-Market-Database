use airbnb_market;

create table boroughs (
    borough_id INT AUTO_INCREMENT PRIMARY KEY,
    borough_name VARCHAR(100) NOT NULL UNIQUE
);

Create table neighbourhoods(
    neighbourhood_id int AUTO_INCREMENT PRIMARY KEY,
    neighbourhood_name varchar(100) not null,
    borough_id int not null,
    foreign key(borough_id) REFERENCES boroughs(borough_id),
    unique(borough_id, neighbourhood_name)
)

CREATE TABLE hosts (
    host_id BIGINT PRIMARY KEY,
    host_name VARCHAR(255),
    host_since DATE,
    host_response_rate DECIMAL(5,2),
    host_acceptance_rate DECIMAL(5,2),
    host_is_superhost BOOLEAN,
    host_identity_verified BOOLEAN
);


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

    FOREIGN KEY (host_id)
        REFERENCES hosts(host_id),

    FOREIGN KEY (neighbourhood_id)
        REFERENCES neighbourhoods(neighbourhood_id)
);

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

CREATE TABLE calendar (
    listing_id BIGINT NOT NULL,
    date DATE NOT NULL,
    available BOOLEAN,
    minimum_nights INT,
    maximum_nights INT,

    PRIMARY KEY (listing_id, date),

    FOREIGN KEY (listing_id)
        REFERENCES listings(listing_id)
);

SHOW TABLES;

select * from boroughs limit 5;
select * from neighbourhoods limit 5;
select * from hosts limit 5;
select * from listings limit 5;
select * from reviews limit 5;
select * from calendar limit 5;