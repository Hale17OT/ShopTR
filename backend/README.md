# Inventory Management API

Express.js backend with TypeScript for multi-tenant inventory management.

## Setup

1. Install dependencies:
```bash
npm install
```

2. Create `.env` file:
```env
PORT=3000
DATABASE_URL=postgresql://user:password@localhost:5432/inventory_db
JWT_SECRET=your-super-secret-jwt-key-change-in-production
NODE_ENV=development
```

3. Create database:
```bash
createdb inventory_db
```

4. Run migrations:
```bash
npm run migrate
```

5. Start server:
```bash
npm run dev
```

## API Documentation

See main README.md for endpoint documentation.

## Project Structure

- `src/controllers/` - Request handlers
- `src/db/` - Database connection and migrations
- `src/middleware/` - Authentication and authorization middleware
- `src/routes/` - API route definitions
- `src/services/` - Business logic services
- `src/types/` - TypeScript type definitions

