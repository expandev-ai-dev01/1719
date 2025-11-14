import { Request, Response, NextFunction } from 'express';
import { successResponse } from '@/utils/apiResponse';
import { productListSchema } from '@/services/product/productValidation';
import { getProductList } from '@/services/product/productService';

/**
 * @api {get} /external/public/product List Products
 * @apiName ListProducts
 * @apiGroup Product
 * @apiVersion 1.0.0
 * @apiDescription Retrieves a paginated list of products based on query parameters for filtering, sorting, and searching.
 * @apiParam {Number} [page=1] The page number.
 * @apiParam {Number} [pageSize=12] The number of products per page.
 * @apiParam {String} [orderBy=relevancia] Sorting criteria.
 * @apiParam {String} [searchTerm] Text to search for in product name/description.
 * @apiParam {String} [filters] JSON string with filter criteria.
 * @apiSuccess {Boolean} success Indicates if the request was successful.
 * @apiSuccess {Object[]} data Array of product objects.
 * @apiSuccess {Object} metadata Pagination information.
 */
export async function listHandler(req: Request, res: Response, next: NextFunction): Promise<void> {
  try {
    const queryParams = productListSchema.parse(req.query);

    // Assuming idAccount = 1 for this public-facing example.
    // In a real multi-tenant app, this would come from the domain or a default public account.
    const idAccount = 1;

    const { products, totalCount } = await getProductList({ idAccount, ...queryParams });

    const metadata = {
      page: queryParams.page,
      pageSize: queryParams.pageSize,
      total: totalCount,
      totalPages: Math.ceil(totalCount / queryParams.pageSize),
    };

    res.status(200).json(successResponse(products, metadata));
  } catch (error) {
    next(error);
  }
}
