CREATE TABLE book (
	book_id SERIAL PRIMARY KEY,
	title VARCHAR(225),
	author VARCHAR(100),
	genre VARCHAR(50),
	price DECIMAL(10,2),
	description TEXT,
	created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- Bật extension cho tìm kiếm gần đúng
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- 1. B-tree cho genre (lọc chính xác)
CREATE INDEX idx_book_genre ON book(genre);

-- 2. GIN + trigram cho author (ILIKE '%...%')
CREATE INDEX idx_book_author_trgm 
ON book USING GIN (author gin_trgm_ops);

-- 3. Full-text search cho title + description
CREATE INDEX idx_book_fulltext 
ON book USING GIN (
    to_tsvector('english', title || ' ' || description)
);

EXPLAIN ANALYZE
SELECT * FROM book WHERE genre = 'Fantasy';

EXPLAIN ANALYZE
SELECT * FROM book WHERE author ILIKE '%Rowling%';

EXPLAIN ANALYZE
SELECT *
FROM book
WHERE to_tsvector('english', title || ' ' || description)
      @@ to_tsquery('english', 'magic & school');

CLUSTER book USING idx_book_genre;

EXPLAIN ANALYZE
SELECT * FROM book WHERE genre = 'Fantasy';