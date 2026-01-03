import express from 'express';
import { getSuppliers, createSupplier, updateSupplier, deleteSupplier } from '../controllers/supplierController';
import { authenticate, requirePermission } from '../middleware/auth';

const router = express.Router({ mergeParams: true });

router.get('/', authenticate, requirePermission('suppliers', 'read'), getSuppliers);
router.post('/', authenticate, requirePermission('suppliers', 'create'), createSupplier);
router.put('/:id', authenticate, requirePermission('suppliers', 'update'), updateSupplier);
router.delete('/:id', authenticate, requirePermission('suppliers', 'delete'), deleteSupplier);

export default router;

