import express from 'express';
import { getProducts, getProduct, createProduct, updateProduct, deleteProduct } from '../controllers/productController';
import { authenticate, requirePermission } from '../middleware/auth';

const router = express.Router({ mergeParams: true });

router.get('/', authenticate, requirePermission('products', 'read'), getProducts);
router.get('/:id', authenticate, requirePermission('products', 'read'), getProduct);
router.post('/', authenticate, requirePermission('products', 'create'), createProduct);
router.put('/:id', authenticate, requirePermission('products', 'update'), updateProduct);
router.delete('/:id', authenticate, requirePermission('products', 'delete'), deleteProduct);

export default router;

