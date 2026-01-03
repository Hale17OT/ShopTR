export interface User {
  id: number;
  company_id: number;
  role_id: number;
  email: string;
  password_hash: string;
  first_name: string;
  last_name: string;
  created_at: Date;
  updated_at: Date;
}

export interface Role {
  id: number;
  name: string;
  permissions: {
    users?: string[];
    companies?: string[];
    roles?: string[];
    categories?: string[];
    products?: string[];
    suppliers?: string[];
    inventory?: string[];
  };
}

export interface Company {
  id: number;
  name: string;
  created_at: Date;
}

export interface Category {
  id: number;
  company_id: number;
  name: string;
  created_at: Date;
  updated_at: Date;
}

export interface Supplier {
  id: number;
  company_id: number;
  name: string;
  contact_info?: string;
  created_at: Date;
  updated_at: Date;
}

export interface Product {
  id: number;
  company_id: number;
  category_id?: number;
  supplier_id?: number;
  sku: string;
  name: string;
  description?: string;
  barcode?: string;
  current_stock: number;
  reorder_point: number;
  created_at: Date;
  updated_at: Date;
}

export interface InventoryLog {
  id: number;
  product_id: number;
  user_id: number;
  type: 'In' | 'Out';
  quantity: number;
  timestamp: Date;
  note?: string;
}

export interface JwtPayload {
  userId: number;
  companyId: number;
  roleId: number;
  email: string;
}

