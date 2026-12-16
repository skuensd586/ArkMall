import { OrderRecord } from './Order';
import { OrderManager } from './OrderManager';

export interface Notice {
  id: string;
  kind: string;
  title: string;
  body: string;
  orderId: string;
}

export function notices(orders: OrderRecord[]): Notice[] {
  const items: Notice[] = orders.map((order: OrderRecord): Notice => {
    return {
      id: `${order.id}-${order.status}`,
      kind: '订单',
      title: `订单${OrderManager.statusLabel(order.status)}`,
      body: `${order.items[0].title} · ¥${order.totalAmount}\n${order.id}`,
      orderId: order.id
    };
  });
  items.push({ id: 'sale', kind: '活动', title: '今日闪购已开启', body: '每日 24 点结束，查看本场限时优惠。', orderId: '' });
  items.push({ id: 'settings', kind: '系统', title: '试试暗夜青柠', body: '在设置中切换商城配色，选择喜欢的浏览风格。', orderId: '' });
  return items;
}

export function readNoticeIds(raw: string): string[] {
  try {
    const ids: string[] = JSON.parse(raw) as string[];
    return Array.isArray(ids) ? ids : [];
  } catch (error) {
    return [];
  }
}
