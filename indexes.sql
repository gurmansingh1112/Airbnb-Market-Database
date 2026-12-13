-- Date ke basis par calendar data search karna efficient banana hai
CREATE INDEX idx_calendar_date
ON calendar(date);

-- Review date ke basis par filtering efficient banani hai
CREATE INDEX idx_review_date
ON reviews(review_date);