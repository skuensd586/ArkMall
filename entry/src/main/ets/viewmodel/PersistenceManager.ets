export class PersistenceManager {
  public static initialize(): void {
    PersistentStorage.persistProp<boolean>('isDarkMode', false);
    PersistentStorage.persistProp<string>('cartItemsJson', '');
    PersistentStorage.persistProp<string>('profileNickname', '林小满');
    PersistentStorage.persistProp<number>('profileAvatarIndex', 0);
    PersistentStorage.persistProp<string>('favoriteItemsJson', '["p002","p008","p006","p009"]');
    PersistentStorage.persistProp<string>('historyEntriesJson', '');
    PersistentStorage.persistProp<string>('ordersJson', '');
    PersistentStorage.persistProp<string>('addressesJson', '');
    PersistentStorage.persistProp<number>('couponStart', Date.now());
    PersistentStorage.persistProp<string>('searchHistoryJson', '[]');
    PersistentStorage.persistProp<string>('readMessagesJson', '[]');
  }
}
