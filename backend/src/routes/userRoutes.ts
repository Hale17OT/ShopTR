import express from 'express';
import { getUsers, createUser, updateUser, deleteUser } from '../controllers/userController';
import { authenticate, requirePermission } from '../middleware/auth';

const router = express.Router({ mergeParams: true });

router.get('/', authenticate, requirePermission('users', 'read'), getUsers);
router.post('/', authenticate, requirePermission('users', 'create'), createUser);
router.put('/:id', authenticate, requirePermission('users', 'update'), updateUser);
router.delete('/:id', authenticate, requirePermission('users', 'delete'), deleteUser);

export default router;

