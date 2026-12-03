export interface Product {
  id: string;
  title: string;
  price: number;
  image: string;
  category: string;
  categoryId: string;
  subcategory: string;
  originalPrice: number;
  rating: number;
  salesText: string;
  badge: string;
  discount: string;
  soldPercent: number;
  isFlashSale: boolean;
}

export const EMPTY_PRODUCT: Product = {
  id: '',
  title: '',
  price: 0,
  image: '',
  category: '',
  categoryId: '',
  subcategory: '',
  originalPrice: 0,
  rating: 0,
  salesText: '',
  badge: '',
  discount: '',
  soldPercent: 0,
  isFlashSale: false
};
