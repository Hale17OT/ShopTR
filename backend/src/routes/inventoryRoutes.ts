import express from 'express';
import { restock, stockOut, getInventoryLogs, getDashboard } from '../controllers/inventoryController';
import { authenticate, requirePermission } from '../middleware/auth';

const router = express.Router({ mergeParams: true });

router.post('/restock', authenticate, requirePermission('inventory', 'create'), restock);
router.post('/stock-out', authenticate, requirePermission('inventory', 'create'), stockOut);
router.get('/logs', authenticate, requirePermission('inventory', 'read'), getInventoryLogs);
router.get('/dashboard', authenticate, requirePermission('inventory', 'read'), getDashboard);

export default router;

