import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { OrderRecord, OrderStatus } from '../viewmodel/Order';
import { ACTIVE_ORDER_ID_KEY, OrderManager } from '../viewmodel/OrderManager';

class PayParams {
  public orderId: string = '';
}

@Entry
@Component
struct Pay {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @State orderId: string = '';
  @State amount: number = 0;
  @State selectedMethod: string = '';
  @State orderExists: boolean = true;
  @State isPaying: boolean = false;
  @State paymentFailed: boolean = false;

  aboutToAppear(): void {
    const params: PayParams = this.getUIContext().getRouter().getParams() as PayParams;
    if (params !== undefined && params.orderId.length > 0) {
      this.orderId = params.orderId;
    } else {
      this.orderId = AppStorage.get<string>(ACTIVE_ORDER_ID_KEY) ?? '';
    }
    this.loadOrder();
  }

  private loadOrder(): void {
    const order: OrderRecord | undefined = OrderManager.getOrder(this.orderId);
    if (order === undefined) {
      this.orderExists = false;
      return;
    }
    this.amount = order.totalAmount;
    this.orderExists = order.status === OrderStatus.PENDING_PAYMENT;
  }

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  private showToast(message: string): void {
    try {
      this.getUIContext().getPromptAction().showToast({ message: message });
    } catch (error) {
      console.error(`Failed to show toast: ${JSON.stringify(error)}`);
    }
  }

  private isMethodSelected(title: string): boolean {
    return this.selectedMethod === title;
  }

  private canConfirmPayment(): boolean {
    return this.orderExists && this.selectedMethod.length > 0 && !this.isPaying;
  }

  private confirmPayment(): void {
    if (this.isPaying) {
      return;
    }
    if (this.selectedMethod.length === 0) {
      this.showToast('请先选择一种支付方式');
      return;
    }
    const order: OrderRecord | undefined = OrderManager.getOrder(this.orderId);
    if (order === undefined || order.status !== OrderStatus.PENDING_PAYMENT) {
      this.orderExists = false;
      this.paymentFailed = false;
      this.showToast('订单不存在或已支付');
      return;
    }

    this.isPaying = true;
    this.paymentFailed = false;
    const paid: boolean = OrderManager.pay(this.orderId, this.selectedMethod);
    if (!paid) {
      this.isPaying = false;
      this.paymentFailed = true;
      this.showToast('支付失败，订单仍为待支付');
      return;
    }

    const router = this.getUIContext().getRouter();
    router.clear();
    router.replaceUrl({
      url: 'pages/Paid',
      params: {
        orderId: this.orderId
      }
    }, (error) => {
      if (error) {
        this.isPaying = false;
        console.error(`Failed to open payment result: ${error.code} ${error.message}`);
      }
    });
  }

  @Builder
  private paymentMethod(letter: string, title: string) {
    Row({ space: 12 }) {
      Row() {
        Text(letter)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().brandDeep)
      }
      .width(38)
      .height(38)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.theme().sunken)
      .borderRadius(10)

      Column({ space: 2 }) {
        Text(title)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().ink)
        Text('模拟支付 · 无真实扣款')
          .fontSize(10)
          .fontColor(this.theme().muted)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Stack({ alignContent: Alignment.Center }) {
        Circle()
          .width(22)
          .height(22)
          .fill(this.isMethodSelected(title) ? this.theme().brandDeep : Color.Transparent)
          .stroke(this.isMethodSelected(title) ? this.theme().brandDeep : this.theme().check)
          .strokeWidth(1.5)
        if (this.isMethodSelected(title)) {
          SymbolGlyph($r('sys.symbol.checkmark'))
            .fontSize(14)
            .fontColor([this.theme().onBrand])
        }
      }
      .hitTestBehavior(HitTestMode.None)
    }
    .width('100%')
    .height(60)
    .padding({ left: 14, right: 14 })
    .onClick(() => {
      this.selectedMethod = title;
      this.paymentFailed = false;
    })
    .accessibilityText(`选择${title}`)
    .accessibilitySelected(this.isMethodSelected(title))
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
            .accessibilityText('返回确认订单')
            .onClick(() => {
              this.getUIContext().getRouter().back();
            })
          }
          .width('100%')
          .height(52)
          .padding({ top: 6 })

          Column({ space: 5 }) {
            Text('PAYMENT')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
              .letterSpacing(1.6)
            Text('收银台')
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().ink)
              .fontFamily(DISPLAY_FONT_FAMILY)
              .lineHeight(29)
          }
          .width('100%')
          .padding({ top: 4 })
          .alignItems(HorizontalAlign.Start)

          if (!this.orderExists) {
            Column({ space: 10 }) {
              SymbolGlyph($r('sys.symbol.info_circle'))
                .fontSize(42)
                .fontColor([this.theme().brandDeep])
              Text('订单不存在或已完成支付')
                .fontSize(17)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().ink)
            }
            .width('100%')
            .height(320)
            .justifyContent(FlexAlign.Center)
          } else {
            Column({ space: 6 }) {
              Text('待支付')
                .fontSize(12)
                .fontColor(this.theme().textWarm)
              Text() {
                Span('¥')
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().brandDeep)
                Span(Math.round(this.amount).toString())
                  .fontSize(34)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().brandDeep)
              }
              Text(`订单号 ${this.orderId} · 请在 30 分钟内完成支付`)
                .fontSize(10)
                .fontColor(this.theme().textWarm)
            }
            .width('100%')
            .padding(18)
            .margin({ top: 14 })
            .backgroundColor(this.theme().brandSoft)
            .borderRadius(14)
            .alignItems(HorizontalAlign.Start)

            Column() {
              this.paymentMethod('支', '支付宝')
              Divider()
                .strokeWidth(1)
                .color(this.theme().line)
              this.paymentMethod('微', '微信支付')
            }
            .width('100%')
            .margin({ top: 14 })
            .backgroundColor(this.theme().surface)
            .borderWidth(1)
            .borderColor(this.theme().line)
            .borderRadius(14)
            .clip(true)

            if (this.selectedMethod.length === 0) {
              Text('请先选择一种支付方式，再点击「确认支付」')
                .width('100%')
                .margin({ top: 14 })
                .padding(12)
                .fontSize(12)
                .fontColor(this.theme().textWarm)
                .backgroundColor(this.theme().brandSoft)
                .borderRadius(12)
            }

            if (this.paymentFailed) {
              Text('支付失败，订单仍为待支付，请检查支付方式后重试')
                .width('100%')
                .margin({ top: 14 })
                .padding(12)
                .fontSize(12)
                .fontColor(this.theme().brandDeep)
                .backgroundColor(this.theme().brandSoft)
                .borderRadius(12)
            }

            Text('本页为课程项目的本地模拟支付，不接入真实账户与支付接口。')
              .width('100%')
              .margin({ top: 18 })
              .fontSize(11)
              .lineHeight(20)
              .fontColor(this.theme().muted)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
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

      if (this.orderExists) {
        Row({ space: 12 }) {
          Column({ space: 2 }) {
            Text('需支付')
              .fontSize(10)
              .fontColor(this.theme().muted)
            Text() {
              Span('¥')
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().brandDeep)
              Span(Math.round(this.amount).toString())
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().brandDeep)
            }
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          Row() {
            Text(this.isPaying ? '支付处理中...' : '确认支付')
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.canConfirmPayment() ? this.theme().onBrand : this.theme().muted)
          }
          .height(48)
          .padding({ left: 24, right: 24 })
          .backgroundColor(this.canConfirmPayment() ? this.theme().brandDeep : this.theme().sunken)
          .borderRadius(24)
          .onClick(() => {
            this.confirmPayment();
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
