# Multi-Tenant Inventory Management App

A complete, production-ready, cross-platform mobile application for multi-company inventory management built with Flutter and Express.js.

## Tech Stack

- **Frontend**: Flutter (Dart) with Riverpod for state management
- **Backend**: Express.js with TypeScript
- **Database**: PostgreSQL

## Features

- ✅ Multi-tenant architecture with company-based data isolation
- ✅ Role-based access control (Admin, Manager, Employee)
- ✅ JWT authentication
- ✅ Complete CRUD operations for products, categories, suppliers
- ✅ Inventory tracking with immutable logs
- ✅ Low stock alerts
- ✅ Dark/Light theme support
- ✅ Modern, responsive UI

## Project Structure

```
.
├── backend/          # Express.js API server
│   ├── src/
│   │   ├── controllers/
│   │   ├── db/
│   │   ├── middleware/
│   │   ├── routes/
│   │   ├── services/
│   │   └── types/
│   └── package.json
├── mobile/           # Flutter mobile app
│   ├── lib/
│   │   ├── models/
│   │   ├── providers/
│   │   ├── screens/
│   │   ├── services/
│   │   ├── theme/
│   │   └── widgets/
│   └── pubspec.yaml
└── README.md
```

## Setup Instructions

### Prerequisites

- Node.js (v18 or higher)
- PostgreSQL (v12 or higher)
- Flutter SDK (v3.0 or higher)
- Dart SDK (included with Flutter)

### Backend Setup

1. Navigate to the backend directory:
```bash
cd backend
```

2. Install dependencies:
```bash
npm install
```

3. Create a `.env` file in the backend directory:
```env
PORT=3000
DATABASE_URL=postgresql://user:password@localhost:5432/inventory_db
JWT_SECRET=your-super-secret-jwt-key-change-in-production
NODE_ENV=development
```

4. Create the PostgreSQL database:
```bash
createdb inventory_db
```

5. Run the database migration:
```bash
npm run migrate
```

This will create all tables and insert default roles (Admin, Manager, Employee).

6. (Optional) Seed test data:
```bash
npm run seed
```

This creates a test company with sample users, categories, suppliers, and products:
- Admin: admin@test.com / admin123
- Manager: manager@test.com / manager123
- Employee: employee@test.com / employee123

7. Start the development server:
```bash
npm run dev
```

The API will be available at `http://localhost:3000`

### Mobile App Setup

1. Navigate to the mobile directory:
```bash
cd mobile
```

2. Install Flutter dependencies:
```bash
flutter pub get
```

3. Update the API base URL in `lib/services/api_service.dart`:
   - For Android emulator: Use `http://10.0.2.2:3000/api`
   - For iOS simulator: Use `http://localhost:3000/api`
   - For physical device: Use your computer's IP address (e.g., `http://192.168.1.XXX:3000/api`)

4. Run the app:
```bash
flutter run
```

## Database Schema

### Core Tables

- **companies**: Top-level entity for multi-tenancy
- **roles**: Defines access levels with JSON permissions
- **users**: Employee information with company and role associations
- **suppliers**: Company-specific suppliers
- **categories**: Product categorization per company
- **products**: Core inventory items with stock tracking
- **inventory_logs**: Immutable log of all stock movements

## User Roles & Permissions

### Admin
- Full access to all resources
- Can manage users, companies, and roles
- Full CRUD on all data

### Manager
- Can manage categories, products, suppliers
- Can update inventory
- Cannot manage users or companies

### Employee
- Read-only access to inventory, products, categories, suppliers
- Can perform stock operations (restock/stock-out)
- Cannot delete or modify core data

## API Endpoints

### Authentication
- `POST /api/auth/login` - User login
- `POST /api/auth/register` - User registration

### Categories
- `GET /api/company/:companyId/categories` - List categories
- `POST /api/company/:companyId/categories` - Create category
- `PUT /api/company/:companyId/categories/:id` - Update category
- `DELETE /api/company/:companyId/categories/:id` - Delete category

### Products
- `GET /api/company/:companyId/products` - List products
- `GET /api/company/:companyId/products/:id` - Get product
- `POST /api/company/:companyId/products` - Create product
- `PUT /api/company/:companyId/products/:id` - Update product
- `DELETE /api/company/:companyId/products/:id` - Delete product

### Inventory
- `POST /api/company/:companyId/inventory/restock` - Restock product
- `POST /api/company/:companyId/inventory/stock-out` - Stock out product
- `GET /api/company/:companyId/inventory/logs` - Get inventory logs
- `GET /api/company/:companyId/inventory/dashboard` - Get dashboard data

### Suppliers
- `GET /api/company/:companyId/suppliers` - List suppliers
- `POST /api/company/:companyId/suppliers` - Create supplier
- `PUT /api/company/:companyId/suppliers/:id` - Update supplier
- `DELETE /api/company/:companyId/suppliers/:id` - Delete supplier

### Users (Admin only)
- `GET /api/company/:companyId/users` - List users
- `POST /api/company/:companyId/users` - Create user
- `PUT /api/company/:companyId/users/:id` - Update user
- `DELETE /api/company/:companyId/users/:id` - Delete user

All endpoints (except auth) require JWT authentication via `Authorization: Bearer <token>` header.

## Creating Initial Data

To create a company and first admin user, you can use SQL:

```sql
-- Insert a company
INSERT INTO companies (name) VALUES ('My Company') RETURNING id;

-- Note the company_id from above, then insert admin user
-- Password should be hashed using bcrypt (use the register endpoint instead)
```

Or use the register endpoint with appropriate role_id (1 = Admin, 2 = Manager, 3 = Employee).

## Theme Colors

- **Light Mode Background**: #F3F0F5
- **Dark Mode Background**: #0C1B33
- **Primary Accent**: #B3FFB3 (used for buttons, active states, success indicators)

## Development

### Backend
- Development: `npm run dev` (uses ts-node-dev for hot reload)
- Build: `npm run build`
- Production: `npm start`

### Mobile
- Development: `flutter run`
- Build APK: `flutter build apk`
- Build iOS: `flutter build ios`

## Security Notes

- Change `JWT_SECRET` in production
- Use environment variables for sensitive data
- Implement rate limiting in production
- Use HTTPS in production
- Validate and sanitize all inputs

## License

ISC

