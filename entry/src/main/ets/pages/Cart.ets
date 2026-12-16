import { openPage } from '../common/OpenPage';
import { router } from '@kit.ArkUI';
import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { CartItem, CartManager } from '../viewmodel/CartManager';

@Component
export struct CartPage {
  @StorageLink('couponChoice') couponChoice: string = 'auto';
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @StorageLink('cartRevision') @Watch('onCartRevisionChanged') cartRevision: number = 0;
  @State cartItems: CartItem[] = [];
  @State totalCount: number = 0;
  @State selectedCount: number = 0;
  @State selectedTotal: number = 0;
  @State allSelected: boolean = false;
  @State partiallySelected: boolean = false;
  @State localRevision: number = 0;
  @State editing: boolean = false;

  aboutToAppear(): void {
    this.refreshCart();
  }

  onCartRevisionChanged(): void {
    this.refreshCart();
  }

  private refreshCart(): void {
    this.localRevision++;
    this.cartItems = CartManager.getItems().map((item: CartItem): CartItem => {
      return {
        productId: item.productId,
        title: item.title,
        price: item.price,
        image: item.image,
        spec: item.spec,
        shop: item.shop,
        quantity: item.quantity,
        selected: item.selected
      };
    });

    const selectedItems: CartItem[] = this.cartItems.filter((item: CartItem) => item.selected);
    if (this.cartItems.length === 0) {
      this.editing = false;
    }
    this.totalCount = this.cartItems.reduce((total: number, item: CartItem) => {
      return total + item.quantity;
    }, 0);
    this.selectedCount = selectedItems.reduce((total: number, item: CartItem) => {
      return total + item.quantity;
    }, 0);
    this.selectedTotal = selectedItems.reduce((total: number, item: CartItem) => {
      return total + item.price * item.quantity;
    }, 0);
    this.allSelected = this.cartItems.length > 0 && selectedItems.length === this.cartItems.length;
    this.partiallySelected = selectedItems.length > 0 && !this.allSelected;
  }

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  private formatPrice(price: number): string {
    const value: number = Math.round(price);
    const text: string = value.toString();
    if (text.length <= 3) {
      return text;
    }
    return `${text.slice(0, text.length - 3)},${text.slice(text.length - 3)}`;
  }

  private discount(): number {
    return CartManager.discount(this.selectedTotal, this.couponChoice);
  }

  private payableTotal(): number {
    return CartManager.payableTotal(this.selectedTotal, this.couponChoice);
  }

  private shopNames(): string[] {
    const names: string[] = [];
    const items: CartItem[] = this.cartItems;
    for (let index: number = 0; index < items.length; index++) {
      if (names.indexOf(items[index].shop) < 0) {
        names.push(items[index].shop);
      }
    }
    return names;
  }

  private itemsForShop(shop: string): CartItem[] {
    return this.cartItems.filter((item: CartItem) => item.shop === shop);
  }

  private isShopSelected(shop: string): boolean {
    const items: CartItem[] = this.itemsForShop(shop);
    if (items.length === 0) {
      return false;
    }
    for (let index: number = 0; index < items.length; index++) {
      if (!items[index].selected) {
        return false;
      }
    }
    return true;
  }

  private isShopPartiallySelected(shop: string): boolean {
    const items: CartItem[] = this.itemsForShop(shop);
    let selectedCount: number = 0;
    for (let index: number = 0; index < items.length; index++) {
      if (items[index].selected) {
        selectedCount++;
      }
    }
    return selectedCount > 0 && selectedCount < items.length;
  }

  private shopBadge(shop: string): string {
    return shop === '云杉家居旗舰店' ? '满减' : '包邮';
  }

  private goHome(): void {
    AppStorage.setOrCreate<number>('mainTabIndex', 0);
    AppStorage.setOrCreate<string>('homeScrollTarget', 'featured');
  }

  private setAllSelected(selected: boolean): void {
    CartManager.setAllSelected(selected);
    this.refreshCart();
  }

  private updateItemQuantity(item: CartItem, quantity: number): void {
    if (quantity > 100) {
      this.showToast('单件商品最多 100 件');
      return;
    }
    if (quantity < 1) {
      this.showToast('数量最少为 1 件，如需移除请点击删除');
      return;
    }
    if (!CartManager.updateQuantity(item.productId, quantity, item.spec)) {
      this.showToast('该商品各型号合计最多 100 件');
      return;
    }
    this.refreshCart();
  }

  private setItemSelected(item: CartItem, selected: boolean): void {
    CartManager.setItemSelected(item.productId, selected, item.spec);
    this.refreshCart();
  }

  private setShopSelected(shop: string, selected: boolean): void {
    CartManager.setShopSelected(shop, selected);
    this.refreshCart();
  }

  private showDeletedToast(): void {
    try {
      this.getUIContext().getPromptAction().showToast({
        message: '已删除'
      });
    } catch (error) {
      console.error(`Failed to show toast: ${JSON.stringify(error)}`);
    }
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

  private openDetail(item: CartItem): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/Detail',
      params: {
        productId: item.productId,
        sourceTab: 'cart',
        spec: item.spec
      }
    }, router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open detail: ${error.code} ${error.message}`);
      }
    });
  }

  private openCheckout(): void {
    if (this.selectedCount === 0) {
      this.showToast('请先选择要结算的商品');
      return;
    }
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/ConfirmOrder'
    }, router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open checkout: ${error.code} ${error.message}`);
      }
    });
  }

  private removeItem(item: CartItem): void {
    CartManager.removeProduct(item.productId, item.spec);
    this.refreshCart();
    this.showDeletedToast();
  }

  private removeSelectedItems(): void {
    if (this.selectedCount > 0) {
      CartManager.removeSelected();
      this.refreshCart();
      this.showDeletedToast();
    }
  }

  @Builder
  private shopHeader(shop: string) {
    Row({ space: 8 }) {
      Stack({ alignContent: Alignment.Center }) {
        if (this.isShopPartiallySelected(shop)) {
          Circle()
            .width(22)
            .height(22)
            .fill(this.theme().brandDeep)
          Row()
            .width(10)
            .height(2)
            .backgroundColor(this.theme().onBrand)
            .borderRadius(1)
            .hitTestBehavior(HitTestMode.None)
        } else {
          Checkbox({ name: shop, group: 'cart-shop' })
            .select(this.isShopSelected(shop))
            .selectedColor(this.theme().brandDeep)
            .unselectedColor(this.theme().edge)
            .shape(CheckBoxShape.CIRCLE)
            .mark({
              strokeColor: this.theme().onBrand,
              size: 12,
              strokeWidth: 2
            })
            .width(28)
            .height(28)
            .onChange((selected: boolean) => {
              this.setShopSelected(shop, selected);
            })
        }
      }
      .width(36)
      .height(36)
      .onClick(() => {
        if (this.isShopPartiallySelected(shop)) {
          this.setShopSelected(shop, true);
        }
      })

      Text(shop)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme().ink)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Text(this.shopBadge(shop))
        .fontSize(10)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme().brandDeep)
        .padding({ left: 7, right: 7, top: 3, bottom: 3 })
        .backgroundColor(this.theme().brandSoft)
        .borderRadius(10)

      Blank()

      SymbolGlyph($r('sys.symbol.chevron_right'))
        .fontSize(14)
        .fontColor([this.theme().muted])
    }
    .width('100%')
    .height(50)
    .padding({ left: 8, right: 12 })
  }

  @Builder
  private quantityStepper(item: CartItem) {
    Row() {
      Row() {
        Text('−')
          .fontSize(17)
          .fontColor(this.theme().ink)
      }
      .width(32)
      .height(32)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.updateItemQuantity(item, item.quantity - 1);
      })
      .accessibilityText('减少数量')

      Text(item.quantity.toString())
        .width(28)
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme().ink)
        .textAlign(TextAlign.Center)

      Row() {
        Text('+')
          .fontSize(17)
          .fontColor(this.theme().ink)
      }
      .width(32)
      .height(32)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.updateItemQuantity(item, item.quantity + 1);
      })
      .accessibilityText('增加数量')
    }
    .height(32)
    .backgroundColor(this.theme().sunken)
    .borderWidth(1)
    .borderColor(this.theme().line)
    .borderRadius(8)
  }

  @Builder
  private cartItemRow(item: CartItem) {
    Row({ space: 7 }) {
      Checkbox({ name: `${item.productId}-${item.spec}`, group: 'cart-item' })
        .select(item.selected)
        .selectedColor(this.theme().brandDeep)
        .unselectedColor(this.theme().edge)
        .shape(CheckBoxShape.CIRCLE)
        .mark({
          strokeColor: this.theme().onBrand,
          size: 12,
          strokeWidth: 2
        })
        .width(28)
        .height(28)
        .onChange((selected: boolean) => {
          this.setItemSelected(item, selected);
        })

      Image($rawfile(item.image))
        .width(82)
        .height(82)
        .objectFit(ImageFit.Cover)
        .borderRadius(10)
        .onClick(() => {
          this.openDetail(item);
        })

      Column() {
        Row({ space: 4 }) {
          Text(item.title)
            .layoutWeight(1)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().ink)
            .fontFamily(DISPLAY_FONT_FAMILY)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .onClick(() => {
              this.openDetail(item);
            })

          Stack({ alignContent: Alignment.Center }) {
            if (this.editing && item.selected) {
              Text('删除')
                .fontSize(10)
                .fontColor(this.theme().brandDeep)
                .accessibilityText(`删除${item.title}`)
            }
          }
          .width(32)
          .height(20)
          .onClick(() => {
            if (this.editing && item.selected) {
              this.removeItem(item);
            }
          })
        }
          .width('100%')

        Text(item.spec)
          .width('100%')
          .margin({ top: 4 })
          .fontSize(10)
          .fontColor(this.theme().muted)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Blank()

        Row() {
          Text() {
            Span('¥')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
            Span(this.formatPrice(item.price * item.quantity))
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
          }

          Blank()

          this.quantityStepper(item)
        }
        .width('100%')
        .alignItems(VerticalAlign.Bottom)
      }
      .layoutWeight(1)
      .height(82)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height(108)
    .padding({ left: 8, right: 12 })
    .borderWidth({ bottom: 1 })
    .borderColor(this.theme().line)
  }

  @Builder
  private shippingStrip() {
    Row({ space: 7 }) {
      SymbolGlyph($r('sys.symbol.truck_box_fill'))
        .fontSize(17)
        .fontColor([this.theme().brandDeep])
      Text('顺丰包邮')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme().brandDeep)
      Text(this.discount() > 0 ? `本单已优惠 ¥${this.discount()}` : '每单可用一张券')
        .fontSize(11)
        .fontColor(this.theme().textSecondary)
      Blank()
      Text('查看优惠')
        .fontSize(11)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme().brandDeep)
      SymbolGlyph($r('sys.symbol.chevron_right'))
        .fontSize(12)
        .fontColor([this.theme().brandDeep])
    }
    .width('100%')
    .height(46)
    .padding({ left: 12, right: 12 })
    .backgroundColor(this.theme().brandSoft)
    .borderRadius(12)
    .onClick(() => {
      openPage(this.getUIContext(), { url: 'pages/Coupons', params: { choosing: true } });
    })
  }

  @Builder
  private checkoutBar() {
    Row({ space: 8 }) {
      Row({ space: 5 }) {
        Stack({ alignContent: Alignment.Center }) {
          if (this.partiallySelected && !this.allSelected) {
            Circle()
              .width(22)
              .height(22)
              .fill(this.theme().brandDeep)
            Row()
              .width(10)
              .height(2)
              .backgroundColor(this.theme().onBrand)
              .borderRadius(1)
              .hitTestBehavior(HitTestMode.None)
          } else {
            Checkbox({ name: 'cart-select-all', group: 'cart-global' })
              .select(this.allSelected)
              .selectedColor(this.theme().brandDeep)
              .unselectedColor(this.theme().edge)
              .shape(CheckBoxShape.CIRCLE)
              .mark({
                strokeColor: this.theme().onBrand,
                size: 12,
                strokeWidth: 2
              })
              .width(28)
              .height(28)
              .onChange((selected: boolean) => {
                this.setAllSelected(selected);
              })
          }
        }
        .width(36)
        .height(36)
        .onClick(() => {
          if (this.partiallySelected && !this.allSelected) {
            this.setAllSelected(true);
          }
        })

        Text('全选')
          .fontSize(12)
          .fontColor(this.theme().textSecondary)
      }

      Blank()

      if (this.editing) {
        Row() {
          Text(`删除(${this.selectedCount})`)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.selectedCount > 0 ? this.theme().onBrand : this.theme().muted)
        }
        .height(48)
        .padding({ left: 22, right: 22 })
        .backgroundColor(this.selectedCount > 0 ? this.theme().brandDeep : this.theme().track)
        .borderRadius(24)
        .onClick(() => {
          this.removeSelectedItems();
        })
      } else {
        Column({ space: 1 }) {
          Text(this.selectedCount > 0 ? `已选 ${this.selectedCount} 件 · 优惠 ¥${this.formatPrice(this.discount())}` : '请选择商品')
            .fontSize(10)
            .fontColor(this.theme().muted)
          Text() {
            Span('¥')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
            Span(this.formatPrice(this.payableTotal()))
              .fontSize(21)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
          }
        }
        .alignItems(HorizontalAlign.End)

        Row() {
          Text(`去结算(${this.selectedCount})`)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.selectedCount > 0 ? this.theme().onBrand : this.theme().muted)
        }
        .height(44)
        .padding({ left: 15, right: 15 })
        .backgroundColor(this.selectedCount > 0 ? this.theme().brandDeep : this.theme().track)
        .borderRadius(22)
        .onClick(() => {
          this.openCheckout();
        })
      }
    }
    .width('100%')
    .height(62)
    .padding({ left: 8, right: 8 })
    .backgroundColor(this.theme().surface)
    .borderWidth(1)
    .borderColor(this.theme().line)
    .borderRadius(14)
    .shadow({
      radius: 16,
      color: this.theme().shadow,
      offsetY: -4
    })
  }

  @Builder
  private emptyState() {
    Column({ space: 10 }) {
      Stack({ alignContent: Alignment.Center }) {
        Circle()
          .width(112)
          .height(112)
          .fill(this.theme().brandSoft)
        SymbolGlyph($r('sys.symbol.bag'))
          .fontSize(48)
          .fontColor([this.theme().brandDeep])
      }

      Text('购物车还是空的')
        .fontSize(22)
        .fontWeight(FontWeight.Normal)
        .fontColor(this.theme().ink)
        .fontFamily(DISPLAY_FONT_FAMILY)

      Text('今天的限时闪购还在进行\n去看看有没有想带回家的')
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
      .height(42)
      .padding({ left: 24, right: 24 })
      .margin({ top: 8 })
      .backgroundColor(this.theme().brandDeep)
      .borderRadius(21)
      .onClick(() => {
        this.goHome();
      })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      Row() {
        Column({ space: 5 }) {
          Text(`CART · ${this.totalCount} 件`)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().brandDeep)
            .letterSpacing(1.2)
          Text('购物车')
            .fontSize(28)
            .fontWeight(FontWeight.Normal)
            .fontColor(this.theme().ink)
            .fontFamily(DISPLAY_FONT_FAMILY)
            .lineHeight(31)
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Text(this.editing ? '完成' : '编辑')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().brandDeep)
          .padding({ left: 8, right: 8, top: 10, bottom: 10 })
          .onClick(() => {
            this.editing = !this.editing;
          })
      }
      .width('100%')
      .height(64)
      .padding({ left: 20, right: 20, top: 4 })
      .alignItems(VerticalAlign.Bottom)

      if (this.cartItems.length > 0) {
        Column() {
          this.shippingStrip()
        }
        .padding({ left: 16, right: 16 })
        .margin({ top: 10 })

        List() {
          ForEach(this.shopNames(), (shop: string) => {
            ListItemGroup({
              header: this.shopHeader(shop)
            }) {
              ForEach(this.itemsForShop(shop), (item: CartItem) => {
                ListItem() {
                  this.cartItemRow(item)
                }
              }, (item: CartItem) => `${item.productId}-${item.spec}-${this.localRevision}`)
            }
            .width('100%')
            .margin({ bottom: 12 })
            .backgroundColor(this.theme().surface)
            .borderWidth(1)
            .borderColor(this.theme().line)
            .borderRadius(14)
            .clip(true)
          }, (shop: string) => `${shop}-${this.localRevision}`)

          ListItem() {
            Column() {
              Row({ space: 10 }) {
                SymbolGlyph($r('sys.symbol.ticket_fill'))
                  .fontSize(18)
                  .fontColor([this.theme().brandDeep])
                Text('优惠券')
                  .layoutWeight(1)
                  .fontSize(13)
                  .fontColor(this.theme().ink)
                Text(this.discount() > 0 ? `已减 ¥${this.discount()} ›` : '选择优惠券 ›')
                  .fontSize(12)
                  .fontColor(this.theme().brandDeep)
              }
              .width('100%')
              .height(48)
              .padding({ left: 12, right: 12 })
              .onClick(() => {
                openPage(this.getUIContext(), { url: 'pages/Coupons', params: { choosing: true } });
              })

              Divider()
                .strokeWidth(1)
                .color(this.theme().line)

              Row({ space: 10 }) {
                SymbolGlyph($r('sys.symbol.checkmark_shield'))
                  .fontSize(18)
                  .fontColor([this.theme().brandDeep])
                Text('退换保障')
                  .layoutWeight(1)
                  .fontSize(13)
                  .fontColor(this.theme().ink)
                Text('7 天无理由退货')
                  .fontSize(12)
                  .fontColor(this.theme().muted)
              }
              .width('100%')
              .height(48)
              .padding({ left: 12, right: 12 })
            }
            .width('100%')
            .backgroundColor(this.theme().surface)
            .borderWidth(1)
            .borderColor(this.theme().line)
            .borderRadius(14)
            .clip(true)
          }
          .margin({ bottom: 8 })
        }
        .width('100%')
        .height('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 10 })
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)

        Column() {
          this.checkoutBar()
        }
        .width('100%')
        .padding({ left: 12, right: 12, bottom: 8 })
      } else {
        this.emptyState()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.theme().pageBackground)
  }
}
