export class PersistenceManager {
  public static initialize(): void {
    PersistentStorage.persistProp<string>('cartItemsJson', '');
    PersistentStorage.persistProp<string>('profileNickname', '林小满');
    PersistentStorage.persistProp<number>('profileAvatarIndex', 0);
  }
}
