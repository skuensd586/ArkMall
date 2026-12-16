import { OrderRecord } from './Order';

export interface Coupon {
  id: string;
  title: string;
  threshold: number;
  amount: number;
  expires: number;
}

export class CouponWallet {
  public static all(): Coupon[] {
    const start: number = AppStorage.get<number>('couponStart') ?? Date.now();
    const day: number = 86400000;
    return [
      { id: 'mall120', title: '全场满减券', threshold: 1000, amount: 120, expires: start + 30 * day },
      { id: 'mall50', title: '精选购物券', threshold: 500, amount: 50, expires: start + 14 * day },
      { id: 'mall20', title: '新人专享券', threshold: 199, amount: 20, expires: start + 7 * day },
      { id: 'past', title: '限时购物券', threshold: 299, amount: 30, expires: start - day }
    ];
  }

  public static status(coupon: Coupon): number {
    const orders: OrderRecord[] = AppStorage.get<OrderRecord[]>('orders') ?? [];
    if (orders.some((order: OrderRecord) => order.couponId === coupon.id)) {
      return 1;
    }
    return coupon.expires <= Date.now() ? 2 : 0;
  }

  public static count(): number {
    return CouponWallet.all().filter((coupon: Coupon) => CouponWallet.status(coupon) === 0).length;
  }

  public static eligible(subtotal: number, choice: string): Coupon | undefined {
    return CouponWallet.all().find((coupon: Coupon) =>
      (choice === 'auto' || choice === coupon.id) && subtotal >= coupon.threshold && CouponWallet.status(coupon) === 0);
  }
}
