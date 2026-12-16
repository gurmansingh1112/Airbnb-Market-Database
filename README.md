Berlin Airbnb Market Database

Project Overview:

A relational database project designed to analyse Berlin's short-term rental market using real-world Airbnb data. The project transforms raw CSV datasets into a structured relational database and uses SQL to generate business insights into pricing, host competition, geographical distribution and seasonal availability.

Technologies Used:

- MariaDB
- SQL
- Visual Studio Code
- PowerShell
- dbdiagram.io
- Git and GitHub

Dataset

Source: [Inside Airbnb](https://insideairbnb.com/get-the-data/)

Database Architecture

The relational database consists of six interconnected tables:

- `boroughs` — Berlin's administrative districts.
- `neighbourhoods` — Neighbourhoods within each borough.
- `hosts` — Host information and verification status.
- `listings` — Property details, prices and ratings.
- `reviews` — Customer reviews.
- `calendar` — Daily listing availability and stay restrictions.

Entity Relationship Diagram

![Database ER Diagram](ERD.png)

Data Cleaning and Transformation

- Imported raw CSV files in staging tables.
- Identtified missing values and duplicate review IDs.
- Removed unpopulated attributes in the final schema.
- Converted prices, dates and Boolean values into appropriate datatypes.
- Established relationships using priamry and foreign keys.
- Transferred cleaned records into the relational database.

Business Analysis

The project explore the following business questions:

- Geographical concentration of Airbnb listings.
- Average prices across neighbourhoods and room types.
- Market concentration among hosts.
- Relationship between Superhost status, pricing and ratings.
- Customer ratings across different price categories.
- Seasonal availability and historical review patterns.
- Listing price competitiveness within local markets.
- Host segmentation and market share.
- Leading hosts within each neighbourhood.
- Listings without customer reviews.
- Availability across neighbourhoods.

Key Findings

- Single-listing hosts account for 53.57% of all listings.
- Large operators account for 23.70% of listings.
- Superhost listings have an average rating of 4.87, compared with 4.72 for the other host category.
- Higher-priced listings do not necessarily receive substantially higher ratings.
- Historical review activity is generally higher during summer months.
- Pricing varies considerably across neighbourhoods and property categories.

SQL Concepts Demonstrated

- CRUD operations
- Primary and foreign keys
- Database normalization
- INNER JOIN and LEFT JOIN
- Aggregate functions
- CASE expressions
- Common Table Expressions
- Window functions
- Indexing and query execution plans

Installation and Setup

1. Install MariaDB and a compatible SQL client.
2. Clone this repository.
3. Download the corresponding Berlin datasets from Inside Airbnb.
4. Update the local CSV file paths in the import script.
5. Execute the schema and staging scripts.
6. Execute the insertion and validation scripts.
7. Execute the indexing and analysis scripts.
8. Use the CRUD script to demonstrate database operations.

Limitations

The complete calendar and review datasets exceed GitHub's individual file size limit. Smaller sample files are therefore included for demonstration purposes. Full datasets are required to reproduce the original analytical results.

Calendar availability does not directly represent confirmed bookings or occupancy. Review activity is used as an indirect indicator of customer activity rather than actual booking volume.

Future Improvements

- Expand the database to include additional cities.
- Develop an interactive business intelligence dashboard.
- Automate data ingestion and transformation.
- Analyse market changes across multiple dataset snapshots.


Author

Gurman Singh

BSc Data Science, AI and Digital Business  
GISMA University of Applied Sciences, Berlin
