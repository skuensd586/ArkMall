export enum OrderStatus {
  PENDING_PAYMENT = 'pending_payment',
  TO_SHIP = 'to_ship',
  SHIPPED = 'shipped',
  COMPLETED = 'completed'
}

export interface ShippingAddress {
  receiver: string;
  phone: string;
  address: string;
}

export interface OrderItemSnapshot {
  productId: string;
  title: string;
  price: number;
  image: string;
  spec: string;
  quantity: number;
}

export interface OrderRecord {
  id: string;
  createdAt: number;
  status: OrderStatus;
  items: OrderItemSnapshot[];
  totalAmount: number;
  address: ShippingAddress;
  paymentMethod: string;
  couponId?: string;
}

export const DEFAULT_SHIPPING_ADDRESS: ShippingAddress = {
  receiver: '林小满',
  phone: '138 0000 0000',
  address: '上海市徐汇区漕溪北路 88 号 12 楼'
};
