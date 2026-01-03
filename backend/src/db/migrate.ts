import fs from 'fs';
import path from 'path';
import pool from './connection';

async function migrate() {
  try {
    const schemaPath = path.join(__dirname, 'schema.sql');
    const schema = fs.readFileSync(schemaPath, 'utf8');
    
    await pool.query(schema);
    console.log('Database schema created successfully');
    
    // Insert default roles
    const roles = [
      {
        name: 'Admin',
        permissions: {
          users: ['create', 'read', 'update', 'delete'],
          companies: ['create', 'read', 'update', 'delete'],
          roles: ['create', 'read', 'update', 'delete'],
          categories: ['create', 'read', 'update', 'delete'],
          products: ['create', 'read', 'update', 'delete'],
          suppliers: ['create', 'read', 'update', 'delete'],
          inventory: ['create', 'read', 'update', 'delete']
        }
      },
      {
        name: 'Manager',
        permissions: {
          users: [],
          companies: [],
          roles: [],
          categories: ['create', 'read', 'update', 'delete'],
          products: ['create', 'read', 'update', 'delete'],
          suppliers: ['create', 'read', 'update', 'delete'],
          inventory: ['create', 'read', 'update']
        }
      },
      {
        name: 'Employee',
        permissions: {
          users: [],
          companies: [],
          roles: [],
          categories: ['read'],
          products: ['read'],
          suppliers: ['read'],
          inventory: ['read', 'create']
        }
      }
    ];

    for (const role of roles) {
      await pool.query(
        'INSERT INTO roles (name, permissions) VALUES ($1, $2) ON CONFLICT (name) DO NOTHING',
        [role.name, JSON.stringify(role.permissions)]
      );
    }
    
    console.log('Default roles inserted');
    process.exit(0);
  } catch (error) {
    console.error('Migration failed:', error);
    process.exit(1);
  }
}

migrate();

