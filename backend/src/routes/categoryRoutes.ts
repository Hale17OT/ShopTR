import express from 'express';
import { getCategories, createCategory, updateCategory, deleteCategory } from '../controllers/categoryController';
import { authenticate, requirePermission } from '../middleware/auth';

const router = express.Router({ mergeParams: true });

router.get('/', authenticate, requirePermission('categories', 'read'), getCategories);
router.post('/', authenticate, requirePermission('categories', 'create'), createCategory);
router.put('/:id', authenticate, requirePermission('categories', 'update'), updateCategory);
router.delete('/:id', authenticate, requirePermission('categories', 'delete'), deleteCategory);

export default router;

