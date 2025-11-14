import { Router } from 'express';
import * as healthController from '@/api/v1/external/public/health/controller';
import * as productListController from '@/api/v1/external/public/product/controller';
import * as productDetailController from '@/api/v1/external/public/product/[id]/controller';

const router = Router();

// Health check route
router.get('/public/health', healthController.getHandler);

// Product Catalog Routes
router.get('/public/product', productListController.listHandler);
router.get('/public/product/:id', productDetailController.getHandler);

// --- INTEGRATION POINT FOR EXTERNAL ROUTES ---
// Add new public or security-related routes here.
// Example:
// import * as authController from '@/api/v1/external/security/auth/controller';
// router.post('/security/login', authController.loginHandler);

export default router;
