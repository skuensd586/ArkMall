import { router } from '@kit.ArkUI';
import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { FavoriteManager } from '../viewmodel/FavoriteManager';
import { Product } from '../viewmodel/Product';

const FAVORITE_CARD_HEIGHT: number = 266;

@Entry
@Component
struct Favorites {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @StorageLink('favoriteRevision') @Watch('refreshFavorites') favoriteRevision: number = 0;
  @State products: Product[] = [];

  aboutToAppear(): void {
    this.refreshFavorites();
  }

  private refreshFavorites(): void {
    this.products = FavoriteManager.getProducts();
  }

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  private gridHeight(): number {
    const rows: number = Math.ceil(this.products.length / 2);
    return Math.max(0, rows * FAVORITE_CARD_HEIGHT + Math.max(0, rows - 1) * 14);
  }

  private formatPrice(price: number): string {
    const value: string = Math.round(price).toString();
    if (value.length <= 3) {
      return value;
    }
    return `${value.slice(0, value.length - 3)},${value.slice(value.length - 3)}`;
  }

  private openDetail(product: Product): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/Detail',
      params: {
        productId: product.id,
        sourceTab: 'favorites'
      }
    }, router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open detail: ${error.code} ${error.message}`);
      }
    });
  }

  private removeFavorite(product: Product): void {
    FavoriteManager.remove(product.id);
    try {
      this.getUIContext().getPromptAction().showToast({
        message: '已取消收藏'
      });
    } catch (error) {
      console.error(`Failed to show toast: ${JSON.stringify(error)}`);
    }
  }

  @Builder
  private favoriteCard(product: Product) {
    Column() {
      Image($rawfile(product.image))
        .width('100%')
        .height(165)
        .objectFit(ImageFit.Cover)
        .onClick(() => {
          this.openDetail(product);
        })

      Text(product.title)
        .width('100%')
        .padding({ left: 12, right: 12 })
        .margin({ top: 10 })
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme().ink)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .onClick(() => {
          this.openDetail(product);
        })

      Text(`${product.rating} 分 · ${product.salesText}`)
        .width('100%')
        .padding({ left: 12, right: 12 })
        .margin({ top: 3 })
        .fontSize(10)
        .fontColor(this.theme().muted)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Row() {
        Text() {
          Span('¥')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().brandDeep)
          Span(this.formatPrice(product.price))
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().brandDeep)
        }
        .layoutWeight(1)

        Row() {
          SymbolGlyph($r('sys.symbol.heart_fill'))
            .fontSize(18)
            .fontColor(['#D93B32'])
        }
        .width(32)
        .height(32)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#FFF2F0')
        .borderRadius(16)
        .onClick(() => {
          this.removeFavorite(product);
        })
        .accessibilityText('取消收藏')
      }
      .width('100%')
      .padding({ left: 12, right: 10 })
      .margin({ top: 8 })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .height(FAVORITE_CARD_HEIGHT)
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
        SymbolGlyph($r('sys.symbol.heart'))
          .fontSize(46)
          .fontColor([this.theme().brandDeep])
      }
      Text('还没有收藏')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme().ink)
        .fontFamily(DISPLAY_FONT_FAMILY)
      Text('在商品详情点亮小爱心\n喜欢的商品会出现在这里')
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
        this.getUIContext().getRouter().back();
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
            Text('FAVORITES')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
              .letterSpacing(1.6)
            Text('我的收藏')
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().ink)
              .fontFamily(DISPLAY_FONT_FAMILY)
              .lineHeight(29)
          }
          .alignItems(HorizontalAlign.Start)
          Blank()
          Text(`${this.products.length} 件`)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().brandDeep)
        }
        .width('100%')
        .padding({ top: 4 })
        .alignItems(VerticalAlign.Bottom)

        if (this.products.length > 0) {
          Grid() {
            ForEach(this.products, (product: Product) => {
              GridItem() {
                this.favoriteCard(product)
              }
              .height(FAVORITE_CARD_HEIGHT)
            }, (product: Product) => `favorite-${product.id}`)
          }
          .width('100%')
          .height(this.gridHeight())
          .columnsTemplate('1fr 1fr')
          .columnsGap(12)
          .rowsGap(14)
          .scrollBar(BarState.Off)
          .enableScrollInteraction(false)
          .margin({ top: 14 })
        } else {
          this.emptyState()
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
