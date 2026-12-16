import { catalogProducts, SortMode } from './Catalog';
import { Product } from './Product';
import { priceFor, specsFor } from './ProductContent';

export interface SearchListing {
  product: Product;
  specs: string[];
  price: number;
}

// 同一款商品只显示一次，按符合关键词和价格区间的最低价排序、预选。
export function searchListings(query: string, mode: SortMode, min: number = 0,
  max: number = Number.MAX_SAFE_INTEGER): SearchListing[] {
  const keyword = query.toLowerCase().replace(/\s/g, '');
  const products = catalogProducts('all', query, mode === SortMode.SALES ? mode : SortMode.DEFAULT);
  const results: SearchListing[] = [];
  for (const product of products) {
    const general = product.title.toLowerCase().includes(keyword) ||
      product.category.includes(keyword) || product.subcategory.toLowerCase().includes(keyword);
    const specs = specsFor(product).filter((spec: string) => {
      const price = priceFor(product, spec);
      return price >= min && price <= max &&
        (general || (product.title + spec).toLowerCase().replace(/\s/g, '').includes(keyword));
    });
    if (specs.length > 0) {
      specs.sort((a: string, b: string) => priceFor(product, a) - priceFor(product, b));
      results.push({ product: product, specs: specs, price: priceFor(product, specs[0]) });
    }
  }
  if (mode === SortMode.PRICE_ASC || mode === SortMode.PRICE_DESC) {
    const direction = mode === SortMode.PRICE_ASC ? 1 : -1;
    results.sort((a: SearchListing, b: SearchListing) => direction * (a.price - b.price));
  }
  return results;
}
