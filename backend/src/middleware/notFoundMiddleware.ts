import { Request, Response } from 'express';
import { errorResponse } from '@/utils/apiResponse';

/**
 * @summary Middleware to handle requests for routes that do not exist.
 * Responds with a 404 Not Found error.
 */
export function notFoundMiddleware(req: Request, res: Response): void {
  res
    .status(404)
    .json(errorResponse(`Route not found: ${req.method} ${req.originalUrl}`, 'NOT_FOUND'));
}
