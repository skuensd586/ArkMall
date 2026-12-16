import { openPage } from '../common/OpenPage';
import { router } from '@kit.ArkUI';
import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { CartItem, CartManager } from '../viewmodel/CartManager';
import { AddressBook, SavedAddress } from '../viewmodel/AddressBook';
import { ACTIVE_ORDER_ID_KEY, OrderManager } from '../viewmodel/OrderManager';

@Entry
@Component
struct ConfirmOrder {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @StorageLink('couponChoice') couponChoice: string = 'auto';
  @State address: SavedAddress | undefined = undefined;
  @State submittedTotal: number = 0;
  @State items: CartItem[] = [];
  @State subtotal: number = 0;
  @State isSubmitting: boolean = false;
  @State createdOrderId: string = '';

  aboutToAppear(): void {
    AppStorage.setOrCreate<string>('checkoutAddressId', '');
    this.address = AddressBook.current();
    this.items = CartManager.getItems().filter((item: CartItem) => item.selected);
    let total: number = 0;
    for (let index: number = 0; index < this.items.length; index++) {
      total += this.items[index].price * this.items[index].quantity;
    }
    this.subtotal = total;
  }

  onPageShow(): void {
    if (this.createdOrderId) {
      this.isSubmitting = false;
    } else {
      this.address = AddressBook.current();
      AppStorage.setOrCreate<string>('checkoutAddressId', this.address?.id ?? '');
    }
  }

  private chooseAddress(): void {
    if (!this.createdOrderId) {
      openPage(this.getUIContext(), { url: 'pages/AddressList', params: { choosing: true } });
    }
  }

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  private discount(): number {
    return this.subtotal - this.payableTotal();
  }

  private payableTotal(): number {
    return this.createdOrderId ? this.submittedTotal : CartManager.payableTotal(this.subtotal, this.couponChoice);
  }

  private itemCount(): number {
    let count: number = 0;
    for (let index: number = 0; index < this.items.length; index++) {
      count += this.items[index].quantity;
    }
    return count;
  }

  private primaryActionLabel(): string {
    if (this.isSubmitting) {
      return '提交中...';
    }
    return this.createdOrderId ? '继续支付' : (this.address ? '提交订单' : '选择地址');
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

  private openPayment(orderId: string): void {
    this.isSubmitting = true;
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/Pay',
      params: {
        orderId: orderId
      }
    }, router.RouterMode.Single, (error) => {
      if (error) {
        this.isSubmitting = false;
        this.showToast('订单已创建，请继续支付');
        console.error(`Failed to open payment: ${error.code} ${error.message}`);
      }
    });
  }

  private submitOrder(): void {
    if (this.isSubmitting) {
      return;
    }
    if (this.createdOrderId.length > 0) {
      this.openPayment(this.createdOrderId);
      return;
    }
    if (!this.address) {
      this.chooseAddress();
      return;
    }
    this.isSubmitting = true;
    this.submittedTotal = this.payableTotal();
    const order = OrderManager.createPendingOrder(this.items, this.submittedTotal, this.couponChoice);
    if (order === undefined) {
      this.isSubmitting = false;
      this.showToast('商品或金额已变化，请返回购物车重新确认');
      this.getUIContext().getRouter().back();
      return;
    }
    this.createdOrderId = order.id;
    AppStorage.setOrCreate<string>(ACTIVE_ORDER_ID_KEY, order.id);
    this.openPayment(order.id);
  }

  @Builder
  private itemRow(item: CartItem, index: number) {
    Row({ space: 10 }) {
      Image($rawfile(item.image))
        .width(64)
        .height(64)
        .objectFit(ImageFit.Cover)
        .borderRadius(10)

      Column({ space: 4 }) {
        Text(item.title)
          .width('100%')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().ink)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(item.spec)
          .width('100%')
          .fontSize(10)
          .fontColor(this.theme().muted)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Column({ space: 4 }) {
        Text(`¥${Math.round(item.price * item.quantity).toString()}`)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().brandDeep)
        Text(`× ${item.quantity}`)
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
  }

  build() {
    Column() {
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
            .accessibilityText('返回购物车')
            .onClick(() => {
              this.getUIContext().getRouter().back();
            })
          }
          .width('100%')
          .height(52)
          .padding({ top: 6 })

          Column({ space: 5 }) {
            Text('CHECKOUT')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
              .letterSpacing(1.6)
            Text('确认订单')
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().ink)
              .fontFamily(DISPLAY_FONT_FAMILY)
              .lineHeight(29)
          }
          .width('100%')
          .padding({ top: 4 })
          .alignItems(HorizontalAlign.Start)

          if (this.items.length === 0) {
            Column({ space: 10 }) {
              SymbolGlyph($r('sys.symbol.cart'))
                .fontSize(42)
                .fontColor([this.theme().brandDeep])
              Text('没有可结算的商品')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().ink)
              Text('请返回购物车选择商品')
                .fontSize(12)
                .fontColor(this.theme().muted)
            }
            .width('100%')
            .height(320)
            .justifyContent(FlexAlign.Center)
          } else {
            Row({ space: 12 }) {
              SymbolGlyph($r('sys.symbol.person'))
                .fontSize(19)
                .fontColor([this.theme().brandDeep])
              Column({ space: 4 }) {
                Row({ space: 8 }) {
                  Text(this.address?.receiver ?? '请选择收货地址')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .layoutWeight(1)
                    .fontSize(13)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.theme().ink)
                  Text(this.address?.phone ?? '')
                    .fontSize(12)
                    .fontColor(this.theme().muted)
                }
                Text(this.address?.address ?? '添加地址后即可提交订单')
                  .fontSize(12)
                  .fontColor(this.theme().textSecondary)
                  .lineHeight(18)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              if (!this.createdOrderId) {
                SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(15).fontColor([this.theme().muted])
              }
            }
            .width('100%')
            .onClick(() => this.chooseAddress())
            .padding(12)
            .margin({ top: 14 })
            .backgroundColor(this.theme().sunken)
            .borderRadius(10)

            Column() {
              ForEach(this.items, (item: CartItem, index: number) => {
                this.itemRow(item, index)
              }, (item: CartItem) => `checkout-${item.productId}-${item.spec}`)
            }
            .width('100%')
            .margin({ top: 14 })
            .backgroundColor(this.theme().surface)
            .borderWidth(1)
            .borderColor(this.theme().line)
            .borderRadius(14)
            .clip(true)

            Column({ space: 12 }) {
              Row() {
                Text('商品金额')
                  .layoutWeight(1)
                  .fontSize(12)
                  .fontColor(this.theme().textSecondary)
                Text(`¥${Math.round(this.subtotal).toString()}`)
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().ink)
              }
              if (!this.createdOrderId || this.discount() > 0) {
                Row({ space: 6 }) {
                  Text('优惠券').layoutWeight(1).fontSize(12).fontColor(this.theme().textSecondary)
                  Text(this.discount() > 0 ? `-¥${this.discount()}` : '未使用')
                    .fontSize(13).fontWeight(FontWeight.Bold).fontColor(this.theme().brandDeep)
                  if (!this.createdOrderId) {
                    SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(14).fontColor([this.theme().muted])
                  }
                }
                .height(44)
                .onClick(() => {
                  if (!this.createdOrderId) {
                    openPage(this.getUIContext(), { url: 'pages/Coupons', params: { choosing: true } });
                  }
                })
              }
              Row() {
                Text('运费')
                  .layoutWeight(1)
                  .fontSize(12)
                  .fontColor(this.theme().textSecondary)
                Text('包邮')
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().ink)
              }
              Divider()
                .strokeWidth(1)
                .color(this.theme().line)
              Row() {
                Text('应付')
                  .layoutWeight(1)
                  .fontSize(12)
                  .fontColor(this.theme().muted)
                Text() {
                  Span('¥')
                    .fontSize(12)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.theme().brandDeep)
                  Span(Math.round(this.payableTotal()).toString())
                    .fontSize(22)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.theme().brandDeep)
                }
              }
            }
            .width('100%')
            .padding(14)
            .margin({ top: 14, bottom: 18 })
            .backgroundColor(this.theme().surface)
            .borderWidth(1)
            .borderColor(this.theme().line)
            .borderRadius(14)
          }
        }
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 12 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .layoutWeight(1)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      if (this.items.length > 0) {
        Row({ space: 12 }) {
          Column({ space: 2 }) {
            Text(`共 ${this.itemCount()} 件 · 含运费`)
              .fontSize(10)
              .fontColor(this.theme().muted)
            Text() {
              Span('¥')
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().brandDeep)
              Span(Math.round(this.payableTotal()).toString())
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().brandDeep)
            }
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          Row() {
            Text(this.primaryActionLabel())
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().onBrand)
          }
          .height(48)
          .padding({ left: 24, right: 24 })
          .backgroundColor(this.isSubmitting ? this.theme().disabled : this.theme().brandDeep)
          .borderRadius(24)
          .onClick(() => {
            this.submitOrder();
          })
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 12, bottom: 26 })
        .backgroundColor(this.theme().tabBar)
        .borderWidth({ top: 1 })
        .borderColor(this.theme().line)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.theme().pageBackground)
  }
}
