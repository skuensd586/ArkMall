import { router } from '@kit.ArkUI';
import { BrowseHistoryManager, HistoryEntry } from '../viewmodel/BrowseHistoryManager';
import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { Product } from '../viewmodel/Product';

interface DisplayHistoryEntry {
  product: Product;
  entry: HistoryEntry;
}

@Entry
@Component
struct History {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @StorageLink('historyRevision') @Watch('refreshHistory') historyRevision: number = 0;
  @State todayItems: DisplayHistoryEntry[] = [];
  @State yesterdayItems: DisplayHistoryEntry[] = [];
  @State earlierItems: DisplayHistoryEntry[] = [];

  aboutToAppear(): void {
    this.refreshHistory();
  }

  private refreshHistory(): void {
    const today: DisplayHistoryEntry[] = [];
    const yesterday: DisplayHistoryEntry[] = [];
    const earlier: DisplayHistoryEntry[] = [];
    const entries: HistoryEntry[] = BrowseHistoryManager.getEntries();
    const now: Date = new Date();
    const dayStart: number = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
    const yesterdayStart: number = dayStart - 24 * 3600000;
    for (let index: number = 0; index < entries.length; index++) {
      const product: Product | undefined = BrowseHistoryManager.findProduct(entries[index].productId);
      if (product !== undefined) {
        const item: DisplayHistoryEntry = { product: product, entry: entries[index] };
        if (entries[index].viewedAt >= dayStart) {
          today.push(item);
        } else if (entries[index].viewedAt >= yesterdayStart) {
          yesterday.push(item);
        } else {
          earlier.push(item);
        }
      }
    }
    this.todayItems = today;
    this.yesterdayItems = yesterday;
    this.earlierItems = earlier;
  }

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  private openDetail(product: Product): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/Detail',
      params: {
        productId: product.id,
        sourceTab: 'history'
      }
    }, router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open detail: ${error.code} ${error.message}`);
      }
    });
  }

  private formatPrice(price: number): string {
    const value: string = Math.round(price).toString();
    if (value.length <= 3) {
      return value;
    }
    return `${value.slice(0, value.length - 3)},${value.slice(value.length - 3)}`;
  }

  private displayTime(timestamp: number): string {
    const date: Date = new Date(timestamp);
    const now: Date = new Date();
    const dayStart: number = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
    const yesterdayStart: number = dayStart - 24 * 3600000;
    const hour: string = date.getHours().toString().padStart(2, '0');
    const minute: string = date.getMinutes().toString().padStart(2, '0');
    if (timestamp >= dayStart) {
      return BrowseHistoryManager.relativeTime(timestamp);
    }
    if (timestamp >= yesterdayStart) {
      return `昨天 ${hour}:${minute}`;
    }
    return `${date.getMonth() + 1}月${date.getDate()}日 ${hour}:${minute}`;
  }

  @Builder
  private historyCard(items: DisplayHistoryEntry[]) {
    Column() {
      ForEach(items, (item: DisplayHistoryEntry, index: number) => {
        Row({ space: 12 }) {
          Image($rawfile(item.product.image))
            .width(64)
            .height(64)
            .objectFit(ImageFit.Cover)
            .borderRadius(10)

          Column({ space: 4 }) {
            Text(item.product.title)
              .width('100%')
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().ink)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(`${item.product.category} · ${item.product.rating} 分`)
              .width('100%')
              .fontSize(10)
              .fontColor(this.theme().muted)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          Column({ space: 4 }) {
            Text(`¥${this.formatPrice(item.product.price)}`)
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
            Text(this.displayTime(item.entry.viewedAt))
              .fontSize(10)
              .fontColor(this.theme().muted)
          }
          .alignItems(HorizontalAlign.End)
        }
        .width('100%')
        .height(88)
        .padding({ left: 14, right: 14 })
        .borderWidth(index > 0 ? { top: 1 } : 0)
        .borderColor(this.theme().line)
        .onClick(() => {
          this.openDetail(item.product);
        })
      }, (item: DisplayHistoryEntry) => `history-${item.product.id}-${item.entry.viewedAt}`)
    }
    .width('100%')
    .backgroundColor(this.theme().surface)
    .borderWidth(1)
    .borderColor(this.theme().line)
    .borderRadius(14)
    .clip(true)
  }

  @Builder
  private emptyState() {
    Column({ space: 10 }) {
      Stack({ alignContent: Alignment.Center }) {
        Circle()
          .width(112)
          .height(112)
          .fill(this.theme().brandSoft)
        SymbolGlyph($r('sys.symbol.clock'))
          .fontSize(46)
          .fontColor([this.theme().brandDeep])
      }
      Text('还没有浏览记录')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme().ink)
        .fontFamily(DISPLAY_FONT_FAMILY)
      Text('看过的商品会自动记在这里\n方便你回头再找')
        .fontSize(12)
        .lineHeight(19)
        .fontColor(this.theme().muted)
        .textAlign(TextAlign.Center)
      Row() {
        Text('去逛逛')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().onBrand)
      }
      .height(48)
      .padding({ left: 30, right: 30 })
      .margin({ top: 8 })
      .backgroundColor(this.theme().brandDeep)
      .borderRadius(24)
      .onClick(() => {
        AppStorage.setOrCreate<number>('mainTabIndex', 0);
        this.getUIContext().getRouter().back({ url: 'pages/Index' });
      })
    }
    .width('100%')
    .height(420)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Row() {
            SymbolGlyph($r('sys.symbol.chevron_left'))
              .fontSize(22)
              .fontColor([this.theme().ink])
          }
          .width(44)
          .height(44)
          .justifyContent(FlexAlign.Center)
          .backgroundColor(this.theme().surface)
          .borderWidth(1)
          .borderColor(this.theme().line)
          .borderRadius(12)
          .accessibilityText('返回')
          .onClick(() => {
            this.getUIContext().getRouter().back();
          })
        }
        .width('100%')
        .height(52)
        .padding({ top: 6 })

        Row() {
          Column({ space: 5 }) {
            Text('HISTORY')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
              .letterSpacing(1.6)
            Text('浏览历史')
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().ink)
              .fontFamily(DISPLAY_FONT_FAMILY)
              .lineHeight(29)
          }
          .alignItems(HorizontalAlign.Start)
          Blank()
          Text(`${this.todayItems.length + this.yesterdayItems.length + this.earlierItems.length} 件`)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().brandDeep)
        }
        .width('100%')
        .padding({ top: 4 })
        .alignItems(VerticalAlign.Bottom)

        if (this.todayItems.length === 0 && this.yesterdayItems.length === 0 &&
          this.earlierItems.length === 0) {
          this.emptyState()
        } else {
          if (this.todayItems.length > 0) {
            Text('今天')
              .width('100%')
              .margin({ top: 18 })
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().muted)
            Column() {
              this.historyCard(this.todayItems)
            }
            .margin({ top: 10 })
          }

          if (this.yesterdayItems.length > 0) {
            Text('昨天')
              .width('100%')
              .margin({ top: 18 })
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().muted)
            Column() {
              this.historyCard(this.yesterdayItems)
            }
            .margin({ top: 10 })
          }

          if (this.earlierItems.length > 0) {
            Text('更早')
              .width('100%')
              .margin({ top: 18 })
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().muted)
            Column() {
              this.historyCard(this.earlierItems)
            }
            .margin({ top: 10 })
          }
        }
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 30 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .backgroundColor(this.theme().pageBackground)
  }
}
