import { listingPrice, variantImage } from '../common/ProductPresentation';
import { router } from '@kit.ArkUI';
import { ThemeColors, resolveTheme } from '../common/Theme';
import { variantSheet } from './VariantPicker';
import { FavoriteManager } from '../viewmodel/FavoriteManager';
import { EMPTY_PRODUCT, Product } from '../viewmodel/Product';

@Reusable
@Component
export struct GoodsCard {
  @Prop product: Product = EMPTY_PRODUCT;
  @Prop preferredSpec: string = '';
  @Prop matchedSpecs: string[] = [];
  @Prop flashMode: boolean = false;
  @Prop compact: boolean = false;
  @Prop sourceTab: string = 'home';
  @Prop favoriteAction: boolean = false;
  @StorageLink('isDarkMode') isDarkMode: boolean = false;

  @State showPicker: boolean = false;

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  private displayPrice(): string {
    return this.matchedSpecs.length > 0 ? listingPrice(this.product, this.matchedSpecs) : listingPrice(this.product);
  }

  private formatPrice(price: number): string {
    const value: string = price.toString();
    if (value.length <= 3) {
      return value;
    }
    return `${value.slice(0, value.length - 3)},${value.slice(value.length - 3)}`;
  }

  private openDetail(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/Detail',
      params: {
        productId: this.product.id,
        spec: this.preferredSpec,
        sourceTab: this.sourceTab
      }
    }, this.sourceTab === 'related' ? router.RouterMode.Standard : router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open detail: ${error.code} ${error.message}`);
      }
    });
  }

  @Builder
  private picker() {
    variantSheet(this.product, this.preferredSpec, 1, () => {
      this.showPicker = false;
      this.getUIContext().getPromptAction().showToast({ message: '已加入购物车' });
    })
  }

  private removeFavorite(): void {
    FavoriteManager.remove(this.product.id);
    try {
      this.getUIContext().getPromptAction().showToast({
        message: '已取消收藏'
      });
    } catch (error) {
      console.error(`Failed to show toast: ${JSON.stringify(error)}`);
    }
  }

  build() {
    Column() {
      Stack({ alignContent: Alignment.TopStart }) {
        Image($rawfile(variantImage(this.product, this.preferredSpec)))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)

        if (this.flashMode && this.product.discount.length > 0) {
          Text(this.product.discount)
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().onBrand)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .margin({ left: 8, top: 8 })
            .backgroundColor(this.theme().brandDeep)
            .borderRadius(6)
        } else if (this.product.badge.length > 0) {
          Text(this.product.badge)
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().brandDeep)
            .padding({ left: 7, right: 7, top: 3, bottom: 3 })
            .margin({ left: 8, top: 8 })
            .backgroundColor(this.theme().surface)
            .borderRadius(6)
        }
      }
      .width('100%')
      .height(this.compact ? 120 : undefined)
      .aspectRatio(this.compact ? undefined : 1)
      .backgroundColor(this.theme().sand)
      .clip(true)
      .onClick(() => {
        this.openDetail();
      })

      Text(this.product.title)
        .width('100%')
        .padding({ left: this.flashMode ? 10 : 12, right: this.flashMode ? 10 : 12 })
        .margin({ top: this.compact ? 6 : 10 })
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.theme().ink)
        .lineHeight(17)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .onClick(() => {
          this.openDetail();
        })

      if (this.flashMode) {
        Row({ space: 5 }) {
          Text() {
            Span('¥')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
            Span(this.displayPrice())
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
          }

          Text(`¥${this.formatPrice(this.product.originalPrice)}`)
            .fontSize(10)
            .fontColor(this.theme().muted)
            .decoration({
              type: TextDecorationType.LineThrough,
              color: this.theme().muted
            })
        }
        .width('100%')
        .padding({ left: 10, right: 10 })
        .margin({ top: 3 })
        .alignItems(VerticalAlign.Bottom)

        Stack({ alignContent: Alignment.Start }) {
          Row()
            .width('100%')
            .height(5)
            .backgroundColor(this.theme().track)
            .borderRadius(3)
          Row()
            .width(`${this.product.soldPercent}%`)
            .height(5)
            .backgroundColor(this.theme().brand)
            .borderRadius(3)
        }
        .width('100%')
        .height(5)
        .padding({ left: 10, right: 10 })
        .margin({ top: 6 })

        Text(`已抢 ${this.product.soldPercent}%`)
          .width('100%')
          .padding({ left: 10, right: 10 })
          .margin({ top: 3 })
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.theme().brandDeep)
      } else {
        Text(this.compact ? `${this.product.rating} 分 · ${this.product.salesText}` :
          `${this.product.category} · ${this.product.rating} 分 · ${this.product.salesText}`)
          .width('100%')
          .padding({ left: 12, right: 12 })
          .margin({ top: 2 })
          .fontSize(10)
          .lineHeight(13)
          .fontColor(this.theme().muted)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          if (this.compact) {
            Text(`¥${this.displayPrice()}`)
              .layoutWeight(1)
              .maxLines(1)
              .minFontSize(10)
              .maxFontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
          } else {
            Text() {
              Span('¥')
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().brandDeep)
              Span(this.displayPrice())
                .fontSize(17)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().brandDeep)
            }
            Blank()
          }

          Stack({ alignContent: Alignment.Center }) {
            Row() {
              if (this.favoriteAction) {
                SymbolGlyph($r('sys.symbol.heart_fill'))
                  .fontSize(17)
                  .fontColor([this.theme().brandDeep])
              } else {
                Text('+')
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.theme().brandDeep)
                  .lineHeight(20)
              }
            }
            .width(this.compact ? 28 : 32)
            .height(this.compact ? 28 : 32)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(this.theme().brandSoft)
            .borderRadius(16)
          }
          .width(44)
          .height(44)
          .bindSheet($$this.showPicker, this.picker(), {
            height: 420, backgroundColor: this.theme().surface, dragBar: true, showClose: true
          })
          .accessibilityText(this.favoriteAction ? '取消收藏' : '加入购物车')
          .onClick(() => {
            if (this.favoriteAction) {
              this.removeFavorite();
            } else {
              this.showPicker = true;
            }
          })
        }
        .width('100%')
        .padding({ left: this.compact ? 8 : 12, right: this.compact ? 2 : 6 })
        .alignItems(VerticalAlign.Center)
      }
    }
    .width('100%')
    .height(this.compact ? 206 : undefined)
    .padding({ bottom: this.flashMode ? 10 : (this.compact ? 0 : 6) })
    .backgroundColor(this.theme().surface)
    .borderWidth(1)
    .borderColor(this.theme().line)
    .borderRadius(14)
    .clip(true)
  }
}
