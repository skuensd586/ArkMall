import { MOCK_PRODUCTS } from './MockData';
import { Product } from './Product';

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

  public static addProduct(product: Product, quantity: number = 1): boolean {
    const safeQuantity: number = Math.max(1, Math.min(100, Math.floor(quantity)));
    const current: CartItem[] = CartManager.getItems();
    const existingIndex: number = CartManager.findItemIndex(current, product.id);
    const next: CartItem[] = [];

    if (existingIndex >= 0 && current[existingIndex].quantity + safeQuantity > 100) {
      return false;
    }

    for (let index: number = 0; index < current.length; index++) {
      const item: CartItem = current[index];
      if (index === existingIndex) {
        next.push(CartManager.copyItem(item, item.quantity + safeQuantity, item.selected));
      } else {
        next.push(CartManager.copyItem(item, item.quantity, item.selected));
      }
    }

    if (existingIndex < 0) {
      next.push({
        productId: product.id,
        title: product.title,
        price: product.price,
        image: product.image,
        spec: CartManager.defaultSpec(product),
        shop: 'ARKMALL 自营',
        quantity: safeQuantity,
        selected: true
      });
    }

    CartManager.commit(next);
    return true;
  }

  public static removeProduct(productId: string): void {
    const current: CartItem[] = CartManager.getItems();
    const next: CartItem[] = [];
    for (let index: number = 0; index < current.length; index++) {
      if (current[index].productId !== productId) {
        next.push(CartManager.copyItem(current[index], current[index].quantity, current[index].selected));
      }
    }
    CartManager.commit(next);
  }

  public static updateQuantity(productId: string, quantity: number): void {
    const safeQuantity: number = Math.max(1, Math.min(100, Math.floor(quantity)));
    const current: CartItem[] = CartManager.getItems();
    const next: CartItem[] = [];

    for (let index: number = 0; index < current.length; index++) {
      const item: CartItem = current[index];
      next.push(CartManager.copyItem(
        item,
        item.productId === productId ? safeQuantity : item.quantity,
        item.selected
      ));
    }
    CartManager.commit(next);
  }

  public static toggleSelected(productId: string): void {
    const current: CartItem[] = CartManager.getItems();
    let nextSelected: boolean = true;
    for (let index: number = 0; index < current.length; index++) {
      if (current[index].productId === productId) {
        nextSelected = !current[index].selected;
        break;
      }
    }
    CartManager.setItemSelected(productId, nextSelected);
  }

  public static setItemSelected(productId: string, selected: boolean): void {
    const current: CartItem[] = CartManager.getItems();
    const next: CartItem[] = [];

    for (let index: number = 0; index < current.length; index++) {
      const item: CartItem = current[index];
      next.push(CartManager.copyItem(
        item,
        item.quantity,
        item.productId === productId ? selected : item.selected
      ));
    }
    CartManager.commit(next);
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

  private static createInitialItems(): CartItem[] {
    const items: CartItem[] = [];
    CartManager.appendInitialItem(items, 'p005', '1.8m 床 · 燕麦色', '云杉家居旗舰店', 1);
    CartManager.appendInitialItem(items, 'p004', '暖白 · 含 5W 灯泡', '云杉家居旗舰店', 2);
    CartManager.appendInitialItem(items, 'p009', '米白 · M 码', '山雾服饰', 1);
    CartManager.appendInitialItem(items, 'p015', '燕麦 · L 码', '山雾服饰', 1);
    return items;
  }

  private static appendInitialItem(items: CartItem[], productId: string, spec: string, shop: string,
    quantity: number): void {
    const product: Product | undefined = CartManager.findProduct(productId);
    if (product !== undefined) {
      items.push({
        productId: product.id,
        title: product.title,
        price: product.price,
        image: product.image,
        spec: spec,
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

  private static defaultSpec(product: Product): string {
    switch (product.id) {
      case 'p001':
        return '8kg · 黑色';
      case 'p002':
        return '焦糖棕 · 中号';
      case 'p003':
        return '银色 · 40mm';
      case 'p004':
        return '暖白 · 含 5W 灯泡';
      case 'p005':
      case 'p007':
        return '1.8m 床 · 燕麦色';
      case 'p006':
        return '白色 · 手冲壶套装';
      case 'p008':
        return '30ml · 琥珀色';
      case 'p009':
        return '米白 · M 码';
      case 'p010':
        return '燕麦色 · 均码';
      default:
        return product.subcategory.length > 0 ? product.subcategory : '默认规格';
    }
  }

  private static findItemIndex(items: CartItem[], productId: string): number {
    for (let index: number = 0; index < items.length; index++) {
      if (items[index].productId === productId) {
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
