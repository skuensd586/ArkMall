import { MOCK_PRODUCTS } from './MockData';
import { Product } from './Product';

export const FAVORITE_ITEMS_KEY: string = 'favoriteItems';
export const FAVORITE_ITEMS_JSON_KEY: string = 'favoriteItemsJson';
export const FAVORITE_REVISION_KEY: string = 'favoriteRevision';

export class FavoriteManager {
  public static initialize(): void {
    const restored: string[] = FavoriteManager.normalize(FavoriteManager.restore());
    AppStorage.setOrCreate<string[]>(FAVORITE_ITEMS_KEY, restored);
    AppStorage.setOrCreate<string>(FAVORITE_ITEMS_JSON_KEY, JSON.stringify(restored));
    AppStorage.setOrCreate<number>(FAVORITE_REVISION_KEY, 0);
  }

  public static getIds(): string[] {
    return AppStorage.get<string[]>(FAVORITE_ITEMS_KEY) ?? [];
  }

  public static getProducts(): Product[] {
    const ids: string[] = FavoriteManager.getIds();
    const products: Product[] = [];
    for (let index: number = 0; index < ids.length; index++) {
      const product: Product | undefined = FavoriteManager.findProduct(ids[index]);
      if (product !== undefined) {
        products.push(product);
      }
    }
    return products;
  }

  public static getCount(): number {
    return FavoriteManager.getIds().length;
  }

  public static isFavorite(productId: string): boolean {
    return FavoriteManager.getIds().indexOf(productId) >= 0;
  }

  public static toggle(productId: string): boolean {
    const current: string[] = FavoriteManager.getIds();
    const next: string[] = [];
    let added: boolean = false;
    for (let index: number = 0; index < current.length; index++) {
      if (current[index] !== productId) {
        next.push(current[index]);
      }
    }
    if (next.length === current.length) {
      next.unshift(productId);
      added = true;
    }
    FavoriteManager.commit(next);
    return added;
  }

  public static remove(productId: string): void {
    const current: string[] = FavoriteManager.getIds();
    const next: string[] = current.filter((id: string) => id !== productId);
    FavoriteManager.commit(next);
  }

  private static commit(ids: string[]): void {
    AppStorage.set<string[]>(FAVORITE_ITEMS_KEY, ids);
    AppStorage.set<string>(FAVORITE_ITEMS_JSON_KEY, JSON.stringify(ids));
    const revision: number = AppStorage.get<number>(FAVORITE_REVISION_KEY) ?? 0;
    AppStorage.set<number>(FAVORITE_REVISION_KEY, revision + 1);
  }

  private static restore(): string[] {
    const serialized: string = AppStorage.get<string>(FAVORITE_ITEMS_JSON_KEY) ?? '[]';
    try {
      const parsed: string[] = JSON.parse(serialized) as string[];
      return Array.isArray(parsed) ? parsed : [];
    } catch (error) {
      console.error(`Failed to restore favorites: ${JSON.stringify(error)}`);
      return [];
    }
  }

  private static normalize(ids: string[]): string[] {
    const result: string[] = [];
    for (let index: number = 0; index < ids.length; index++) {
      if (result.indexOf(ids[index]) < 0 && FavoriteManager.findProduct(ids[index]) !== undefined) {
        result.push(ids[index]);
      }
    }
    return result;
  }

  private static findProduct(productId: string): Product | undefined {
    for (let index: number = 0; index < MOCK_PRODUCTS.length; index++) {
      if (MOCK_PRODUCTS[index].id === productId) {
        return MOCK_PRODUCTS[index];
      }
    }
    return undefined;
  }
}
