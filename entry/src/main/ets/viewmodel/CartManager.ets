import { MOCK_PRODUCTS } from './MockData';
import { CouponWallet } from './CouponWallet';
import { Product } from './Product';
import { priceFor, specsFor } from './ProductContent';

export interface CartItem {
  productId: string;
  title: string;
  price: number;
  image: string;
  spec: string;
  shop: string;
  quantity: number;
  selected: boolean;
}

export const CART_ITEMS_KEY: string = 'cartItems';
export const CART_TOTAL_COUNT_KEY: string = 'cartTotalCount';
export const CART_SELECTED_COUNT_KEY: string = 'cartSelectedCount';
export const CART_SELECTED_TOTAL_KEY: string = 'cartSelectedTotal';
export const CART_ALL_SELECTED_KEY: string = 'cartAllSelected';
export const CART_PARTIALLY_SELECTED_KEY: string = 'cartPartiallySelected';
export const CART_REVISION_KEY: string = 'cartRevision';
export const CART_ITEMS_JSON_KEY: string = 'cartItemsJson';

export class CartManager {
  public static initialize(): void {
    const restoredItems: CartItem[] = CartManager.restoreItems();
    for (const item of restoredItems) {
      const product = CartManager.findProduct(item.productId);
      if (product !== undefined) {
        item.image = product.image;
        item.title = product.title;
        const specs = specsFor(product);
        // 旧版只保存了默认型号的描述，可能是品类名或旧版文案。
        if (!specs.includes(item.spec)) {
          item.spec = specs[0];
        }
        item.price = priceFor(product, item.spec);
      }
    }
    AppStorage.setOrCreate<CartItem[]>(CART_ITEMS_KEY, restoredItems);
    AppStorage.setOrCreate<string>(CART_ITEMS_JSON_KEY, JSON.stringify(restoredItems));
    AppStorage.setOrCreate<number>(CART_REVISION_KEY, 0);
    AppStorage.setOrCreate<number>(CART_TOTAL_COUNT_KEY, 0);
    AppStorage.setOrCreate<number>(CART_SELECTED_COUNT_KEY, 0);
    AppStorage.setOrCreate<number>(CART_SELECTED_TOTAL_KEY, 0);
    AppStorage.setOrCreate<boolean>(CART_ALL_SELECTED_KEY, false);
    AppStorage.setOrCreate<boolean>(CART_PARTIALLY_SELECTED_KEY, false);
    CartManager.syncMetrics(CartManager.getItems());
  }

  public static getItems(): CartItem[] {
    const items: CartItem[] | undefined = AppStorage.get<CartItem[]>(CART_ITEMS_KEY);
    return items === undefined ? [] : items;
  }

  public static addProduct(product: Product, quantity: number = 1, spec: string = ''): boolean {
    const variant: string = spec || specsFor(product)[0];
    if (!specsFor(product).includes(variant)) {
      return false;
    }
    if (!Number.isInteger(quantity) || quantity < 1 || quantity > 100) {
      return false;
    }
    const current: CartItem[] = CartManager.getItems();
    const existingIndex: number = CartManager.findItemIndex(current, product.id, variant);
    const next: CartItem[] = [];

    if (CartManager.countFor(current, product.id) + quantity > 100) {
      return false;
    }

    for (let index: number = 0; index < current.length; index++) {
      const item: CartItem = current[index];
      if (index === existingIndex) {
        next.push(CartManager.copyItem(item, item.quantity + quantity, item.selected));
      } else {
        next.push(CartManager.copyItem(item, item.quantity, item.selected));
      }
    }

    if (existingIndex < 0) {
      next.push({
        productId: product.id,
        title: product.title,
        price: priceFor(product, variant),
        image: product.image,
        spec: variant,
        shop: 'ARKMALL 自营',
        quantity: quantity,
        selected: true
      });
    }

    CartManager.commit(next);
    return true;
  }

  public static removeProduct(productId: string, spec?: string): void {
    const current: CartItem[] = CartManager.getItems();
    const next: CartItem[] = [];
    for (let index: number = 0; index < current.length; index++) {
      if (current[index].productId !== productId || (spec !== undefined && current[index].spec !== spec)) {
        next.push(CartManager.copyItem(current[index], current[index].quantity, current[index].selected));
      }
    }
    CartManager.commit(next);
  }

  public static updateQuantity(productId: string, quantity: number, spec?: string): boolean {
    const current = CartManager.getItems();
    const index = CartManager.findItemIndex(current, productId, spec);
    if (index < 0 || !Number.isInteger(quantity) || quantity < 1 ||
      CartManager.countFor(current, productId) - current[index].quantity + quantity > 100) {
      return false;
    }
    const next = current.slice();
    next[index] = CartManager.copyItem(current[index], quantity, current[index].selected);
    CartManager.commit(next);
    return true;
  }

  public static toggleSelected(productId: string, spec?: string): void {
    const current = CartManager.getItems();
    const index = CartManager.findItemIndex(current, productId, spec);
    if (index >= 0) {
      CartManager.setItemSelected(productId, !current[index].selected, spec);
    }
  }

  public static setItemSelected(productId: string, selected: boolean, spec?: string): void {
    const current = CartManager.getItems();
    const index = CartManager.findItemIndex(current, productId, spec);
    if (index >= 0) {
      const next = current.slice();
      next[index] = CartManager.copyItem(current[index], current[index].quantity, selected);
      CartManager.commit(next);
    }
  }

  public static setShopSelected(shop: string, selected: boolean): void {
    const current: CartItem[] = CartManager.getItems();
    const next: CartItem[] = [];

    for (let index: number = 0; index < current.length; index++) {
      const item: CartItem = current[index];
      next.push(CartManager.copyItem(item, item.quantity, item.shop === shop ? selected : item.selected));
    }
    CartManager.commit(next);
  }

  public static setAllSelected(selected: boolean): void {
    const current: CartItem[] = CartManager.getItems();
    const next: CartItem[] = [];
    for (let index: number = 0; index < current.length; index++) {
      next.push(CartManager.copyItem(current[index], current[index].quantity, selected));
    }
    CartManager.commit(next);
  }

  public static removeSelected(): void {
    const current: CartItem[] = CartManager.getItems();
    const next: CartItem[] = [];
    for (let index: number = 0; index < current.length; index++) {
      if (!current[index].selected) {
        next.push(CartManager.copyItem(current[index], current[index].quantity, current[index].selected));
      }
    }
    CartManager.commit(next);
  }

  public static getTotalCount(): number {
    return AppStorage.get<number>(CART_TOTAL_COUNT_KEY) ?? 0;
  }

  public static getSelectedCount(): number {
    return AppStorage.get<number>(CART_SELECTED_COUNT_KEY) ?? 0;
  }

  public static getSelectedTotal(): number {
    return AppStorage.get<number>(CART_SELECTED_TOTAL_KEY) ?? 0;
  }

  public static discount(subtotal: number, choice: string = 'auto'): number {
    return CouponWallet.eligible(subtotal, choice)?.amount ?? 0;
  }

  public static payableTotal(subtotal: number, choice: string = 'auto'): number {
    return Math.max(0, subtotal - CartManager.discount(subtotal, choice));
  }

  private static createInitialItems(): CartItem[] {
    const items: CartItem[] = [];
    CartManager.appendInitialItem(items, 'p005', '云杉家居旗舰店', 1);
    CartManager.appendInitialItem(items, 'p004', '云杉家居旗舰店', 2);
    CartManager.appendInitialItem(items, 'p009', '山雾服饰', 1);
    CartManager.appendInitialItem(items, 'p015', '山雾服饰', 1);
    return items;
  }

  private static appendInitialItem(items: CartItem[], productId: string, shop: string,
    quantity: number): void {
    const product: Product | undefined = CartManager.findProduct(productId);
    if (product !== undefined) {
      items.push({
        productId: product.id,
        title: product.title,
        price: product.price,
        image: product.image,
        spec: specsFor(product)[0],
        shop: shop,
        quantity: quantity,
        selected: true
      });
    }
  }

  private static findProduct(productId: string): Product | undefined {
    for (let index: number = 0; index < MOCK_PRODUCTS.length; index++) {
      if (MOCK_PRODUCTS[index].id === productId) {
        return MOCK_PRODUCTS[index];
      }
    }
    return undefined;
  }

  private static countFor(items: CartItem[], productId: string): number {
    let count: number = 0;
    for (const item of items) {
      if (item.productId === productId) {
        count += item.quantity;
      }
    }
    return count;
  }

  private static findItemIndex(items: CartItem[], productId: string, spec?: string): number {
    for (let index: number = 0; index < items.length; index++) {
      if (items[index].productId === productId && (spec === undefined || items[index].spec === spec)) {
        return index;
      }
    }
    return -1;
  }

  private static copyItem(item: CartItem, quantity: number, selected: boolean): CartItem {
    return {
      productId: item.productId,
      title: item.title,
      price: item.price,
      image: item.image,
      spec: item.spec,
      shop: item.shop,
      quantity: quantity,
      selected: selected
    };
  }

  private static commit(items: CartItem[]): void {
    AppStorage.set<CartItem[]>(CART_ITEMS_KEY, items);
    AppStorage.set<string>(CART_ITEMS_JSON_KEY, JSON.stringify(items));
    CartManager.syncMetrics(items);
    const currentRevision: number = AppStorage.get<number>(CART_REVISION_KEY) ?? 0;
    AppStorage.set<number>(CART_REVISION_KEY, currentRevision + 1);
  }

  private static syncMetrics(items: CartItem[]): void {
    let totalCount: number = 0;
    let selectedCount: number = 0;
    let selectedTotal: number = 0;
    let allSelected: boolean = items.length > 0;

    for (let index: number = 0; index < items.length; index++) {
      const item: CartItem = items[index];
      totalCount += item.quantity;
      if (item.selected) {
        selectedCount += item.quantity;
        selectedTotal += item.price * item.quantity;
      } else {
        allSelected = false;
      }
    }

    AppStorage.set<number>(CART_TOTAL_COUNT_KEY, totalCount);
    AppStorage.set<number>(CART_SELECTED_COUNT_KEY, selectedCount);
    AppStorage.set<number>(CART_SELECTED_TOTAL_KEY, selectedTotal);
    AppStorage.set<boolean>(CART_ALL_SELECTED_KEY, allSelected);
    AppStorage.set<boolean>(CART_PARTIALLY_SELECTED_KEY, selectedCount > 0 && !allSelected);
  }

  private static restoreItems(): CartItem[] {
    const serialized: string = AppStorage.get<string>(CART_ITEMS_JSON_KEY) ?? '';
    if (serialized.length > 0) {
      try {
        const restored: CartItem[] = JSON.parse(serialized) as CartItem[];
        if (Array.isArray(restored)) {
          return restored;
        }
      } catch (error) {
        console.error(`Failed to restore cart data: ${JSON.stringify(error)}`);
      }
    }

    const existing: CartItem[] | undefined = AppStorage.get<CartItem[]>(CART_ITEMS_KEY);
    return existing === undefined ? CartManager.createInitialItems() : existing;
  }
}
