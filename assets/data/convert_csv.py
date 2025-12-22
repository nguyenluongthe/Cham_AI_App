#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Convert datacham.csv to Supabase-compatible format
Chuyển đổi datacham.csv sang format tương thích với Supabase
"""

import csv

# Đọc file CSV gốc
input_file = 'datacham.csv'
output_file = 'datacham_supabase.csv'

with open(input_file, 'r', encoding='utf-8') as infile:
    reader = csv.reader(infile)
    
    # Bỏ qua header tiếng Việt
    next(reader)
    
    # Tạo file mới với header tiếng Anh
    with open(output_file, 'w', encoding='utf-8', newline='') as outfile:
        writer = csv.writer(outfile)        # Viết header mới (lowercase để match với PostgreSQL)
        # PostgreSQL tự động convert column names sang lowercase
        writer.writerow(['stt', 'filename', 'name', 'overview', 'history', 'latintext', 'englishtext'])
        
        # Copy tất cả data rows
        for row in reader:
            if row and row[0].strip():  # Bỏ qua dòng trống
                writer.writerow(row)

print(f"✅ Đã tạo file {output_file}")
print("📝 Bây giờ bạn có thể import file này vào Supabase Dashboard")
