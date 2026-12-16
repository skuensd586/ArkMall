import { DEFAULT_SHIPPING_ADDRESS, ShippingAddress } from './Order';

export interface SavedAddress extends ShippingAddress {
  id: string;
}

export class AddressBook {
  public static entries(): SavedAddress[] {
    const raw: string = AppStorage.get<string>('addressesJson') ?? '';
    if (raw.length > 0) {
      try {
        const entries: SavedAddress[] = JSON.parse(raw) as SavedAddress[];
        if (Array.isArray(entries)) {
          return entries;
        }
      } catch (error) {
        console.error('Failed to read addresses');
      }
    }
    return [
      { id: 'home', receiver: DEFAULT_SHIPPING_ADDRESS.receiver, phone: DEFAULT_SHIPPING_ADDRESS.phone,
        address: DEFAULT_SHIPPING_ADDRESS.address },
      { id: 'office', receiver: '林小满', phone: '138 0000 0000', address: '上海市浦东新区世纪大道 100 号 8 楼' }
    ];
  }

  public static current(): SavedAddress | undefined {
    const entries: SavedAddress[] = AddressBook.entries();
    const id: string = AppStorage.get<string>('checkoutAddressId') ?? '';
    return entries.find((item: SavedAddress) => item.id === id) ?? entries[0];
  }

  public static save(item: SavedAddress, makeDefault: boolean): void {
    const entries: SavedAddress[] = AddressBook.entries();
    const index: number = entries.findIndex((entry: SavedAddress) => entry.id === item.id);
    if (index >= 0) {
      entries.splice(index, 1);
    }
    if (makeDefault || index === 0) {
      entries.unshift(item);
    } else if (index > 0) {
      entries.splice(index, 0, item);
    } else {
      entries.push(item);
    }
    AppStorage.set<string>('addressesJson', JSON.stringify(entries));
  }

  public static remove(id: string): void {
    const entries: SavedAddress[] = AddressBook.entries().filter((entry: SavedAddress) => entry.id !== id);
    AppStorage.set<string>('addressesJson', JSON.stringify(entries));
    if (AppStorage.get<string>('checkoutAddressId') === id) {
      AppStorage.setOrCreate<string>('checkoutAddressId', '');
    }
  }
}
