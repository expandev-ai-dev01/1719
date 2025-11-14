import { Router } from 'express';
import * as healthController from '@/api/v1/external/public/health/controller';

const router = Router();

// Health check route
router.get('/public/health', healthController.getHandler);

// --- INTEGRATION POINT FOR EXTERNAL ROUTES ---
// Add new public or security-related routes here.
// Example:
// import * as authController from '@/api/v1/external/security/auth/controller';
// router.post('/security/login', authController.loginHandler);

export default router;
