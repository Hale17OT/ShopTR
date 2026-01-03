import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import pool from '../db/connection';
import { JwtPayload } from '../types';

declare global {
  namespace Express {
    interface Request {
      user?: JwtPayload;
    }
  }
}

export const authenticate = async (req: Request, res: Response, next: NextFunction) => {
  try {
    const token = req.headers.authorization?.split(' ')[1];
    
    if (!token) {
      return res.status(401).json({ error: 'No token provided' });
    }

    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'secret') as JwtPayload;
    
    // Verify user still exists
    const result = await pool.query(
      'SELECT id, company_id, role_id, email FROM users WHERE id = $1',
      [decoded.userId]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({ error: 'User not found' });
    }

    req.user = {
      userId: result.rows[0].id,
      companyId: result.rows[0].company_id,
      roleId: result.rows[0].role_id,
      email: result.rows[0].email
    };

    next();
  } catch (error) {
    return res.status(401).json({ error: 'Invalid token' });
  }
};

export const requireRole = (allowedRoles: string[]) => {
  return async (req: Request, res: Response, next: NextFunction) => {
    if (!req.user) {
      return res.status(401).json({ error: 'Unauthorized' });
    }

    const roleResult = await pool.query('SELECT name FROM roles WHERE id = $1', [req.user.roleId]);
    
    if (roleResult.rows.length === 0) {
      return res.status(403).json({ error: 'Role not found' });
    }

    const userRole = roleResult.rows[0].name;

    if (!allowedRoles.includes(userRole)) {
      return res.status(403).json({ error: 'Insufficient permissions' });
    }

    next();
  };
};

export const requirePermission = (resource: string, action: string) => {
  return async (req: Request, res: Response, next: NextFunction) => {
    if (!req.user) {
      return res.status(401).json({ error: 'Unauthorized' });
    }

    const roleResult = await pool.query('SELECT permissions FROM roles WHERE id = $1', [req.user.roleId]);
    
    if (roleResult.rows.length === 0) {
      return res.status(403).json({ error: 'Role not found' });
    }

    const permissions = roleResult.rows[0].permissions;
    const resourcePermissions = permissions[resource] || [];

    if (!resourcePermissions.includes(action)) {
      return res.status(403).json({ error: 'Insufficient permissions' });
    }

    next();
  };
};

