import { IRecordSet } from 'mssql';
import { dbRequest, ExpectedReturn } from '@/instances/database/sqlServer';
import {
  ProductListParams,
  ProductDetailsParams,
  ProductListItem,
  ProductDetails,
} from './productTypes';

/**
 * @summary Retrieves a list of products based on filter, sort, and pagination parameters.
 * @param {ProductListParams} params - The parameters for listing products.
 * @returns {Promise<{products: ProductListItem[], totalCount: number}>} A list of products and the total count.
 */
export async function getProductList(
  params: ProductListParams
): Promise<{ products: ProductListItem[]; totalCount: number }> {
  const { idAccount, page, pageSize, orderBy, searchTerm, filters } = params;

  const result = (await dbRequest(
    '[functional].[spProductList]',
    {
      idAccount,
      pageNumber: page,
      pageSize,
      orderBy,
      searchTerm: searchTerm || null,
      filtersJson: filters ? JSON.stringify(filters) : null,
    },
    ExpectedReturn.Multi
  )) as IRecordSet<any>[];

  const products = result[0] || [];
  const totalCount = result[1] && result[1][0] ? result[1][0].totalCount : 0;

  return { products, totalCount };
}

/**
 * @summary Retrieves the detailed information for a single product.
 * @param {ProductDetailsParams} params - The parameters to get product details.
 * @returns {Promise<ProductDetails | null>} The detailed product object or null if not found.
 */
export async function getProductDetails(
  params: ProductDetailsParams
): Promise<ProductDetails | null> {
  const { idAccount, idProduct } = params;

  const resultSets = await dbRequest(
    '[functional].[spProductGet]',
    { idAccount, idProduct },
    ExpectedReturn.Multi,
    undefined,
    ['details', 'images', 'flavors', 'sizes', 'reviews', 'baker']
  );

  const details = resultSets.details[0];
  if (!details) {
    return null;
  }

  return {
    ...details,
    ingredients: details.ingredientsJson ? JSON.parse(details.ingredientsJson) : [],
    nutritionalInfo: details.nutritionalInfoJson ? JSON.parse(details.nutritionalInfoJson) : null,
    gallery: resultSets.images || [],
    availableFlavors: resultSets.flavors || [],
    availableSizes: resultSets.sizes || [],
    reviews: resultSets.reviews || [],
    baker: resultSets.baker[0] || null,
  };
}
