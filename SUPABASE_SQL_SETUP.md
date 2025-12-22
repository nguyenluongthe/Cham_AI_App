# Script SQL để tạo database schema trong Supabase

## 1. Tạo bảng inscriptions

```sql
-- Tạo bảng inscriptions
CREATE TABLE IF NOT EXISTS public.inscriptions (
  stt TEXT PRIMARY KEY,
  fileName TEXT NOT NULL,
  name TEXT NOT NULL,
  overview TEXT DEFAULT '',
  history TEXT DEFAULT '',
  latinText TEXT DEFAULT '',
  englishText TEXT DEFAULT '',
  imageUrl TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Tạo index để tìm kiếm nhanh hơn
CREATE INDEX IF NOT EXISTS idx_inscriptions_name ON public.inscriptions(name);
CREATE INDEX IF NOT EXISTS idx_inscriptions_fileName ON public.inscriptions(fileName);
CREATE INDEX IF NOT EXISTS idx_inscriptions_created_at ON public.inscriptions(created_at DESC);

-- Enable Row Level Security (RLS)
ALTER TABLE public.inscriptions ENABLE ROW LEVEL SECURITY;

-- Xóa các policy cũ nếu có
DROP POLICY IF EXISTS "Allow public read access" ON public.inscriptions;
DROP POLICY IF EXISTS "Allow public insert" ON public.inscriptions;
DROP POLICY IF EXISTS "Allow public update" ON public.inscriptions;

-- Tạo policy cho phép đọc công khai
CREATE POLICY "Allow public read access"
ON public.inscriptions
FOR SELECT
TO public
USING (true);

-- Tạo policy cho phép insert công khai
CREATE POLICY "Allow public insert"
ON public.inscriptions
FOR INSERT
TO public
WITH CHECK (true);

-- Tạo policy cho phép update công khai
CREATE POLICY "Allow public update"
ON public.inscriptions
FOR UPDATE
TO public
USING (true)
WITH CHECK (true);

-- Tạo function để tự động cập nhật updated_at
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = timezone('utc'::text, now());
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Tạo trigger để tự động cập nhật updated_at
DROP TRIGGER IF EXISTS set_updated_at ON public.inscriptions;
CREATE TRIGGER set_updated_at
  BEFORE UPDATE ON public.inscriptions
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

-- Kiểm tra bảng đã tạo thành công
SELECT COUNT(*) as total_records FROM public.inscriptions;
```

## 2. Cấu hình Storage Bucket

### Tạo bucket qua SQL (tùy chọn):

```sql
-- Tạo bucket inscription-images nếu chưa có
INSERT INTO storage.buckets (id, name, public)
VALUES ('inscription-images', 'inscription-images', true)
ON CONFLICT (id) DO NOTHING;
```

### Hoặc tạo thủ công qua Dashboard:

1. Vào **Storage** trong Supabase Dashboard
2. Click **Create a new bucket**
3. Tên: `inscription-images`
4. Chọn **Public bucket**
5. Click **Create bucket**

## 3. Cấu hình Storage Policies

```sql
-- Xóa policies cũ nếu có
DROP POLICY IF EXISTS "Public Access" ON storage.objects;
DROP POLICY IF EXISTS "Public Upload" ON storage.objects;
DROP POLICY IF EXISTS "Public Update" ON storage.objects;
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

-- Cho phép update công khai (nếu cần)
CREATE POLICY "Public Update"
ON storage.objects FOR UPDATE
TO public
USING (bucket_id = 'inscription-images')
WITH CHECK (bucket_id = 'inscription-images');

-- Cho phép xóa công khai (nếu cần)
CREATE POLICY "Public Delete"
ON storage.objects FOR DELETE
TO public
USING (bucket_id = 'inscription-images');
```

## 4. Insert dữ liệu mẫu (test)

```sql
-- Insert một record mẫu để test
INSERT INTO public.inscriptions (stt, fileName, name, overview, history, latinText, englishText)
VALUES (
  'C0001',
  'test-image',
  'Bia Chăm Test',
  'Đây là bia Chăm test để kiểm tra hệ thống',
  'Lịch sử của bia Chăm test',
  'Latin text sample',
  'English text sample'
)
ON CONFLICT (stt) DO NOTHING;

-- Kiểm tra dữ liệu
SELECT * FROM public.inscriptions LIMIT 5;
```

## 5. Kiểm tra permissions

```sql
-- Kiểm tra RLS có enabled không
SELECT tablename, rowsecurity
FROM pg_tables
WHERE schemaname = 'public' AND tablename = 'inscriptions';

-- Kiểm tra các policies
SELECT * FROM pg_policies WHERE tablename = 'inscriptions';

-- Kiểm tra storage buckets
SELECT * FROM storage.buckets WHERE id = 'inscription-images';

-- Kiểm tra storage policies
SELECT * FROM pg_policies WHERE tablename = 'objects' AND schemaname = 'storage';
```

## Hướng dẫn thực hiện:

1. **Mở Supabase Dashboard**
2. **Vào SQL Editor** (biểu tượng database ở menu trái)
3. **Copy toàn bộ Section 1** và chạy (Run)
4. **Tạo Storage Bucket** theo Section 2
5. **Copy và chạy Section 3** để cấu hình storage policies
6. **Chạy Section 4** để insert dữ liệu test
7. **Chạy Section 5** để kiểm tra

## Lưu ý:

- Nếu gặp lỗi "permission denied", chạy lại với user có quyền admin
- Sau khi setup xong, bạn có thể import full dữ liệu từ CSV
