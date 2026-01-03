import { Request, Response } from 'express';
import pool from '../db/connection';

export const getProducts = async (req: Request, res: Response) => {
  try {
    const { companyId } = req.params;
    const { search, categoryId } = req.query;
    
    let query = `SELECT p.*, c.name as category_name, s.name as supplier_name
       FROM products p
       LEFT JOIN categories c ON p.category_id = c.id
       LEFT JOIN suppliers s ON p.supplier_id = s.id
       WHERE p.company_id = $1`;
    
    const params: any[] = [companyId];
    let paramIndex = 2;
    
    // Add category filter if provided
    if (categoryId) {
      query += ` AND p.category_id = $${paramIndex}`;
      params.push(categoryId);
      paramIndex++;
    }
    
    // Add search filter if provided (search by name or barcode)
    if (search && typeof search === 'string') {
      query += ` AND (p.name ILIKE $${paramIndex} OR p.barcode ILIKE $${paramIndex})`;
      params.push(`%${search}%`);
      paramIndex++;
    }
    
    query += ` ORDER BY p.name`;
    
    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

export const getProduct = async (req: Request, res: Response) => {
  try {
    const { companyId, id } = req.params;
    const result = await pool.query(
      `SELECT p.*, c.name as category_name, s.name as supplier_name
       FROM products p
       LEFT JOIN categories c ON p.category_id = c.id
       LEFT JOIN suppliers s ON p.supplier_id = s.id
       WHERE p.id = $1 AND p.company_id = $2`,
      [id, companyId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }

    res.json(result.rows[0]);
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

export const createProduct = async (req: Request, res: Response) => {
  try {
    const { companyId } = req.params;
    const { sku, name, description, barcode, category_id, supplier_id, current_stock, reorder_point } = req.body;

    if (!sku || !name) {
      return res.status(400).json({ error: 'SKU and name are required' });
    }

    const result = await pool.query(
      `INSERT INTO products (company_id, sku, name, description, barcode, category_id, supplier_id, current_stock, reorder_point)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
       RETURNING *`,
      [companyId, sku, name, description || null, barcode || null, category_id || null, supplier_id || null, current_stock || 0, reorder_point || 0]
    );
    res.status(201).json(result.rows[0]);
  } catch (error: any) {
    if (error.code === '23505') {
      return res.status(400).json({ error: 'SKU already exists' });
    }
    res.status(500).json({ error: error.message });
  }
};

export const updateProduct = async (req: Request, res: Response) => {
  try {
    const { companyId, id } = req.params;
    const { sku, name, description, barcode, category_id, supplier_id, current_stock, reorder_point } = req.body;

    const result = await pool.query(
      `UPDATE products 
       SET sku = $1, name = $2, description = $3, barcode = $4, category_id = $5, supplier_id = $6, 
           current_stock = $7, reorder_point = $8, updated_at = CURRENT_TIMESTAMP
       WHERE id = $9 AND company_id = $10
       RETURNING *`,
      [sku, name, description, barcode || null, category_id, supplier_id, current_stock, reorder_point, id, companyId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }

    res.json(result.rows[0]);
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

export const deleteProduct = async (req: Request, res: Response) => {
  try {
    const { companyId, id } = req.params;

    const result = await pool.query(
      'DELETE FROM products WHERE id = $1 AND company_id = $2 RETURNING *',
      [id, companyId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }

    res.json({ message: 'Product deleted successfully' });
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

