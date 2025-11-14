import { Request, Response, NextFunction } from 'express';
import { errorResponse } from '@/utils/apiResponse';

/**
 * @summary Centralized error handling middleware.
 * Catches errors from controllers and formats them into a standard JSON response.
 */
export function errorMiddleware(err: Error, req: Request, res: Response, next: NextFunction): void {
  // In a real application, you would log the error
  console.error(`[${new Date().toISOString()}] ERROR on ${req.method} ${req.originalUrl}:`, err);

  // Handle Zod validation errors
  if (err.name === 'ZodError') {
    res
      .status(400)
      .json(errorResponse('Validation failed', 'VALIDATION_ERROR', (err as any).errors));
    return;
  }

  // Default to 500 Internal Server Error
  res.status(500).json(errorResponse('An unexpected error occurred.', 'INTERNAL_SERVER_ERROR'));
}
