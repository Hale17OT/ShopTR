import { Request, Response } from 'express';
import { loginUser, registerUser } from '../services/authService';
import pool from '../db/connection';

export const login = async (req: Request, res: Response) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ error: 'Email and password are required' });
    }

    const result = await loginUser(email, password);
    res.json(result);
  } catch (error: any) {
    res.status(401).json({ error: error.message || 'Login failed' });
  }
};

export const register = async (req: Request, res: Response) => {
  try {
    const { email, password, first_name, last_name, company_id, role_id } = req.body;

    if (!email || !password || !first_name || !last_name || !company_id || !role_id) {
      return res.status(400).json({ error: 'All fields are required' });
    }

    // Check if company exists
    const companyCheck = await pool.query('SELECT id FROM companies WHERE id = $1', [company_id]);
    if (companyCheck.rows.length === 0) {
      return res.status(400).json({ error: 'Company not found' });
    }

    // Check if role exists
    const roleCheck = await pool.query('SELECT id FROM roles WHERE id = $1', [role_id]);
    if (roleCheck.rows.length === 0) {
      return res.status(400).json({ error: 'Role not found' });
    }

    const result = await registerUser(email, password, first_name, last_name, company_id, role_id);
    res.status(201).json(result);
  } catch (error: any) {
    if (error.code === '23505') {
      return res.status(400).json({ error: 'Email already exists' });
    }
    res.status(400).json({ error: error.message || 'Registration failed' });
  }
};

