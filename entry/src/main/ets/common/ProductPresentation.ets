import { Product } from '../viewmodel/Product';
import { priceFor, specsFor } from '../viewmodel/ProductContent';

// 主图对应默认规格。其余图片按每个商品现有的规格顺序编号。
export function variantImage(product: Product, spec: string): string {
  const index = specsFor(product).indexOf(spec);
  return index > 0 ? `gallery/${product.id}_v${index}.jpg` : product.image;
}

export function detailImage(product: Product): string {
  return `gallery/${product.id}_detail.jpg`;
}

export function listingPrice(product: Product, specs: string[] = specsFor(product)): string {
  const prices = specs.map((spec: string) => priceFor(product, spec));
  const lowest = Math.min(...prices);
  const value = lowest.toString();
  const amount = value.length > 3 ? `${value.slice(0, -3)},${value.slice(-3)}` : value;
  return prices.some((price: number) => price !== lowest) ? `${amount} 起` : amount;
}
