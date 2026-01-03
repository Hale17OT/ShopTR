import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import pool from '../db/connection';
import { User, JwtPayload } from '../types';

export const hashPassword = async (password: string): Promise<string> => {
  return bcrypt.hash(password, 10);
};

export const comparePassword = async (password: string, hash: string): Promise<boolean> => {
  return bcrypt.compare(password, hash);
};

export const generateToken = (payload: JwtPayload): string => {
  // Token expires in 3 months (90 days)
  return jwt.sign(payload, process.env.JWT_SECRET || 'secret', { expiresIn: '90d' });
};

export const loginUser = async (email: string, password: string) => {
  const result = await pool.query(
    `SELECT u.*, r.name as role_name, r.permissions 
     FROM users u 
     JOIN roles r ON u.role_id = r.id 
     WHERE u.email = $1`,
    [email]
  );

  if (result.rows.length === 0) {
    throw new Error('Invalid credentials');
  }

  const user = result.rows[0];
  const isValid = await comparePassword(password, user.password_hash);

  if (!isValid) {
    throw new Error('Invalid credentials');
  }

  const token = generateToken({
    userId: user.id,
    companyId: user.company_id,
    roleId: user.role_id,
    email: user.email
  });

  return {
    token,
    user: {
      id: user.id,
      company_id: user.company_id,
      role_id: user.role_id,
      role_name: user.role_name,
      email: user.email,
      first_name: user.first_name,
      last_name: user.last_name,
      permissions: user.permissions
    }
  };
};

export const registerUser = async (
  email: string,
  password: string,
  firstName: string,
  lastName: string,
  companyId: number,
  roleId: number
) => {
  const hashedPassword = await hashPassword(password);

  const result = await pool.query(
    `INSERT INTO users (email, password_hash, first_name, last_name, company_id, role_id)
     VALUES ($1, $2, $3, $4, $5, $6)
     RETURNING id, company_id, role_id, email, first_name, last_name`,
    [email, hashedPassword, firstName, lastName, companyId, roleId]
  );

  const user = result.rows[0];
  const roleResult = await pool.query('SELECT name, permissions FROM roles WHERE id = $1', [roleId]);
  const role = roleResult.rows[0];

  const token = generateToken({
    userId: user.id,
    companyId: user.company_id,
    roleId: user.role_id,
    email: user.email
  });

  return {
    token,
    user: {
      ...user,
      role_name: role.name,
      permissions: role.permissions
    }
  };
};

