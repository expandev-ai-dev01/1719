import { Router } from 'express';

const router = Router();

// --- INTEGRATION POINT FOR INTERNAL ROUTES ---
// This is where you will add new feature routes that require authentication.
// All routes here are automatically prefixed with /api/v1/internal
// Example:
// import productRoutes from './features/productRoutes';
// router.use('/products', productRoutes);

// Placeholder to ensure the file is not empty
router.get('/', (req, res) => {
  res.json({ message: 'Internal API endpoint' });
});

export default router;
