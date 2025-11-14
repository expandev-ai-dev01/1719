import { Router } from 'express';
import externalRoutes from './externalRoutes';
import internalRoutes from './internalRoutes';

const router = Router();

// External (public) routes will be prefixed with /api/v1/external
router.use('/external', externalRoutes);

// Internal (authenticated) routes will be prefixed with /api/v1/internal
router.use('/internal', internalRoutes);

export default router;
