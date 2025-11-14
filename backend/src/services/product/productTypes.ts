export interface ProductFilters {
  categories?: number[];
  flavors?: number[];
  sizes?: number[];
  bakers?: number[];
  priceMin?: number;
  priceMax?: number;
  availability?: 'disponivel' | 'indisponivel' | 'todos';
}

export interface ProductListParams {
  idAccount: number;
  page: number;
  pageSize: number;
  orderBy:
    | 'relevancia'
    | 'preco_menor'
    | 'preco_maior'
    | 'mais_vendidos'
    | 'melhor_avaliados'
    | 'mais_recentes';
  searchTerm?: string;
  filters?: ProductFilters;
}

export interface ProductDetailsParams {
  idAccount: number;
  idProduct: number;
}

export interface ProductListItem {
  idProduct: number;
  name: string;
  primaryImageUrl: string | null;
  price: number;
  originalPrice: number | null;
  averageRating: number;
  reviewCount: number;
  bakerName: string;
  isAvailable: boolean;
  preparationTime: string;
}

export interface ProductImage {
  imageUrl: string;
  isPrimary: boolean;
}

export interface ProductFlavor {
  idFlavor: number;
  name: string;
}

export interface ProductSize {
  idSize: number;
  name: string;
  description: string;
  priceModifier: number;
}

export interface ProductReview {
  customerName: string;
  rating: number;
  comment: string | null;
  dateCreated: Date;
}

export interface BakerDetails {
  idBaker: number;
  name: string;
  photoUrl: string | null;
  averageRating: number;
  productsSold: number;
}

export interface ProductDetails {
  idProduct: number;
  name: string;
  description: string;
  ingredients: string[];
  nutritionalInfo: Record<string, any> | null;
  basePrice: number;
  isAvailable: boolean;
  preparationTime: string;
  averageRating: number;
  reviewCount: number;
  idBaker: number;
  gallery: ProductImage[];
  availableFlavors: ProductFlavor[];
  availableSizes: ProductSize[];
  reviews: ProductReview[];
  baker: BakerDetails | null;
}
