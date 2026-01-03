import { Request, Response } from 'express';
import pool from '../db/connection';

export const restock = async (req: Request, res: Response) => {
  try {
    const { companyId } = req.params;
    const { product_id, quantity, note } = req.body;
    const userId = req.user?.userId;

    if (!product_id || !quantity || quantity <= 0) {
      return res.status(400).json({ error: 'Product ID and positive quantity are required' });
    }

    if (!userId) {
      return res.status(401).json({ error: 'Unauthorized' });
    }

    // Verify product belongs to company
    const productCheck = await pool.query(
      'SELECT id, current_stock FROM products WHERE id = $1 AND company_id = $2',
      [product_id, companyId]
    );

    if (productCheck.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }

    const currentStock = productCheck.rows[0].current_stock;
    const newStock = currentStock + quantity;

    // Update product stock
    await pool.query(
      'UPDATE products SET current_stock = $1, updated_at = CURRENT_TIMESTAMP WHERE id = $2',
      [newStock, product_id]
    );

    // Create inventory log
    const logResult = await pool.query(
      'INSERT INTO inventory_logs (product_id, user_id, type, quantity, note) VALUES ($1, $2, $3, $4, $5) RETURNING *',
      [product_id, userId, 'In', quantity, note || null]
    );

    res.status(201).json({
      message: 'Stock updated successfully',
      log: logResult.rows[0],
      new_stock: newStock
    });
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

export const stockOut = async (req: Request, res: Response) => {
  try {
    const { companyId } = req.params;
    const { product_id, quantity, note } = req.body;
    const userId = req.user?.userId;

    if (!product_id || !quantity || quantity <= 0) {
      return res.status(400).json({ error: 'Product ID and positive quantity are required' });
    }

    if (!userId) {
      return res.status(401).json({ error: 'Unauthorized' });
    }

    // Verify product belongs to company
    const productCheck = await pool.query(
      'SELECT id, current_stock FROM products WHERE id = $1 AND company_id = $2',
      [product_id, companyId]
    );

    if (productCheck.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }

    const currentStock = productCheck.rows[0].current_stock;

    if (currentStock < quantity) {
      return res.status(400).json({ error: 'Insufficient stock' });
    }

    const newStock = currentStock - quantity;

    // Update product stock
    await pool.query(
      'UPDATE products SET current_stock = $1, updated_at = CURRENT_TIMESTAMP WHERE id = $2',
      [newStock, product_id]
    );

    // Create inventory log
    const logResult = await pool.query(
      'INSERT INTO inventory_logs (product_id, user_id, type, quantity, note) VALUES ($1, $2, $3, $4, $5) RETURNING *',
      [product_id, userId, 'Out', quantity, note || null]
    );

    res.status(201).json({
      message: 'Stock updated successfully',
      log: logResult.rows[0],
      new_stock: newStock
    });
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

export const getInventoryLogs = async (req: Request, res: Response) => {
  try {
    const { companyId } = req.params;
    const limit = parseInt(req.query.limit as string) || 50;

    const result = await pool.query(
      `SELECT il.*, p.name as product_name, p.sku, u.first_name, u.last_name
       FROM inventory_logs il
       JOIN products p ON il.product_id = p.id
       JOIN users u ON il.user_id = u.id
       WHERE p.company_id = $1
       ORDER BY il.timestamp DESC
       LIMIT $2`,
      [companyId, limit]
    );

    res.json(result.rows);
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

export const getDashboard = async (req: Request, res: Response) => {
  try {
    const { companyId } = req.params;

    // Get low stock products
    const lowStockResult = await pool.query(
      `SELECT * FROM products 
       WHERE company_id = $1 AND current_stock <= reorder_point
       ORDER BY current_stock ASC
       LIMIT 10`,
      [companyId]
    );

    // Get recent activity
    const recentActivityResult = await pool.query(
      `SELECT il.*, p.name as product_name, p.sku, u.first_name, u.last_name
       FROM inventory_logs il
       JOIN products p ON il.product_id = p.id
       JOIN users u ON il.user_id = u.id
       WHERE p.company_id = $1
       ORDER BY il.timestamp DESC
       LIMIT 10`,
      [companyId]
    );

    // Get total products
    const totalProductsResult = await pool.query(
      'SELECT COUNT(*) as count FROM products WHERE company_id = $1',
      [companyId]
    );

    res.json({
      low_stock: lowStockResult.rows,
      recent_activity: recentActivityResult.rows,
      total_products: parseInt(totalProductsResult.rows[0].count)
    });
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

