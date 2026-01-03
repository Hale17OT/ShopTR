-- Migration script to add barcode column to existing products table
-- Run this if you have an existing database without the barcode column

ALTER TABLE products 
ADD COLUMN IF NOT EXISTS barcode VARCHAR(255);


