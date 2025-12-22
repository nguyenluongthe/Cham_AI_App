-- Cham Translator App - Supabase SQL Setup Script
-- Copy toàn bộ script này và chạy trong SQL Editor của Supabase Dashboard

-- =====================================================
-- 1. TẠO BẢNG INSCRIPTIONS
-- =====================================================

CREATE TABLE IF NOT EXISTS inscriptions (
  stt TEXT PRIMARY KEY,
  filename TEXT NOT NULL,
  name TEXT NOT NULL,
  overview TEXT,
  history TEXT,
  latintext TEXT,  -- Changed to lowercase for consistency
  englishtext TEXT,  -- Changed to lowercase for consistency
  imageurl TEXT,  -- Changed to lowercase for consistency
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tạo index để tìm kiếm nhanh hơn
CREATE INDEX IF NOT EXISTS idx_inscriptions_name ON inscriptions(name);
CREATE INDEX IF NOT EXISTS idx_inscriptions_filename ON inscriptions(filename);  -- Changed index name
CREATE INDEX IF NOT EXISTS idx_inscriptions_created_at ON inscriptions(created_at);

-- Tạo function để tự động update updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Tạo trigger
DROP TRIGGER IF EXISTS update_inscriptions_updated_at ON inscriptions;
CREATE TRIGGER update_inscriptions_updated_at
  BEFORE UPDATE ON inscriptions
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- 2. CẤU HÌNH ROW LEVEL SECURITY (RLS)
-- =====================================================

-- Enable RLS
ALTER TABLE inscriptions ENABLE ROW LEVEL SECURITY;

-- Drop existing policies nếu có
DROP POLICY IF EXISTS "Allow public read access" ON inscriptions;
DROP POLICY IF EXISTS "Allow public insert" ON inscriptions;
DROP POLICY IF EXISTS "Allow public update" ON inscriptions;

-- Cho phép đọc công khai
CREATE POLICY "Allow public read access" ON inscriptions
  FOR SELECT USING (true);

-- Cho phép insert công khai (có thể giới hạn sau)
CREATE POLICY "Allow public insert" ON inscriptions
  FOR INSERT WITH CHECK (true);

-- Cho phép update công khai (có thể giới hạn sau)
CREATE POLICY "Allow public update" ON inscriptions
  FOR UPDATE USING (true);

-- =====================================================
-- 3. CẤU HÌNH STORAGE BUCKET
-- =====================================================

-- Tạo bucket cho ảnh (chạy qua SQL)
INSERT INTO storage.buckets (id, name, public)
VALUES ('inscription-images', 'inscription-images', true)
ON CONFLICT (id) DO NOTHING;

-- Storage policies cho bucket
DROP POLICY IF EXISTS "Public Access" ON storage.objects;
DROP POLICY IF EXISTS "Public Upload" ON storage.objects;
DROP POLICY IF EXISTS "Public Delete" ON storage.objects;

-- Cho phép đọc công khai
CREATE POLICY "Public Access"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'inscription-images');

-- Cho phép upload công khai
CREATE POLICY "Public Upload"
ON storage.objects FOR INSERT
TO public
WITH CHECK (bucket_id = 'inscription-images');

-- Cho phép xóa (nếu cần)
CREATE POLICY "Public Delete"
ON storage.objects FOR DELETE
TO public
USING (bucket_id = 'inscription-images');

-- =====================================================
-- 4. TẠO FUNCTION TÌM KIẾM
-- =====================================================

-- Function để tìm kiếm full-text (tiếng Việt)
CREATE OR REPLACE FUNCTION search_inscriptions(search_query TEXT)
RETURNS TABLE (
  stt TEXT,
  filename TEXT,
  name TEXT,
  overview TEXT,
  history TEXT,
  latintext TEXT,
  englishtext TEXT,
  imageurl TEXT,
  created_at TIMESTAMP WITH TIME ZONE,
  updated_at TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
  RETURN QUERY
  SELECT i.*
  FROM inscriptions i
  WHERE 
    i.name ILIKE '%' || search_query || '%' OR
    i.overview ILIKE '%' || search_query || '%' OR
    i.history ILIKE '%' || search_query || '%' OR
    i.filename ILIKE '%' || search_query || '%'
  ORDER BY i.stt;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- 5. INSERT DỮ LIỆU MẪU (Optional - để test)
-- =====================================================

-- Uncomment để insert dữ liệu test
/*
INSERT INTO inscriptions (stt, fileName, name, overview, history, latinText, englishText)
VALUES 
  ('C0001', 'test_001', 'Bia Chăm Test 1', 'Đây là bia test 1', 'Lịch sử bia 1', 'Latin text 1', 'English text 1'),
  ('C0002', 'test_002', 'Bia Chăm Test 2', 'Đây là bia test 2', 'Lịch sử bia 2', 'Latin text 2', 'English text 2')
ON CONFLICT (stt) DO NOTHING;
*/

-- =====================================================
-- 6. VERIFY SETUP
-- =====================================================

-- Kiểm tra bảng đã tạo
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' AND table_name = 'inscriptions';

-- Kiểm tra policies
SELECT * FROM pg_policies WHERE tablename = 'inscriptions';

-- Kiểm tra storage bucket
SELECT * FROM storage.buckets WHERE id = 'inscription-images';

-- =====================================================
-- HOÀN TẤT!
-- =====================================================
-- Sau khi chạy script này:
-- 1. Vào Table Editor để import CSV data
-- 2. Hoặc dùng app để upload dữ liệu
-- 3. Test upload ảnh từ app
