import { CartItem, CartManager } from './CartManager';
import { AddressBook } from './AddressBook';
import { CouponWallet } from './CouponWallet';
import {
  DEFAULT_SHIPPING_ADDRESS,
  OrderItemSnapshot,
  OrderRecord,
  OrderStatus,
  ShippingAddress
} from './Order';

export const ORDERS_KEY: string = 'orders';
export const ORDERS_JSON_KEY: string = 'ordersJson';
export const ORDER_REVISION_KEY: string = 'orderRevision';
export const ORDER_FILTER_KEY: string = 'orderFilter';
export const ACTIVE_ORDER_ID_KEY: string = 'activeOrderId';

export class OrderManager {
  public static initialize(): void {
    const restored: OrderRecord[] = OrderManager.restore();
    AppStorage.setOrCreate<OrderRecord[]>(ORDERS_KEY, restored);
    AppStorage.setOrCreate<string>(ORDERS_JSON_KEY, JSON.stringify(restored));
    AppStorage.setOrCreate<number>(ORDER_REVISION_KEY, 0);
    AppStorage.setOrCreate<string>(ORDER_FILTER_KEY, 'all');
  }

  public static getOrders(): OrderRecord[] {
    return AppStorage.get<OrderRecord[]>(ORDERS_KEY) ?? [];
  }

  public static getOrder(orderId: string): OrderRecord | undefined {
    const orders: OrderRecord[] = OrderManager.getOrders();
    for (let index: number = 0; index < orders.length; index++) {
      if (orders[index].id === orderId) {
        return orders[index];
      }
    }
    return undefined;
  }

  public static getByStatus(status: string): OrderRecord[] {
    if (status === 'all') {
      return OrderManager.getOrders();
    }
    return OrderManager.getOrders().filter((order: OrderRecord) => order.status === status);
  }

  public static countByStatus(status: OrderStatus): number {
    let count: number = 0;
    const orders: OrderRecord[] = OrderManager.getOrders();
    for (let index: number = 0; index < orders.length; index++) {
      if (orders[index].status === status) {
        count++;
      }
    }
    return count;
  }

  public static createPendingOrder(items: CartItem[], totalAmount: number,
    choice: string = 'auto'): OrderRecord | undefined {
    const selected: CartItem[] = CartManager.getItems().filter((item: CartItem) => item.selected);
    if (selected.length === 0 || selected.length !== items.length) {
      return undefined;
    }
    let subtotal: number = 0;
    const snapshots: OrderItemSnapshot[] = [];
    for (let index: number = 0; index < items.length; index++) {
      const current: CartItem = selected[index];
      if (current.productId !== items[index].productId || current.spec !== items[index].spec ||
        current.price !== items[index].price || current.quantity !== items[index].quantity || !Number.isInteger(current.quantity) ||
        current.quantity < 1 || current.quantity > 100 || !Number.isFinite(current.price) || current.price <= 0) {
        return undefined;
      }
      subtotal += current.price * current.quantity;
      snapshots.push({
        productId: items[index].productId,
        title: items[index].title,
        price: items[index].price,
        image: items[index].image,
        spec: items[index].spec,
        quantity: items[index].quantity
      });
    }
    const coupon = CouponWallet.eligible(subtotal, choice);
    const selectedAddress = AddressBook.current();
    if (!selectedAddress || !Number.isFinite(totalAmount) || totalAmount !== subtotal - (coupon?.amount ?? 0)) {
      return undefined;
    }
    const address: ShippingAddress = {
      receiver: selectedAddress.receiver,
      phone: selectedAddress.phone,
      address: selectedAddress.address
    };
    const order: OrderRecord = {
      id: OrderManager.nextOrderId(),
      createdAt: Date.now(),
      status: OrderStatus.PENDING_PAYMENT,
      items: snapshots,
      totalAmount: totalAmount,
      address: address,
      couponId: coupon?.id,
      paymentMethod: ''
    };
    const next: OrderRecord[] = [order];
    const current: OrderRecord[] = OrderManager.getOrders();
    for (let index: number = 0; index < current.length; index++) {
      next.push(current[index]);
    }
    OrderManager.commit(next);
    CartManager.removeSelected();
    AppStorage.setOrCreate<string>('couponChoice', 'auto');
    return order;
  }

  public static pay(orderId: string, paymentMethod: string): boolean {
    return paymentMethod.trim().length > 0 &&
      OrderManager.updateStatus(orderId, OrderStatus.PENDING_PAYMENT, OrderStatus.TO_SHIP, paymentMethod);
  }

  public static ship(orderId: string): boolean {
    return OrderManager.updateStatus(orderId, OrderStatus.TO_SHIP, OrderStatus.SHIPPED, '');
  }

  public static complete(orderId: string): boolean {
    return OrderManager.updateStatus(orderId, OrderStatus.SHIPPED, OrderStatus.COMPLETED, '');
  }

  public static statusLabel(status: OrderStatus): string {
    switch (status) {
      case OrderStatus.PENDING_PAYMENT:
        return '待支付';
      case OrderStatus.TO_SHIP:
        return '待发货';
      case OrderStatus.SHIPPED:
        return '已发货';
      case OrderStatus.COMPLETED:
        return '已完成';
      default:
        return '未知状态';
    }
  }

  public static formatDate(timestamp: number): string {
    const date: Date = new Date(timestamp);
    const year: number = date.getFullYear();
    const month: string = (date.getMonth() + 1).toString().padStart(2, '0');
    const day: string = date.getDate().toString().padStart(2, '0');
    const hour: string = date.getHours().toString().padStart(2, '0');
    const minute: string = date.getMinutes().toString().padStart(2, '0');
    return `${year}-${month}-${day} ${hour}:${minute}`;
  }

  private static updateStatus(orderId: string, expected: OrderStatus, status: OrderStatus,
    paymentMethod: string): boolean {
    const current: OrderRecord[] = OrderManager.getOrders();
    const next: OrderRecord[] = [];
    let found: boolean = false;
    for (let index: number = 0; index < current.length; index++) {
      const order: OrderRecord = current[index];
      if (!found && order.id === orderId && order.status === expected) {
        found = true;
        next.push({
          id: order.id,
          createdAt: order.createdAt,
          status: status,
          items: order.items,
          totalAmount: order.totalAmount,
          address: order.address,
          couponId: order.couponId,
          paymentMethod: paymentMethod.length > 0 ? paymentMethod : order.paymentMethod
        });
      } else {
        next.push(order);
      }
    }
    if (found) {
      OrderManager.commit(next);
    }
    return found;
  }

  private static commit(orders: OrderRecord[]): void {
    AppStorage.set<OrderRecord[]>(ORDERS_KEY, orders);
    AppStorage.set<string>(ORDERS_JSON_KEY, JSON.stringify(orders));
    const revision: number = AppStorage.get<number>(ORDER_REVISION_KEY) ?? 0;
    AppStorage.set<number>(ORDER_REVISION_KEY, revision + 1);
  }

  private static restore(): OrderRecord[] {
    const serialized: string = AppStorage.get<string>(ORDERS_JSON_KEY) ?? '';
    if (serialized.length === 0) {
      return OrderManager.initialOrders();
    }
    try {
      const parsed: OrderRecord[] = JSON.parse(serialized) as OrderRecord[];
      return Array.isArray(parsed) ? parsed : [];
    } catch (error) {
      console.error(`Failed to restore orders: ${JSON.stringify(error)}`);
      return [];
    }
  }

  private static nextOrderId(): string {
    const now: Date = new Date();
    const stamp: string = `${now.getFullYear()}${(now.getMonth() + 1).toString().padStart(2, '0')}` +
      `${now.getDate().toString().padStart(2, '0')}${now.getHours().toString().padStart(2, '0')}` +
      `${now.getMinutes().toString().padStart(2, '0')}${now.getSeconds().toString().padStart(2, '0')}`;
    const base: string = `ARK${stamp}`;
    let id: string = base;
    let suffix: number = 1;
    while (OrderManager.getOrder(id) !== undefined) {
      id = `${base}-${suffix++}`;
    }
    return id;
  }

  private static initialOrders(): OrderRecord[] {
    const now: number = Date.now();
    const receiver: string = AppStorage.get<string>('profileNickname') ??
      DEFAULT_SHIPPING_ADDRESS.receiver;
    const address: ShippingAddress = {
      receiver: receiver,
      phone: DEFAULT_SHIPPING_ADDRESS.phone,
      address: DEFAULT_SHIPPING_ADDRESS.address
    };
    return [
      {
        id: 'ARK20261204012',
        createdAt: now - 3600000,
        status: OrderStatus.PENDING_PAYMENT,
        items: [
          {
            productId: 'p005',
            title: '云杉亚麻四件套',
            price: 499,
            image: 'product_bedding.jpg',
            spec: '1.8m 床 · 燕麦色',
            quantity: 1
          },
          {
            productId: 'p004',
            title: '陶杯与晨读灯',
            price: 168,
            image: 'product_lamp.jpg',
            spec: '暖白 · 含 5W 灯泡',
            quantity: 1
          }
        ],
        totalAmount: 667,
        address: address,
        paymentMethod: ''
      },
      {
        id: 'ARK20261203008',
        createdAt: now - 86400000,
        status: OrderStatus.TO_SHIP,
        items: [
          {
            productId: 'p009',
            title: '折叠羊绒针织衫',
            price: 689,
            image: 'product_sweater.jpg',
            spec: '米白 · M 码',
            quantity: 1
          }
        ],
        totalAmount: 689,
        address: address,
        paymentMethod: '支付宝'
      },
      {
        id: 'ARK20261202006',
        createdAt: now - 2 * 86400000,
        status: OrderStatus.SHIPPED,
        items: [
          {
            productId: 'p003',
            title: '极简钢带腕表',
            price: 1280,
            image: 'product_watch.jpg',
            spec: '银色 · 40mm',
            quantity: 1
          }
        ],
        totalAmount: 1280,
        address: address,
        paymentMethod: '微信支付'
      },
      {
        id: 'ARK20261128003',
        createdAt: now - 6 * 86400000,
        status: OrderStatus.COMPLETED,
        items: [
          {
            productId: 'p006',
            title: '晨雾手冲套装',
            price: 268,
            image: 'favorite_coffee.jpg',
            spec: '白色 · 1 件',
            quantity: 1
          }
        ],
        totalAmount: 268,
        address: address,
        paymentMethod: '支付宝'
      }
    ];
  }
}
