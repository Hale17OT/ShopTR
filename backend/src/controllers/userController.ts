import { Request, Response } from 'express';
import pool from '../db/connection';
import { registerUser } from '../services/authService';

export const getUsers = async (req: Request, res: Response) => {
  try {
    const { companyId } = req.params;
    const result = await pool.query(
      `SELECT u.id, u.email, u.first_name, u.last_name, u.company_id, u.role_id, r.name as role_name
       FROM users u
       JOIN roles r ON u.role_id = r.id
       WHERE u.company_id = $1
       ORDER BY u.last_name, u.first_name`,
      [companyId]
    );
    res.json(result.rows);
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

export const createUser = async (req: Request, res: Response) => {
  try {
    const { companyId } = req.params;
    const { email, password, first_name, last_name, role_id } = req.body;

    if (!email || !password || !first_name || !last_name || !role_id) {
      return res.status(400).json({ error: 'All fields are required' });
    }

    const result = await registerUser(email, password, first_name, last_name, parseInt(companyId), role_id);
    res.status(201).json(result.user);
  } catch (error: any) {
    if (error.code === '23505') {
      return res.status(400).json({ error: 'Email already exists' });
    }
    res.status(500).json({ error: error.message });
  }
};

export const updateUser = async (req: Request, res: Response) => {
  try {
    const { companyId, id } = req.params;
    const { first_name, last_name, role_id } = req.body;

    const result = await pool.query(
      `UPDATE users 
       SET first_name = $1, last_name = $2, role_id = $3, updated_at = CURRENT_TIMESTAMP
       WHERE id = $4 AND company_id = $5
       RETURNING id, email, first_name, last_name, company_id, role_id`,
      [first_name, last_name, role_id, id, companyId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json(result.rows[0]);
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

export const deleteUser = async (req: Request, res: Response) => {
  try {
    const { companyId, id } = req.params;

    const result = await pool.query(
      'DELETE FROM users WHERE id = $1 AND company_id = $2 RETURNING *',
      [id, companyId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json({ message: 'User deleted successfully' });
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
};

