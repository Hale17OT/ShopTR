import pool from './connection';
import bcrypt from 'bcryptjs';

async function seed() {
  try {
    // Create a test company
    const companyResult = await pool.query(
      'INSERT INTO companies (name) VALUES ($1) RETURNING id',
      ['Test Company']
    );
    const companyId = companyResult.rows[0].id;
    console.log(`Created company with ID: ${companyId}`);

    // Get role IDs
    const adminRole = await pool.query('SELECT id FROM roles WHERE name = $1', ['Admin']);
    const managerRole = await pool.query('SELECT id FROM roles WHERE name = $1', ['Manager']);
    const employeeRole = await pool.query('SELECT id FROM roles WHERE name = $1', ['Employee']);

    const adminRoleId = adminRole.rows[0].id;
    const managerRoleId = managerRole.rows[0].id;
    const employeeRoleId = employeeRole.rows[0].id;

    // Create test users
    const adminPassword = await bcrypt.hash('admin123', 10);
    const managerPassword = await bcrypt.hash('manager123', 10);
    const employeePassword = await bcrypt.hash('employee123', 10);

    await pool.query(
      'INSERT INTO users (email, password_hash, first_name, last_name, company_id, role_id) VALUES ($1, $2, $3, $4, $5, $6)',
      ['admin@test.com', adminPassword, 'Admin', 'User', companyId, adminRoleId]
    );

    await pool.query(
      'INSERT INTO users (email, password_hash, first_name, last_name, company_id, role_id) VALUES ($1, $2, $3, $4, $5, $6)',
      ['manager@test.com', managerPassword, 'Manager', 'User', companyId, managerRoleId]
    );

    await pool.query(
      'INSERT INTO users (email, password_hash, first_name, last_name, company_id, role_id) VALUES ($1, $2, $3, $4, $5, $6)',
      ['employee@test.com', employeePassword, 'Employee', 'User', companyId, employeeRoleId]
    );

    console.log('Created test users:');
    console.log('  Admin: admin@test.com / admin123');
    console.log('  Manager: manager@test.com / manager123');
    console.log('  Employee: employee@test.com / employee123');

    // Create test categories
    const cat1 = await pool.query(
      'INSERT INTO categories (company_id, name) VALUES ($1, $2) RETURNING id',
      [companyId, 'Electronics']
    );
    const cat2 = await pool.query(
      'INSERT INTO categories (company_id, name) VALUES ($1, $2) RETURNING id',
      [companyId, 'Clothing']
    );

    // Create test suppliers
    const sup1 = await pool.query(
      'INSERT INTO suppliers (company_id, name, contact_info) VALUES ($1, $2, $3) RETURNING id',
      [companyId, 'Supplier A', 'contact@suppliera.com']
    );
    const sup2 = await pool.query(
      'INSERT INTO suppliers (company_id, name, contact_info) VALUES ($1, $2, $3) RETURNING id',
      [companyId, 'Supplier B', 'contact@supplierb.com']
    );

    // Create test products
    await pool.query(
      `INSERT INTO products (company_id, category_id, supplier_id, sku, name, description, current_stock, reorder_point)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`,
      [companyId, cat1.rows[0].id, sup1.rows[0].id, 'ELEC001', 'Laptop', 'High-performance laptop', 50, 10]
    );

    await pool.query(
      `INSERT INTO products (company_id, category_id, supplier_id, sku, name, description, current_stock, reorder_point)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`,
      [companyId, cat1.rows[0].id, sup1.rows[0].id, 'ELEC002', 'Mouse', 'Wireless mouse', 5, 10]
    );

    await pool.query(
      `INSERT INTO products (company_id, category_id, supplier_id, sku, name, description, current_stock, reorder_point)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8)`,
      [companyId, cat2.rows[0].id, sup2.rows[0].id, 'CLOTH001', 'T-Shirt', 'Cotton t-shirt', 100, 20]
    );

    console.log('Created test data (categories, suppliers, products)');
    console.log('Seed completed successfully!');
    process.exit(0);
  } catch (error) {
    console.error('Seed failed:', error);
    process.exit(1);
  }
}

seed();

