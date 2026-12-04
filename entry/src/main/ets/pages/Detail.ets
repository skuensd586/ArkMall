import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { BrowseHistoryManager } from '../viewmodel/BrowseHistoryManager';
import { CartManager } from '../viewmodel/CartManager';
import { FavoriteManager } from '../viewmodel/FavoriteManager';
import { MOCK_PRODUCTS } from '../viewmodel/MockData';
import { Product } from '../viewmodel/Product';

class DetailParams {
  public productId: string = '';
  public sourceTab: string = 'home';
}

@Entry
@Component
struct Detail {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @StorageLink('cartTotalCount') cartTotalCount: number = 0;
  @StorageLink('cartRevision') @Watch('onCartRevisionChanged') cartRevision: number = 0;
  @StorageLink('favoriteRevision') @Watch('onFavoriteRevisionChanged') favoriteRevision: number = 0;
  @State product: Product = MOCK_PRODUCTS[4];
  @State quantity: number = 1;
  @State addedToCart: boolean = false;
  @State isFavorite: boolean = false;
  @State sourceTab: string = 'home';

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  onPageShow(): void {
    const params: DetailParams = this.getUIContext().getRouter().getParams() as DetailParams;
    if (params !== undefined && params.productId.length > 0) {
      this.sourceTab = params.sourceTab;
      const found: Product | undefined = this.findProduct(params.productId);
      if (found !== undefined) {
        this.product = found;
      }
    }
    this.syncAddedState();
    this.syncFavoriteState();
    BrowseHistoryManager.record(this.product.id);
  }

  onCartRevisionChanged(): void {
    this.syncAddedState();
  }

  onFavoriteRevisionChanged(): void {
    this.syncFavoriteState();
  }

  private syncAddedState(): void {
    const items = CartManager.getItems();
    const productId: string = this.product.id;
    let found: boolean = false;
    for (let index: number = 0; index < items.length; index++) {
      if (items[index].productId === productId) {
        found = true;
        break;
      }
    }
    this.addedToCart = found;
  }

  private syncFavoriteState(): void {
    this.isFavorite = FavoriteManager.isFavorite(this.product.id);
  }

  private findProduct(productId: string): Product | undefined {
    for (let index: number = 0; index < MOCK_PRODUCTS.length; index++) {
      if (MOCK_PRODUCTS[index].id === productId) {
        return MOCK_PRODUCTS[index];
      }
    }
    return undefined;
  }

  private galleryImages(): string[] {
    const images: string[] = [this.product.image];
    for (let index: number = 0; index < MOCK_PRODUCTS.length && images.length < 5; index++) {
      const image: string = MOCK_PRODUCTS[index].image;
      if (images.indexOf(image) < 0) {
        images.push(image);
      }
    }
    return images;
  }

  private formatPrice(price: number): string {
    const value: string = Math.round(price).toString();
    if (value.length <= 3) {
      return value;
    }
    return `${value.slice(0, value.length - 3)},${value.slice(value.length - 3)}`;
  }

  private changeQuantity(delta: number): void {
    const next: number = this.quantity + delta;
    if (next > 100) {
      this.showToast('单件最多购买 100 件');
      return;
    }
    if (next < 1) {
      this.showToast('购买数量最少为 1 件');
      return;
    }
    this.quantity = next;
  }

  private goBack(): void {
    if (this.sourceTab === 'home') {
      AppStorage.setOrCreate<number>('mainTabIndex', 0);
    } else if (this.sourceTab === 'category') {
      AppStorage.setOrCreate<number>('mainTabIndex', 1);
    } else if (this.sourceTab === 'cart') {
      AppStorage.setOrCreate<number>('mainTabIndex', 2);
    }
    this.getUIContext().getRouter().back();
  }

  private openCart(): void {
    AppStorage.setOrCreate<number>('mainTabIndex', 2);
    this.getUIContext().getRouter().back({ url: 'pages/Index' });
  }

  private addToCart(): void {
    const added: boolean = CartManager.addProduct(this.product, this.quantity);
    if (added) {
      this.addedToCart = true;
    }
    this.showToast(added ? '添加成功' : '该商品最多加入 100 件');
  }

  private toggleFavorite(): void {
    const added: boolean = FavoriteManager.toggle(this.product.id);
    this.isFavorite = added;
    this.showToast(added ? '已收藏' : '已取消收藏');
  }

  private showToast(message: string): void {
    try {
      this.getUIContext().getPromptAction().showToast({
        message: message
      });
    } catch (error) {
      console.error(`Failed to show toast: ${JSON.stringify(error)}`);
    }
  }

  @Builder
  private iconButton(icon: Resource, label: string, selected: boolean = false) {
    Row() {
      SymbolGlyph(icon)
        .fontSize(22)
        .fontColor([selected ? '#D93B32' : this.theme().ink])
    }
    .width(44)
    .height(44)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(selected ? '#FFF2F0' : this.theme().surface)
    .borderWidth(1)
    .borderColor(selected ? '#D93B32' : this.theme().line)
    .borderRadius(12)
    .accessibilityText(label)
  }

  @Builder
  private serviceItem(icon: Resource, label: string) {
    Row({ space: 5 }) {
      SymbolGlyph(icon)
        .fontSize(15)
        .fontColor([this.theme().brandDeep])
      Text(label)
        .fontSize(11)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.theme().ink)
    }
    .layoutWeight(1)
    .height(42)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  private buyBar() {
    Row({ space: 10 }) {
      Stack({ alignContent: Alignment.TopEnd }) {
        Row() {
          SymbolGlyph($r('sys.symbol.cart'))
            .fontSize(22)
            .fontColor([this.theme().ink])
        }
        .width(52)
        .height(52)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.theme().surface)
        .borderWidth(1)
        .borderColor(this.theme().line)
        .borderRadius(14)
        .onClick(() => {
          this.openCart();
        })

        if (this.cartTotalCount > 0) {
          Text(this.cartTotalCount.toString())
            .width(17)
            .height(17)
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().onBrand)
            .textAlign(TextAlign.Center)
            .lineHeight(13)
            .backgroundColor(this.theme().brandDeep)
            .borderWidth(1.5)
            .borderColor(this.theme().tabBar)
            .borderRadius(9)
            .offset({ x: 4, y: -4 })
        }
      }

      Row() {
        Text(this.addedToCart ? '已加入购物车' : '加入购物车')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.addedToCart ? this.theme().brandDeep : this.theme().onBrand)
      }
      .layoutWeight(1)
      .height(52)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.addedToCart ? this.theme().brandSoft : this.theme().brandDeep)
      .borderWidth(this.addedToCart ? 1 : 0)
      .borderColor(this.theme().brand)
      .borderRadius(26)
      .onClick(() => {
        this.addToCart();
      })
    }
    .width('100%')
    .height(76)
    .padding({ left: 12, right: 12, top: 12, bottom: 12 })
    .backgroundColor(this.theme().tabBar)
    .borderWidth({ top: 1 })
    .borderColor(this.theme().line)
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          Row() {
            Row() {
              this.iconButton($r('sys.symbol.chevron_left'), '返回')
            }
            .onClick(() => {
              this.goBack();
            })

            Blank()

            Row({ space: 8 }) {
              Row() {
                SymbolGlyph(this.isFavorite ? $r('sys.symbol.heart_fill') : $r('sys.symbol.heart'))
                  .fontSize(22)
                  .fontColor([this.isFavorite ? '#D93B32' : this.theme().ink])
              }
              .width(44)
              .height(44)
              .justifyContent(FlexAlign.Center)
              .backgroundColor(this.isFavorite ? '#FFF2F0' : this.theme().surface)
              .borderWidth(1)
              .borderColor(this.isFavorite ? '#D93B32' : this.theme().line)
              .borderRadius(12)
              .accessibilityText('收藏')
              .onClick(() => {
                this.toggleFavorite();
              })
            }
          }
          .width('100%')
          .height(54)
          .padding({ left: 20, right: 20 })
          .alignItems(VerticalAlign.Center)

          Column() {
            Swiper() {
              ForEach(this.galleryImages(), (image: string) => {
                Image($rawfile(image))
                  .width('100%')
                  .height('100%')
                  .objectFit(ImageFit.Cover)
              }, (image: string, index: number) => `${image}-${index}`)
            }
            .width('100%')
            .height(350)
            .indicator(new DotIndicator()
              .bottom(8)
              .itemWidth(5)
              .itemHeight(5)
              .selectedItemWidth(14)
              .selectedItemHeight(5)
              .color(this.theme().track)
              .selectedColor(this.theme().brandDeep))
            .borderRadius(16)
            .clip(true)
          }
          .width('100%')
          .padding({ left: 20, right: 20 })
          .margin({ top: 6 })

          Column() {
            Row({ space: 9 }) {
              Text() {
                Span('¥')
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().brandDeep)
                Span(this.formatPrice(this.product.price))
                  .fontSize(34)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().brandDeep)
              }

              Text(`¥${this.formatPrice(this.product.originalPrice)}`)
                .fontSize(12)
                .fontColor(this.theme().muted)
                .decoration({
                  type: TextDecorationType.LineThrough,
                  color: this.theme().muted
                })

              Text(this.product.discount.length > 0 ? this.product.discount : '限时价')
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().brandDeep)
            }
            .width('100%')
            .alignItems(VerticalAlign.Bottom)

            Text(this.product.title)
              .width('100%')
              .margin({ top: 12 })
              .fontSize(22)
              .fontWeight(FontWeight.Normal)
              .fontColor(this.theme().ink)
              .fontFamily(DISPLAY_FONT_FAMILY)

            Text(`${this.product.category} · ${this.product.rating} 分 · ${this.product.salesText}`)
              .width('100%')
              .margin({ top: 7 })
              .fontSize(12)
              .fontColor(this.theme().muted)
          }
          .width('100%')
          .padding({ left: 20, right: 20 })
          .margin({ top: 14 })
          .alignItems(HorizontalAlign.Start)

          Row() {
            Row() {
              this.serviceItem($r('sys.symbol.checkmark_shield'), '正品保障')
              this.serviceItem($r('sys.symbol.truck_box_fill'), '次日达')
              this.serviceItem($r('sys.symbol.arrow_counterclockwise'), '7 天无理由')
            }
            .width('100%')
            .height(46)
            .backgroundColor(this.theme().surface)
            .borderWidth(1)
            .borderColor(this.theme().line)
            .borderRadius(12)
          }
          .width('100%')
          .padding({ left: 20, right: 20 })
          .margin({ top: 14 })

          Row() {
            Row() {
              Column({ space: 3 }) {
                Text('购买数量')
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().ink)
                Text('单件限购 100 件')
                  .fontSize(11)
                  .fontColor(this.theme().muted)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              Row() {
                Row() {
                  Text('−')
                    .fontSize(17)
                    .fontColor(this.quantity > 1 ? this.theme().ink : this.theme().disabled)
                }
                .width(34)
                .height(34)
                .justifyContent(FlexAlign.Center)
                .onClick(() => {
                  this.changeQuantity(-1);
                })

                Text(this.quantity.toString())
                  .width(30)
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().ink)
                  .textAlign(TextAlign.Center)

                Row() {
                  Text('+')
                    .fontSize(17)
                    .fontColor(this.quantity < 100 ? this.theme().ink : this.theme().disabled)
                }
                .width(34)
                .height(34)
                .justifyContent(FlexAlign.Center)
                .onClick(() => {
                  this.changeQuantity(1);
                })
              }
              .height(34)
              .backgroundColor(this.theme().sunken)
              .borderWidth(1)
              .borderColor(this.theme().line)
              .borderRadius(9)
            }
            .width('100%')
            .height(72)
            .padding({ left: 14, right: 10 })
            .backgroundColor(this.theme().surface)
            .borderWidth(1)
            .borderColor(this.theme().line)
            .borderRadius(14)
          }
          .width('100%')
          .padding({ left: 20, right: 20 })
          .margin({ top: 14 })

          Row() {
            Row() {
              Text('顺丰包邮 · 上海市徐汇区预计 12 月 5 日送达')
                .fontSize(12)
                .fontColor(this.theme().textBody)
            }
            .width('100%')
            .height(44)
            .padding({ left: 14, right: 14 })
            .backgroundColor(this.theme().brandSoft)
            .borderRadius(12)
          }
          .width('100%')
          .padding({ left: 20, right: 20 })
          .margin({ top: 14, bottom: 16 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      this.buyBar()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.theme().pageBackground)
  }
}
