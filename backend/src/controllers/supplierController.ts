import { Request, Response } from 'express';
import pool from '../db/connection';

export const getSuppliers = async (req: Request, res: Response) => {
  try {
    const { companyId } = req.params;
    const result = await pool.query(
      'SELECT * FROM suppliers WHERE company_id = $1 ORDER BY name',
      [companyId]
    );
    res.json(result.rows);
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

export const createSupplier = async (req: Request, res: Response) => {
  try {
    const { companyId } = req.params;
    const { name, contact_info } = req.body;

    if (!name) {
      return res.status(400).json({ error: 'Name is required' });
    }

    const result = await pool.query(
      'INSERT INTO suppliers (company_id, name, contact_info) VALUES ($1, $2, $3) RETURNING *',
      [companyId, name, contact_info || null]
    );
    res.status(201).json(result.rows[0]);
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

export const updateSupplier = async (req: Request, res: Response) => {
  try {
    const { companyId, id } = req.params;
    const { name, contact_info } = req.body;

    if (!name) {
      return res.status(400).json({ error: 'Name is required' });
    }

    const result = await pool.query(
      'UPDATE suppliers SET name = $1, contact_info = $2, updated_at = CURRENT_TIMESTAMP WHERE id = $3 AND company_id = $4 RETURNING *',
      [name, contact_info, id, companyId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Supplier not found' });
    }

    res.json(result.rows[0]);
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

export const deleteSupplier = async (req: Request, res: Response) => {
  try {
    const { companyId, id } = req.params;

    const result = await pool.query(
      'DELETE FROM suppliers WHERE id = $1 AND company_id = $2 RETURNING *',
      [id, companyId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Supplier not found' });
    }

    res.json({ message: 'Supplier deleted successfully' });
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

