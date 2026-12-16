import { specsFor } from './ProductContent';
import { Product } from './Product';
import { MOCK_PRODUCTS } from './MockData';

export enum SortMode {
  DEFAULT,
  SALES,
  PRICE_ASC,
  PRICE_DESC,
  NEWEST
}

export function salesCount(product: Product): number {
  const amount: number = Number(product.salesText.replace(/[^0-9.]/g, ''));
  return Math.round(amount * (product.salesText.includes('万') ? 10000 : 1));
}

export function catalogProducts(categoryId: string, query: string, mode: SortMode): Product[] {
  const keyword: string = query.trim().toLowerCase();
  const products: Product[] = MOCK_PRODUCTS.filter((product: Product) => {
    return (categoryId === 'all' || product.categoryId === categoryId) &&
      (product.title.toLowerCase().includes(keyword) || product.category.includes(keyword) ||
        product.subcategory.toLowerCase().includes(keyword) ||
        specsFor(product).some((spec: string) =>
          (product.title + spec).toLowerCase().replace(/\s/g, '').includes(keyword.replace(/\s/g, ''))));
  });
  if (mode === SortMode.SALES) {
    products.sort((a: Product, b: Product) => salesCount(b) - salesCount(a));
  } else if (mode === SortMode.PRICE_ASC) {
    products.sort((a: Product, b: Product) => a.price - b.price);
  } else if (mode === SortMode.PRICE_DESC) {
    products.sort((a: Product, b: Product) => b.price - a.price);
  } else if (mode === SortMode.NEWEST) {
    // 本地目录按录入顺序排列，暂无上架时间字段。
    products.reverse();
  }
  return keyword ? uniqueListings(products) : products;
}

// 闪购和精选可能从不同入口收录同款商品。
function uniqueListings(products: Product[]): Product[] {
  return products.filter((item: Product, index: number) =>
    products.findIndex((other: Product) => other.title === item.title && other.price === item.price) === index);
}

export function rankingProducts(categoryId: string, mode: SortMode): Product[] {
  return uniqueListings(catalogProducts(categoryId, '', mode)).slice(0, 10);
}
