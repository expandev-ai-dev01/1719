/**
 * @summary
 * Retrieves a paginated and filtered list of products for the public catalog.
 * Supports filtering by categories, flavors, sizes, bakers, price range, and availability.
 * Also supports sorting and text-based search.
 * 
 * @procedure spProductList
 * @schema functional
 * @type stored-procedure
 * 
 * @endpoints
 * - GET /api/v1/external/public/product
 * 
 * @parameters
 * @param {INT} idAccount 
 *   - Required: Yes
 *   - Description: The account identifier.
 * @param {INT} pageNumber
 *   - Required: Yes
 *   - Description: The current page number for pagination (1-based).
 * @param {INT} pageSize
 *   - Required: Yes
 *   - Description: The number of items to return per page.
 * @param {NVARCHAR(50)} orderBy
 *   - Required: Yes
 *   - Description: The sorting criteria. Allowed values: 'relevancia', 'preco_menor', 'preco_maior', 'mais_vendidos', 'melhor_avaliados', 'mais_recentes'.
 * @param {NVARCHAR(100)} searchTerm
 *   - Required: No
 *   - Description: A search term to filter products by name or description.
 * @param {NVARCHAR(MAX)} filtersJson
 *   - Required: No
 *   - Description: A JSON string containing filter arrays and values.
 *     Example: '{"categories":[1,2],"flavors":[3],"priceMin":50,"priceMax":150}'
 * 
 * @testScenarios
 * - List products with default parameters.
 * - Apply multiple filters and check results.
 * - Test each sorting option.
 * - Test pagination logic.
 * - Search for a product by name.
 */
CREATE OR ALTER PROCEDURE [functional].[spProductList]
  @idAccount INT,
  @pageNumber INT = 1,
  @pageSize INT = 12,
  @orderBy NVARCHAR(50) = 'relevancia',
  @searchTerm NVARCHAR(100) = NULL,
  @filtersJson NVARCHAR(MAX) = NULL
AS
BEGIN
  SET NOCOUNT ON;

  DECLARE @categoryFilters TABLE (id INT);
  DECLARE @flavorFilters TABLE (id INT);
  DECLARE @sizeFilters TABLE (id INT);
  DECLARE @bakerFilters TABLE (id INT);
  DECLARE @priceMin NUMERIC(18, 6);
  DECLARE @priceMax NUMERIC(18, 6);
  DECLARE @availability NVARCHAR(20);

  IF (@filtersJson IS NOT NULL AND ISJSON(@filtersJson) > 0)
  BEGIN
    INSERT INTO @categoryFilters SELECT CAST([value] AS INT) FROM OPENJSON(@filtersJson, '$.categories');
    INSERT INTO @flavorFilters SELECT CAST([value] AS INT) FROM OPENJSON(@filtersJson, '$.flavors');
    INSERT INTO @sizeFilters SELECT CAST([value] AS INT) FROM OPENJSON(@filtersJson, '$.sizes');
    INSERT INTO @bakerFilters SELECT CAST([value] AS INT) FROM OPENJSON(@filtersJson, '$.bakers');
    SELECT @priceMin = CAST(JSON_VALUE(@filtersJson, '$.priceMin') AS NUMERIC(18, 6));
    SELECT @priceMax = CAST(JSON_VALUE(@filtersJson, '$.priceMax') AS NUMERIC(18, 6));
    SELECT @availability = JSON_VALUE(@filtersJson, '$.availability');
  END;

  WITH [FilteredProducts] AS (
    SELECT
      [prd].[idProduct]
    FROM [functional].[product] [prd]
    WHERE [prd].[idAccount] = @idAccount
      AND [prd].[deleted] = 0
      AND [prd].[status] = 1 -- BR-001: Only active products
      -- Search Term Filter
      AND (@searchTerm IS NULL OR [prd].[name] LIKE '%' + @searchTerm + '%' OR [prd].[description] LIKE '%' + @searchTerm + '%')
      -- Price Range Filter
      AND (@priceMin IS NULL OR [prd].[basePrice] >= @priceMin)
      AND (@priceMax IS NULL OR [prd].[basePrice] <= @priceMax)
      -- Baker Filter
      AND (NOT EXISTS (SELECT 1 FROM @bakerFilters) OR [prd].[idBaker] IN (SELECT id FROM @bakerFilters))
      -- Availability Filter
      AND (@availability IS NULL OR @availability = 'todos' OR 
          (@availability = 'disponivel' AND [prd].[stockQuantity] > 0) OR
          (@availability = 'indisponivel' AND [prd].[stockQuantity] = 0))
      -- Category Filter
      AND (NOT EXISTS (SELECT 1 FROM @categoryFilters) OR EXISTS (
        SELECT 1 FROM [functional].[productCategory] [pc] 
        WHERE [pc].[idAccount] = @idAccount AND [pc].[idProduct] = [prd].[idProduct] AND [pc].[idCategory] IN (SELECT id FROM @categoryFilters)
      ))
      -- Flavor Filter
      AND (NOT EXISTS (SELECT 1 FROM @flavorFilters) OR EXISTS (
        SELECT 1 FROM [functional].[productFlavor] [pf] 
        WHERE [pf].[idAccount] = @idAccount AND [pf].[idProduct] = [prd].[idProduct] AND [pf].[idFlavor] IN (SELECT id FROM @flavorFilters)
      ))
      -- Size Filter
      AND (NOT EXISTS (SELECT 1 FROM @sizeFilters) OR EXISTS (
        SELECT 1 FROM [functional].[productSize] [ps] 
        WHERE [ps].[idAccount] = @idAccount AND [ps].[idProduct] = [prd].[idProduct] AND [ps].[idSize] IN (SELECT id FROM @sizeFilters)
      ))
  ),
  [ProductCount] AS (
    SELECT COUNT(1) AS [totalCount] FROM [FilteredProducts]
  )
  
  /**
   * @output {ProductList, n, n}
   */
  SELECT
    [prd].[idProduct],
    [prd].[name],
    [prdImg].[imageUrl] AS [primaryImageUrl],
    [prd].[basePrice] AS [price],
    -- This is a placeholder for promotional price logic
    NULL AS [originalPrice],
    [prd].[averageRating],
    [prd].[reviewCount],
    [bkr].[name] AS [bakerName],
    CASE WHEN [prd].[stockQuantity] > 0 THEN 1 ELSE 0 END AS [isAvailable],
    [prd].[preparationTime]
  FROM [functional].[product] [prd]
  JOIN [FilteredProducts] [fp] ON [fp].[idProduct] = [prd].[idProduct]
  JOIN [functional].[baker] [bkr] ON ([bkr].[idAccount] = [prd].[idAccount] AND [bkr].[idBaker] = [prd].[idBaker])
  LEFT JOIN [functional].[productImage] [prdImg] ON ([prdImg].[idAccount] = [prd].[idAccount] AND [prdImg].[idProduct] = [prd].[idProduct] AND [prdImg].[isPrimary] = 1 AND [prdImg].[deleted] = 0)
  ORDER BY
    CASE WHEN @orderBy = 'relevancia' THEN [prd].[reviewCount] END DESC,
    CASE WHEN @orderBy = 'preco_menor' THEN [prd].[basePrice] END ASC,
    CASE WHEN @orderBy = 'preco_maior' THEN [prd].[basePrice] END DESC,
    CASE WHEN @orderBy = 'mais_vendidos' THEN (SELECT [bkr].[productsSold] FROM [functional].[baker] [bkr] WHERE [bkr].[idBaker] = [prd].[idBaker]) END DESC, -- Simplified logic
    CASE WHEN @orderBy = 'melhor_avaliados' THEN [prd].[averageRating] END DESC,
    CASE WHEN @orderBy = 'mais_recentes' THEN [prd].[dateCreated] END DESC
  OFFSET (@pageNumber - 1) * @pageSize ROWS
  FETCH NEXT @pageSize ROWS ONLY;

  /**
   * @output {Pagination, 1, 1}
   */
  SELECT [totalCount] FROM [ProductCount];

END;
GO
