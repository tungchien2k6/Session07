CREATE TABLE post (
    post_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT,
    tags TEXT[],
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_public BOOLEAN DEFAULT TRUE
);

CREATE TABLE post_like (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, post_id)
);

-- 2. TỐI ƯU SEARCH CONTENT

-- BEFORE INDEX
EXPLAIN ANALYZE
SELECT * 
FROM post 
WHERE is_public = TRUE 
  AND content ILIKE '%du lịch%';

-- Expression Index (LOWER)
CREATE INDEX idx_post_content_lower
ON post (LOWER(content));

-- AFTER INDEX (phải dùng LOWER giống index)
EXPLAIN ANALYZE
SELECT * 
FROM post 
WHERE is_public = TRUE 
  AND LOWER(content) LIKE '%du lịch%';

-- BEFORE
EXPLAIN ANALYZE
SELECT * 
FROM post 
WHERE tags @> ARRAY['travel'];

-- GIN INDEX
CREATE INDEX idx_post_tags_gin
ON post USING GIN (tags);

-- AFTER
EXPLAIN ANALYZE
SELECT * 
FROM post 
WHERE tags @> ARRAY['travel'];

-- 4. PARTIAL INDEX (BÀI PUBLIC GẦN ĐÂY)

CREATE INDEX idx_post_recent_public
ON post (created_at DESC)
WHERE is_public = TRUE;

-- TEST
EXPLAIN ANALYZE
SELECT * 
FROM post 
WHERE is_public = TRUE 
  AND created_at > NOW() - INTERVAL '7 days';

-- 5. COMPOSITE INDEX (USER + TIME)

CREATE INDEX idx_post_user_created
ON post (user_id, created_at DESC);

-- TEST (bài của bạn bè)
EXPLAIN ANALYZE
SELECT * 
FROM post 
WHERE user_id IN (1,2,3,4,5)
ORDER BY created_at DESC;

-- Trước index: Seq Scan (quét toàn bảng) → chậm
-- Sau index:
-- + content → Index Scan / Bitmap Index Scan
-- + tags → GIN Index Scan (rất nhanh với ARRAY)
-- + recent → dùng Partial Index (ít dữ liệu hơn → nhanh hơn)
-- + composite → tối ưu filter + sort cùng lúc
