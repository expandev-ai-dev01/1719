/**
 * @schema functional
 * Contains core business logic, entities, and operational tables for the application.
 */
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'functional')
BEGIN
    EXEC('CREATE SCHEMA functional');
END
GO

/*
DROP TABLE IF EXISTS [functional].[review];
DROP TABLE IF EXISTS [functional].[productSize];
DROP TABLE IF EXISTS [functional].[productFlavor];
DROP TABLE IF EXISTS [functional].[productCategory];
DROP TABLE IF EXISTS [functional].[productImage];
DROP TABLE IF EXISTS [functional].[product];
DROP TABLE IF EXISTS [functional].[size];
DROP TABLE IF EXISTS [functional].[flavor];
DROP TABLE IF EXISTS [functional].[category];
DROP TABLE IF EXISTS [functional].[baker];
*/

/**
 * @table baker Stores information about the confectioners/bakers.
 * @multitenancy true
 * @softDelete true
 * @alias bkr
 */
CREATE TABLE [functional].[baker] (
  [idBaker] INTEGER IDENTITY(1, 1) NOT NULL,
  [idAccount] INTEGER NOT NULL,
  [name] NVARCHAR(100) NOT NULL,
  [photoUrl] NVARCHAR(2048) NULL,
  [averageRating] NUMERIC(3, 2) NOT NULL,
  [productsSold] INTEGER NOT NULL,
  [dateCreated] DATETIME2 NOT NULL,
  [dateModified] DATETIME2 NOT NULL,
  [deleted] BIT NOT NULL
);
GO

/**
 * @table category Stores product categories.
 * @multitenancy true
 * @softDelete true
 * @alias cat
 */
CREATE TABLE [functional].[category] (
  [idCategory] INTEGER IDENTITY(1, 1) NOT NULL,
  [idAccount] INTEGER NOT NULL,
  [name] NVARCHAR(100) NOT NULL,
  [deleted] BIT NOT NULL
);
GO

/**
 * @table flavor Stores available product flavors.
 * @multitenancy true
 * @softDelete true
 * @alias flv
 */
CREATE TABLE [functional].[flavor] (
  [idFlavor] INTEGER IDENTITY(1, 1) NOT NULL,
  [idAccount] INTEGER NOT NULL,
  [name] NVARCHAR(100) NOT NULL,
  [deleted] BIT NOT NULL
);
GO

/**
 * @table size Stores available product sizes.
 * @multitenancy true
 * @softDelete true
 * @alias sz
 */
CREATE TABLE [functional].[size] (
  [idSize] INTEGER IDENTITY(1, 1) NOT NULL,
  [idAccount] INTEGER NOT NULL,
  [name] NVARCHAR(100) NOT NULL,
  [description] NVARCHAR(255) NOT NULL DEFAULT (''),
  [priceModifier] NUMERIC(18, 6) NOT NULL,
  [deleted] BIT NOT NULL
);
GO

/**
 * @table product Stores the main product information.
 * @multitenancy true
 * @softDelete true
 * @alias prd
 */
CREATE TABLE [functional].[product] (
  [idProduct] INTEGER IDENTITY(1, 1) NOT NULL,
  [idAccount] INTEGER NOT NULL,
  [idBaker] INTEGER NOT NULL,
  [name] NVARCHAR(100) NOT NULL,
  [description] NVARCHAR(1000) NOT NULL DEFAULT (''),
  [ingredientsJson] NVARCHAR(MAX) NULL,
  [nutritionalInfoJson] NVARCHAR(MAX) NULL,
  [basePrice] NUMERIC(18, 6) NOT NULL,
  [status] TINYINT NOT NULL, -- 0: Inactive, 1: Active
  [stockQuantity] INTEGER NOT NULL,
  [preparationTime] NVARCHAR(50) NOT NULL,
  [averageRating] NUMERIC(3, 2) NOT NULL,
  [reviewCount] INTEGER NOT NULL,
  [dateCreated] DATETIME2 NOT NULL,
  [dateModified] DATETIME2 NOT NULL,
  [deleted] BIT NOT NULL
);
GO

/**
 * @table productImage Stores product images.
 * @multitenancy true
 * @softDelete true
 * @alias prdImg
 */
CREATE TABLE [functional].[productImage] (
  [idProductImage] INTEGER IDENTITY(1, 1) NOT NULL,
  [idAccount] INTEGER NOT NULL,
  [idProduct] INTEGER NOT NULL,
  [imageUrl] NVARCHAR(2048) NOT NULL,
  [isPrimary] BIT NOT NULL,
  [deleted] BIT NOT NULL
);
GO

/**
 * @table productCategory Links products to categories.
 * @multitenancy true
 * @softDelete false
 * @alias prdCat
 */
CREATE TABLE [functional].[productCategory] (
  [idAccount] INTEGER NOT NULL,
  [idProduct] INTEGER NOT NULL,
  [idCategory] INTEGER NOT NULL
);
GO

/**
 * @table productFlavor Links products to available flavors.
 * @multitenancy true
 * @softDelete false
 * @alias prdFlv
 */
CREATE TABLE [functional].[productFlavor] (
  [idAccount] INTEGER NOT NULL,
  [idProduct] INTEGER NOT NULL,
  [idFlavor] INTEGER NOT NULL
);
GO

/**
 * @table productSize Links products to available sizes.
 * @multitenancy true
 * @softDelete false
 * @alias prdSz
 */
CREATE TABLE [functional].[productSize] (
  [idAccount] INTEGER NOT NULL,
  [idProduct] INTEGER NOT NULL,
  [idSize] INTEGER NOT NULL
);
GO

/**
 * @table review Stores customer reviews for products.
 * @multitenancy true
 * @softDelete true
 * @alias rev
 */
CREATE TABLE [functional].[review] (
  [idReview] INTEGER IDENTITY(1, 1) NOT NULL,
  [idAccount] INTEGER NOT NULL,
  [idProduct] INTEGER NOT NULL,
  [customerName] NVARCHAR(100) NOT NULL,
  [rating] TINYINT NOT NULL, -- 1 to 5
  [comment] NVARCHAR(1000) NULL,
  [dateCreated] DATETIME2 NOT NULL,
  [deleted] BIT NOT NULL
);
GO

-- Constraints for baker
ALTER TABLE [functional].[baker] ADD CONSTRAINT [pkBaker] PRIMARY KEY CLUSTERED ([idBaker]);
ALTER TABLE [functional].[baker] ADD CONSTRAINT [dfBaker_averageRating] DEFAULT (0) FOR [averageRating];
ALTER TABLE [functional].[baker] ADD CONSTRAINT [dfBaker_productsSold] DEFAULT (0) FOR [productsSold];
ALTER TABLE [functional].[baker] ADD CONSTRAINT [dfBaker_dateCreated] DEFAULT (GETUTCDATE()) FOR [dateCreated];
ALTER TABLE [functional].[baker] ADD CONSTRAINT [dfBaker_dateModified] DEFAULT (GETUTCDATE()) FOR [dateModified];
ALTER TABLE [functional].[baker] ADD CONSTRAINT [dfBaker_deleted] DEFAULT (0) FOR [deleted];
GO

-- Constraints for category
ALTER TABLE [functional].[category] ADD CONSTRAINT [pkCategory] PRIMARY KEY CLUSTERED ([idCategory]);
ALTER TABLE [functional].[category] ADD CONSTRAINT [dfCategory_deleted] DEFAULT (0) FOR [deleted];
GO

-- Constraints for flavor
ALTER TABLE [functional].[flavor] ADD CONSTRAINT [pkFlavor] PRIMARY KEY CLUSTERED ([idFlavor]);
ALTER TABLE [functional].[flavor] ADD CONSTRAINT [dfFlavor_deleted] DEFAULT (0) FOR [deleted];
GO

-- Constraints for size
ALTER TABLE [functional].[size] ADD CONSTRAINT [pkSize] PRIMARY KEY CLUSTERED ([idSize]);
ALTER TABLE [functional].[size] ADD CONSTRAINT [dfSize_priceModifier] DEFAULT (0) FOR [priceModifier];
ALTER TABLE [functional].[size] ADD CONSTRAINT [dfSize_deleted] DEFAULT (0) FOR [deleted];
GO

-- Constraints for product
ALTER TABLE [functional].[product] ADD CONSTRAINT [pkProduct] PRIMARY KEY CLUSTERED ([idProduct]);
ALTER TABLE [functional].[product] ADD CONSTRAINT [fkProduct_Baker] FOREIGN KEY ([idBaker]) REFERENCES [functional].[baker]([idBaker]);
ALTER TABLE [functional].[product] ADD CONSTRAINT [dfProduct_status] DEFAULT (1) FOR [status];
ALTER TABLE [functional].[product] ADD CONSTRAINT [dfProduct_stockQuantity] DEFAULT (0) FOR [stockQuantity];
ALTER TABLE [functional].[product] ADD CONSTRAINT [dfProduct_averageRating] DEFAULT (0) FOR [averageRating];
ALTER TABLE [functional].[product] ADD CONSTRAINT [dfProduct_reviewCount] DEFAULT (0) FOR [reviewCount];
ALTER TABLE [functional].[product] ADD CONSTRAINT [dfProduct_dateCreated] DEFAULT (GETUTCDATE()) FOR [dateCreated];
ALTER TABLE [functional].[product] ADD CONSTRAINT [dfProduct_dateModified] DEFAULT (GETUTCDATE()) FOR [dateModified];
ALTER TABLE [functional].[product] ADD CONSTRAINT [dfProduct_deleted] DEFAULT (0) FOR [deleted];
ALTER TABLE [functional].[product] ADD CONSTRAINT [chkProduct_status] CHECK ([status] IN (0, 1));
GO

-- Constraints for productImage
ALTER TABLE [functional].[productImage] ADD CONSTRAINT [pkProductImage] PRIMARY KEY CLUSTERED ([idProductImage]);
ALTER TABLE [functional].[productImage] ADD CONSTRAINT [fkProductImage_Product] FOREIGN KEY ([idProduct]) REFERENCES [functional].[product]([idProduct]);
ALTER TABLE [functional].[productImage] ADD CONSTRAINT [dfProductImage_isPrimary] DEFAULT (0) FOR [isPrimary];
ALTER TABLE [functional].[productImage] ADD CONSTRAINT [dfProductImage_deleted] DEFAULT (0) FOR [deleted];
GO

-- Constraints for productCategory
ALTER TABLE [functional].[productCategory] ADD CONSTRAINT [pkProductCategory] PRIMARY KEY CLUSTERED ([idAccount], [idProduct], [idCategory]);
ALTER TABLE [functional].[productCategory] ADD CONSTRAINT [fkProductCategory_Product] FOREIGN KEY ([idProduct]) REFERENCES [functional].[product]([idProduct]);
ALTER TABLE [functional].[productCategory] ADD CONSTRAINT [fkProductCategory_Category] FOREIGN KEY ([idCategory]) REFERENCES [functional].[category]([idCategory]);
GO

-- Constraints for productFlavor
ALTER TABLE [functional].[productFlavor] ADD CONSTRAINT [pkProductFlavor] PRIMARY KEY CLUSTERED ([idAccount], [idProduct], [idFlavor]);
ALTER TABLE [functional].[productFlavor] ADD CONSTRAINT [fkProductFlavor_Product] FOREIGN KEY ([idProduct]) REFERENCES [functional].[product]([idProduct]);
ALTER TABLE [functional].[productFlavor] ADD CONSTRAINT [fkProductFlavor_Flavor] FOREIGN KEY ([idFlavor]) REFERENCES [functional].[flavor]([idFlavor]);
GO

-- Constraints for productSize
ALTER TABLE [functional].[productSize] ADD CONSTRAINT [pkProductSize] PRIMARY KEY CLUSTERED ([idAccount], [idProduct], [idSize]);
ALTER TABLE [functional].[productSize] ADD CONSTRAINT [fkProductSize_Product] FOREIGN KEY ([idProduct]) REFERENCES [functional].[product]([idProduct]);
ALTER TABLE [functional].[productSize] ADD CONSTRAINT [fkProductSize_Size] FOREIGN KEY ([idSize]) REFERENCES [functional].[size]([idSize]);
GO

-- Constraints for review
ALTER TABLE [functional].[review] ADD CONSTRAINT [pkReview] PRIMARY KEY CLUSTERED ([idReview]);
ALTER TABLE [functional].[review] ADD CONSTRAINT [fkReview_Product] FOREIGN KEY ([idProduct]) REFERENCES [functional].[product]([idProduct]);
ALTER TABLE [functional].[review] ADD CONSTRAINT [dfReview_dateCreated] DEFAULT (GETUTCDATE()) FOR [dateCreated];
ALTER TABLE [functional].[review] ADD CONSTRAINT [dfReview_deleted] DEFAULT (0) FOR [deleted];
ALTER TABLE [functional].[review] ADD CONSTRAINT [chkReview_rating] CHECK ([rating] BETWEEN 1 AND 5);
GO

-- Indexes
CREATE NONCLUSTERED INDEX [ixProduct_Account] ON [functional].[product]([idAccount]) WHERE [deleted] = 0;
CREATE NONCLUSTERED INDEX [ixProduct_Baker] ON [functional].[product]([idAccount], [idBaker]) WHERE [deleted] = 0;
CREATE UNIQUE NONCLUSTERED INDEX [uqProduct_Account_Name] ON [functional].[product]([idAccount], [name]) WHERE [deleted] = 0;

CREATE NONCLUSTERED INDEX [ixProductImage_Product] ON [functional].[productImage]([idAccount], [idProduct]) WHERE [deleted] = 0;
CREATE NONCLUSTERED INDEX [ixReview_Product] ON [functional].[review]([idAccount], [idProduct]) WHERE [deleted] = 0;
GO
