import { MOCK_PRODUCTS } from './MockData';
import { Product } from './Product';

export interface HistoryEntry {
  productId: string;
  viewedAt: number;
}

export const HISTORY_ENTRIES_KEY: string = 'historyEntries';
export const HISTORY_ENTRIES_JSON_KEY: string = 'historyEntriesJson';
export const HISTORY_REVISION_KEY: string = 'historyRevision';

export class BrowseHistoryManager {
  public static initialize(): void {
    const restored: HistoryEntry[] = BrowseHistoryManager.restore();
    AppStorage.setOrCreate<HistoryEntry[]>(HISTORY_ENTRIES_KEY, restored);
    AppStorage.setOrCreate<string>(HISTORY_ENTRIES_JSON_KEY, JSON.stringify(restored));
    AppStorage.setOrCreate<number>(HISTORY_REVISION_KEY, 0);
  }

  public static getEntries(): HistoryEntry[] {
    return AppStorage.get<HistoryEntry[]>(HISTORY_ENTRIES_KEY) ?? [];
  }

  public static getCount(): number {
    return BrowseHistoryManager.getEntries().length;
  }

  public static record(productId: string): void {
    const current: HistoryEntry[] = BrowseHistoryManager.getEntries();
    const next: HistoryEntry[] = [{ productId: productId, viewedAt: Date.now() }];
    for (let index: number = 0; index < current.length && next.length < 50; index++) {
      if (current[index].productId !== productId) {
        next.push({
          productId: current[index].productId,
          viewedAt: current[index].viewedAt
        });
      }
    }
    BrowseHistoryManager.commit(next);
  }

  public static findProduct(productId: string): Product | undefined {
    for (let index: number = 0; index < MOCK_PRODUCTS.length; index++) {
      if (MOCK_PRODUCTS[index].id === productId) {
        return MOCK_PRODUCTS[index];
      }
    }
    return undefined;
  }

  public static relativeTime(timestamp: number): string {
    const diff: number = Math.max(0, Date.now() - timestamp);
    const minutes: number = Math.floor(diff / 60000);
    if (minutes < 60) {
      return `${Math.max(1, minutes)} 分钟前`;
    }
    const hours: number = Math.floor(minutes / 60);
    if (hours < 24) {
      return `${hours} 小时前`;
    }
    return `${Math.floor(hours / 24)} 天前`;
  }

  private static commit(entries: HistoryEntry[]): void {
    AppStorage.set<HistoryEntry[]>(HISTORY_ENTRIES_KEY, entries);
    AppStorage.set<string>(HISTORY_ENTRIES_JSON_KEY, JSON.stringify(entries));
    const revision: number = AppStorage.get<number>(HISTORY_REVISION_KEY) ?? 0;
    AppStorage.set<number>(HISTORY_REVISION_KEY, revision + 1);
  }

  private static restore(): HistoryEntry[] {
    const serialized: string = AppStorage.get<string>(HISTORY_ENTRIES_JSON_KEY) ?? '';
    if (serialized.length === 0) {
      return BrowseHistoryManager.initialEntries();
    }
    try {
      const parsed: HistoryEntry[] = JSON.parse(serialized) as HistoryEntry[];
      return Array.isArray(parsed) ? parsed : [];
    } catch (error) {
      console.error(`Failed to restore history: ${JSON.stringify(error)}`);
      return [];
    }
  }

  private static initialEntries(): HistoryEntry[] {
    const now: number = Date.now();
    return [
      { productId: 'p003', viewedAt: now - 2 * 3600000 },
      { productId: 'p001', viewedAt: now - 5 * 3600000 },
      { productId: 'p004', viewedAt: now - 26 * 3600000 },
      { productId: 'p006', viewedAt: now - 30 * 3600000 },
      { productId: 'p005', viewedAt: now - 34 * 3600000 }
    ];
  }
}
