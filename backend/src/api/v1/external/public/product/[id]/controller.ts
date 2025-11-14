import { Request, Response, NextFunction } from 'express';
import { z } from 'zod';
import { successResponse, errorResponse } from '@/utils/apiResponse';
import { getProductDetails } from '@/services/product/productService';

const paramsSchema = z.object({
  id: z.coerce.number().int().positive('Product ID must be a positive integer.'),
});

/**
 * @api {get} /external/public/product/:id Get Product Details
 * @apiName GetProductDetails
 * @apiGroup Product
 * @apiVersion 1.0.0
 * @apiDescription Retrieves detailed information for a specific product.
 * @apiParam {Number} id Product's unique ID.
 * @apiSuccess {Boolean} success Indicates if the request was successful.
 * @apiSuccess {Object} data The detailed product object.
 * @apiError {Object} error Error object if product not found.
 */
export async function getHandler(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const { id: idProduct } = paramsSchema.parse(req.params);

    // Assuming idAccount = 1 for this public-facing example.
    const idAccount = 1;

    const product = await getProductDetails({ idAccount, idProduct });

    if (!product) {
      res.status(404).json(errorResponse('Product not found.', 'PRODUCT_NOT_FOUND'));
      return;
    }

    res.status(200).json(successResponse(product));
  } catch (error) {
    next(error);
  }
}
