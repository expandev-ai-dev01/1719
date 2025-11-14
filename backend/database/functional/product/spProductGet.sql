/**
 * @summary
 * Retrieves the full details for a single product, including related entities like
 * images, available flavors and sizes, reviews, and baker information.
 * 
 * @procedure spProductGet
 * @schema functional
 * @type stored-procedure
 * 
 * @endpoints
 * - GET /api/v1/external/public/product/{id}
 * 
 * @parameters
 * @param {INT} idAccount 
 *   - Required: Yes
 *   - Description: The account identifier.
 * @param {INT} idProduct
 *   - Required: Yes
 *   - Description: The unique identifier of the product to retrieve.
 * 
 * @testScenarios
 * - Retrieve a valid, active product.
 * - Attempt to retrieve a product from another account (should return nothing).
 * - Attempt to retrieve a non-existent product.
 */
CREATE OR ALTER PROCEDURE [functional].[spProductGet]
  @idAccount INT,
  @idProduct INT
AS
BEGIN
  SET NOCOUNT ON;

  /**
   * @output {ProductDetails, 1, n}
   * @column {INT} idProduct
   * @column {NVARCHAR} name
   * @column {NVARCHAR} description
   * @column {NVARCHAR} ingredientsJson
   * @column {NVARCHAR} nutritionalInfoJson
   * @column {NUMERIC} basePrice
   * @column {BIT} isAvailable
   * @column {NVARCHAR} preparationTime
   * @column {NUMERIC} averageRating
   * @column {INT} reviewCount
   * @column {INT} idBaker
   */
  SELECT
    [prd].[idProduct],
    [prd].[name],
    [prd].[description],
    [prd].[ingredientsJson],
    [prd].[nutritionalInfoJson],
    [prd].[basePrice],
    CASE WHEN [prd].[stockQuantity] > 0 AND [prd].[status] = 1 THEN 1 ELSE 0 END AS [isAvailable],
    [prd].[preparationTime],
    [prd].[averageRating],
    [prd].[reviewCount],
    [prd].[idBaker]
  FROM [functional].[product] [prd]
  WHERE [prd].[idAccount] = @idAccount
    AND [prd].[idProduct] = @idProduct
    AND [prd].[deleted] = 0;

  /**
   * @output {ProductImages, n, n}
   * @column {NVARCHAR} imageUrl
   * @column {BIT} isPrimary
   */
  SELECT
    [prdImg].[imageUrl],
    [prdImg].[isPrimary]
  FROM [functional].[productImage] [prdImg]
  WHERE [prdImg].[idAccount] = @idAccount
    AND [prdImg].[idProduct] = @idProduct
    AND [prdImg].[deleted] = 0
  ORDER BY [prdImg].[isPrimary] DESC;

  /**
   * @output {ProductFlavors, n, n}
   * @column {INT} idFlavor
   * @column {NVARCHAR} name
   */
  SELECT
    [flv].[idFlavor],
    [flv].[name]
  FROM [functional].[flavor] [flv]
  JOIN [functional].[productFlavor] [prdFlv] ON ([prdFlv].[idAccount] = [flv].[idAccount] AND [prdFlv].[idFlavor] = [flv].[idFlavor])
  WHERE [flv].[idAccount] = @idAccount
    AND [prdFlv].[idProduct] = @idProduct
    AND [flv].[deleted] = 0;

  /**
   * @output {ProductSizes, n, n}
   * @column {INT} idSize
   * @column {NVARCHAR} name
   * @column {NVARCHAR} description
   * @column {NUMERIC} priceModifier
   */
  SELECT
    [sz].[idSize],
    [sz].[name],
    [sz].[description],
    [sz].[priceModifier]
  FROM [functional].[size] [sz]
  JOIN [functional].[productSize] [prdSz] ON ([prdSz].[idAccount] = [sz].[idAccount] AND [prdSz].[idSize] = [sz].[idSize])
  WHERE [sz].[idAccount] = @idAccount
    AND [prdSz].[idProduct] = @idProduct
    AND [sz].[deleted] = 0;

  /**
   * @output {ProductReviews, n, n}
   * @column {NVARCHAR} customerName
   * @column {TINYINT} rating
   * @column {NVARCHAR} comment
   * @column {DATETIME2} dateCreated
   */
  SELECT
    [rev].[customerName],
    [rev].[rating],
    [rev].[comment],
    [rev].[dateCreated]
  FROM [functional].[review] [rev]
  WHERE [rev].[idAccount] = @idAccount
    AND [rev].[idProduct] = @idProduct
    AND [rev].[deleted] = 0
  ORDER BY [rev].[dateCreated] DESC;

  /**
   * @output {BakerDetails, 1, n}
   * @column {INT} idBaker
   * @column {NVARCHAR} name
   * @column {NVARCHAR} photoUrl
   * @column {NUMERIC} averageRating
   * @column {INT} productsSold
   */
  SELECT
    [bkr].[idBaker],
    [bkr].[name],
    [bkr].[photoUrl],
    [bkr].[averageRating],
    [bkr].[productsSold]
  FROM [functional].[baker] [bkr]
  JOIN [functional].[product] [prd] ON ([prd].[idAccount] = [bkr].[idAccount] AND [prd].[idBaker] = [bkr].[idBaker])
  WHERE [bkr].[idAccount] = @idAccount
    AND [prd].[idProduct] = @idProduct
    AND [bkr].[deleted] = 0;

END;
GO
