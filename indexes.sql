-- Database Indexing and Query Optimization

-- Improving date-based filtering and retrieval
-- of calendar availability records.
create index idx_calendar_date
ON calendar(date);

-- Improving date-based filtering and analysis
-- of historical customer reviews.
create index idx_review_date
ON reviews(review_date);