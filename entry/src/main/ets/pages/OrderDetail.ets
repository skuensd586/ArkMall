import { router } from '@kit.ArkUI';
import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { OrderItemSnapshot, OrderRecord, OrderStatus } from '../viewmodel/Order';
import { OrderManager } from '../viewmodel/OrderManager';

class OrderDetailParams {
  public orderId: string = '';
}

const EMPTY_ORDER: OrderRecord = {
  id: '',
  createdAt: 0,
  status: OrderStatus.PENDING_PAYMENT,
  items: [],
  totalAmount: 0,
  address: {
    receiver: '',
    phone: '',
    address: ''
  },
  paymentMethod: ''
};

@Entry
@Component
struct OrderDetail {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @StorageLink('orderRevision') @Watch('loadOrder') orderRevision: number = 0;
  @State orderId: string = '';
  @State order: OrderRecord = EMPTY_ORDER;

  aboutToAppear(): void {
    const params: OrderDetailParams = this.getUIContext().getRouter().getParams() as OrderDetailParams;
    if (params !== undefined) {
      this.orderId = params.orderId;
    }
    this.loadOrder();
  }

  private loadOrder(): void {
    const order: OrderRecord | undefined = OrderManager.getOrder(this.orderId);
    if (order !== undefined) {
      this.order = order;
    }
  }

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  private subtotal(): number {
    return this.order.items.reduce((sum: number, item: OrderItemSnapshot) => {
      return sum + item.price * item.quantity;
    }, 0);
  }

  private actionLabel(): string {
    if (this.order.status === OrderStatus.PENDING_PAYMENT) {
      return '继续支付';
    }
    if (this.order.status === OrderStatus.TO_SHIP) {
      return '模拟发货';
    }
    if (this.order.status === OrderStatus.SHIPPED) {
      return '确认收货';
    }
    return '';
  }

  private handleAction(): void {
    if (this.order.status === OrderStatus.PENDING_PAYMENT) {
      this.getUIContext().getRouter().pushUrl({
        url: 'pages/Pay',
        params: {
          orderId: this.order.id
        }
      }, router.RouterMode.Single, (error) => {
        if (error) {
          console.error(`Failed to open payment: ${error.code} ${error.message}`);
        }
      });
      return;
    }
    if (this.order.status === OrderStatus.TO_SHIP) {
      if (OrderManager.ship(this.order.id)) {
        this.showToast('已模拟发货');
      }
      return;
    }
    if (this.order.status === OrderStatus.SHIPPED && OrderManager.complete(this.order.id)) {
      this.showToast('已确认收货');
    }
  }

  private showToast(message: string): void {
    try {
      this.getUIContext().getPromptAction().showToast({ message: message });
    } catch (error) {
      console.error(`Failed to show toast: ${JSON.stringify(error)}`);
    }
  }

  private statusDescription(): string {
    switch (this.order.status) {
      case OrderStatus.PENDING_PAYMENT:
        return '请尽快完成支付，超时订单将自动关闭';
      case OrderStatus.TO_SHIP:
        return '商家正在打包，预计 24 小时内发出';
      case OrderStatus.SHIPPED:
        return '包裹已交由顺丰承运，请留意配送信息';
      case OrderStatus.COMPLETED:
        return '感谢你的支持，期待再次光临';
      default:
        return '';
    }
  }

  @Builder
  private orderItem(item: OrderItemSnapshot, index: number) {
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
            .accessibilityText('返回订单列表')
            .onClick(() => {
              this.getUIContext().getRouter().back();
            })
          }
          .width('100%')
          .height(52)
          .padding({ top: 6 })

          Column({ space: 7 }) {
            Text(OrderManager.statusLabel(this.order.status))
              .height(22)
              .padding({ left: 8, right: 8 })
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
              .textAlign(TextAlign.Center)
              .backgroundColor(this.theme().brandSoft)
              .borderRadius(6)
            Text(this.order.status === OrderStatus.PENDING_PAYMENT ? '等待支付' :
              (this.order.status === OrderStatus.TO_SHIP ? '商家正在打包' :
                (this.order.status === OrderStatus.SHIPPED ? '包裹已发出' : '交易已完成')))
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().ink)
              .fontFamily(DISPLAY_FONT_FAMILY)
            Text(this.statusDescription())
              .fontSize(12)
              .lineHeight(19)
              .fontColor(this.theme().muted)
            Text(`订单号 ${this.order.id} · ${OrderManager.formatDate(this.order.createdAt)}`)
              .fontSize(10)
              .fontColor(this.theme().muted)
          }
          .width('100%')
          .padding(16)
          .margin({ top: 14 })
          .backgroundColor(this.theme().surface)
          .borderWidth(1)
          .borderColor(this.theme().line)
          .borderRadius(14)
          .alignItems(HorizontalAlign.Start)

          Column({ space: 7 }) {
            Row({ space: 7 }) {
              SymbolGlyph($r('sys.symbol.person'))
                .fontSize(17)
                .fontColor([this.theme().brandDeep])
              Text('收货信息')
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().ink)
            }
            .width('100%')
            Row({ space: 10 }) {
              Text(this.order.address.receiver)
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().ink)
              Text(this.order.address.phone)
                .fontSize(12)
                .fontColor(this.theme().muted)
            }
            .width('100%')
            Text(this.order.address.address)
              .width('100%')
              .fontSize(12)
              .lineHeight(18)
              .fontColor(this.theme().textSecondary)
          }
          .width('100%')
          .padding(14)
          .margin({ top: 14 })
          .backgroundColor(this.theme().surface)
          .borderWidth(1)
          .borderColor(this.theme().line)
          .borderRadius(14)
          .alignItems(HorizontalAlign.Start)

          Column() {
            ForEach(this.order.items, (item: OrderItemSnapshot, index: number) => {
              this.orderItem(item, index)
            }, (item: OrderItemSnapshot) => `detail-${item.productId}-${item.spec}`)
          }
          .width('100%')
          .margin({ top: 14 })
          .backgroundColor(this.theme().surface)
          .borderWidth(1)
          .borderColor(this.theme().line)
          .borderRadius(14)
          .clip(true)

          Column({ space: 10 }) {
            Row() {
              Text('商品金额')
                .layoutWeight(1)
                .fontSize(12)
                .fontColor(this.theme().textSecondary)
              Text(`¥${Math.round(this.subtotal()).toString()}`)
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().ink)
            }
            if (this.subtotal() > this.order.totalAmount) {
              Row() {
                Text('优惠')
                  .layoutWeight(1)
                  .fontSize(12)
                  .fontColor(this.theme().textSecondary)
                Text(`-¥${Math.round(this.subtotal() - this.order.totalAmount)}`)
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().brandDeep)
              }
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
            if (this.order.paymentMethod.length > 0) {
              Row() {
                Text('支付方式')
                  .layoutWeight(1)
                  .fontSize(12)
                  .fontColor(this.theme().textSecondary)
                Text(this.order.paymentMethod)
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().ink)
              }
            }
            Divider()
              .strokeWidth(1)
              .color(this.theme().line)
            Row() {
              Text(this.order.status === OrderStatus.PENDING_PAYMENT ? '应付' : '实付')
                .layoutWeight(1)
                .fontSize(12)
                .fontColor(this.theme().muted)
              Text() {
                Span('¥')
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().brandDeep)
                Span(Math.round(this.order.totalAmount).toString())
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
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 20 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .layoutWeight(1)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      if (this.order.status !== OrderStatus.COMPLETED) {
        Column() {
          Row() {
            Text(this.actionLabel())
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().onBrand)
          }
          .width('100%')
          .height(52)
          .justifyContent(FlexAlign.Center)
          .backgroundColor(this.theme().brandDeep)
          .borderRadius(26)
          .onClick(() => {
            this.handleAction();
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
