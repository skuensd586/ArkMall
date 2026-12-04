import { router } from '@kit.ArkUI';
import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { OrderRecord } from '../viewmodel/Order';
import { OrderManager } from '../viewmodel/OrderManager';

class PaidParams {
  public orderId: string = '';
}

@Entry
@Component
struct Paid {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @State orderId: string = '';
  @State amount: number = 0;

  aboutToAppear(): void {
    const params: PaidParams = this.getUIContext().getRouter().getParams() as PaidParams;
    if (params !== undefined) {
      this.orderId = params.orderId;
    }
    const order: OrderRecord | undefined = OrderManager.getOrder(this.orderId);
    if (order !== undefined) {
      this.amount = order.totalAmount;
    }
  }

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  onBackPress(): boolean {
    this.continueShopping();
    return true;
  }

  private continueShopping(): void {
    AppStorage.setOrCreate<number>('mainTabIndex', 0);
    this.getUIContext().getRouter().clear();
    this.getUIContext().getRouter().replaceUrl({
      url: 'pages/Index'
    }, (error) => {
      if (error) {
        console.error(`Failed to return home: ${error.code} ${error.message}`);
      }
    });
  }

  private viewOrder(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/OrderDetail',
      params: {
        orderId: this.orderId
      }
    }, router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open order detail: ${error.code} ${error.message}`);
      }
    });
  }

  build() {
    Column({ space: 8 }) {
      Stack({ alignContent: Alignment.Center }) {
        Circle()
          .width(78)
          .height(78)
          .fill(this.theme().brandSoft)
        SymbolGlyph($r('sys.symbol.checkmark'))
          .fontSize(36)
          .fontColor([this.theme().brandDeep])
      }

      Text('支付成功')
        .margin({ top: 14 })
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme().ink)
        .fontFamily(DISPLAY_FONT_FAMILY)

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
      .margin({ top: 8 })

      Text(`订单号 ${this.orderId}`)
        .margin({ top: 8 })
        .fontSize(12)
        .lineHeight(20)
        .fontColor(this.theme().muted)
        .textAlign(TextAlign.Center)

      Row({ space: 10 }) {
        Row() {
          Text('继续逛逛')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().ink)
        }
        .layoutWeight(1)
        .height(48)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.theme().surface)
        .borderWidth(1)
        .borderColor(this.theme().line)
        .borderRadius(24)
        .onClick(() => {
          this.continueShopping();
        })

        Row() {
          Text('查看订单')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().onBrand)
        }
        .layoutWeight(1)
        .height(48)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.theme().brandDeep)
        .borderRadius(24)
        .onClick(() => {
          this.viewOrder();
        })
      }
      .width('100%')
      .margin({ top: 22 })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 32, right: 32, top: 110 })
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(this.theme().pageBackground)
  }
}
