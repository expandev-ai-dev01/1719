import { Request, Response, NextFunction } from 'express';
import { successResponse } from '@/utils/apiResponse';

/**
 * @api {get} /external/public/health Get API Health Status
 * @apiName GetHealth
 * @apiGroup Health
 * @apiVersion 1.0.0
 * @apiDescription Checks the health of the API and returns the current status.
 * @apiSuccess {Boolean} success Indicates if the request was successful.
 * @apiSuccess {Object} data The response data.
 * @apiSuccess {String} data.status The current status of the API.
 * @apiSuccess {String} data.timestamp The server timestamp.
 */
export async function getHandler(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const healthCheck = {
      status: 'ok',
      timestamp: new Date().toISOString(),
    };
    res.status(200).json(successResponse(healthCheck));
  } catch (error) {
    next(error);
  }
}
