import { router } from '@kit.ArkUI';
import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { OrderRecord, OrderStatus } from '../viewmodel/Order';
import { ORDER_FILTER_KEY, OrderManager } from '../viewmodel/OrderManager';

interface OrderFilter {
  id: string;
  label: string;
}

@Entry
@Component
struct Orders {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @StorageLink('orders') orders: OrderRecord[] = [];
  @StorageLink(ORDER_FILTER_KEY) @Watch('refreshOrders') selectedFilter: string = 'all';

  private filters: OrderFilter[] = [
    { id: 'all', label: '全部' },
    { id: OrderStatus.PENDING_PAYMENT, label: '待支付' },
    { id: OrderStatus.TO_SHIP, label: '待发货' },
    { id: OrderStatus.SHIPPED, label: '已发货' },
    { id: OrderStatus.COMPLETED, label: '已完成' }
  ];

  aboutToAppear(): void {
    if (!this.isValidFilter(this.selectedFilter)) {
      this.selectedFilter = 'all';
    }
    this.refreshOrders();
  }

  private refreshOrders(): void {
    if (!this.isValidFilter(this.selectedFilter)) {
      this.selectedFilter = 'all';
    }
  }

  private visibleOrders(): OrderRecord[] {
    if (this.selectedFilter === 'all') {
      return this.orders;
    }
    return this.orders.filter((order: OrderRecord) => order.status === this.selectedFilter);
  }

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  private isValidFilter(filter: string): boolean {
    return this.filters.some((item: OrderFilter) => item.id === filter);
  }

  private itemCount(order: OrderRecord): number {
    let count: number = 0;
    for (let index: number = 0; index < order.items.length; index++) {
      count += order.items[index].quantity;
    }
    return count;
  }

  private statusColor(status: OrderStatus): string {
    return status === OrderStatus.PENDING_PAYMENT ? this.theme().brandDeep :
      (status === OrderStatus.SHIPPED ? this.theme().brandDeep : this.theme().textWarm);
  }

  private openDetail(order: OrderRecord): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/OrderDetail',
      params: {
        orderId: order.id
      }
    }, router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open order detail: ${error.code} ${error.message}`);
      }
    });
  }

  private continuePayment(order: OrderRecord): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/Pay',
      params: {
        orderId: order.id
      }
    }, router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open payment: ${error.code} ${error.message}`);
      }
    });
  }

  private goHome(): void {
    AppStorage.setOrCreate<number>('mainTabIndex', 0);
    this.getUIContext().getRouter().back({ url: 'pages/Index' });
  }

  @Builder
  private filterChip(filter: OrderFilter) {
    Row() {
      Text(filter.label)
        .fontSize(13)
        .fontWeight(this.selectedFilter === filter.id ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.selectedFilter === filter.id ? this.theme().onBrand : this.theme().textSecondary)
    }
    .height(44)
    .padding({ left: 14, right: 14 })
    .backgroundColor(this.selectedFilter === filter.id ? this.theme().brandDeep : this.theme().surface)
    .borderWidth(1)
    .borderColor(this.selectedFilter === filter.id ? this.theme().brandDeep : this.theme().line)
    .borderRadius(22)
    .onClick(() => {
      this.selectedFilter = filter.id;
    })
  }

  @Builder
  private orderCard(order: OrderRecord) {
    Column() {
      Row() {
        Text(OrderManager.statusLabel(order.status))
          .height(22)
          .padding({ left: 8, right: 8 })
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.statusColor(order.status))
          .textAlign(TextAlign.Center)
          .backgroundColor(this.theme().brandSoft)
          .borderRadius(6)
        Blank()
        Text(order.id)
          .fontSize(10)
          .fontColor(this.theme().muted)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .width('100%')
      .onClick(() => {
        this.openDetail(order);
      })

      Row({ space: 10 }) {
        Image($rawfile(order.items[0].image))
          .width(64)
          .height(64)
          .objectFit(ImageFit.Cover)
          .borderRadius(10)

        Column({ space: 4 }) {
          Text(order.items[0].title)
            .width('100%')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().ink)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(`${order.items[0].spec} · ${order.items.length > 1 ?
            `等 ${order.items.length} 种商品` : `${order.items[0].quantity} 件`}`)
            .width('100%')
            .fontSize(10)
            .fontColor(this.theme().muted)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Text(`¥${Math.round(order.items[0].price * order.items[0].quantity).toString()}`)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().ink)
      }
      .width('100%')
      .margin({ top: 12 })
      .onClick(() => {
        this.openDetail(order);
      })

      Divider()
        .strokeWidth(1)
        .color(this.theme().line)
        .margin({ top: 12 })

      Row({ space: 10 }) {
        Text() {
          Span(`共 ${this.itemCount(order)} 件 · 合计 `)
            .fontSize(12)
            .fontColor(this.theme().muted)
          Span('¥')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().brandDeep)
          Span(Math.round(order.totalAmount).toString())
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().brandDeep)
        }
        .layoutWeight(1)

        Row() {
          Text(order.status === OrderStatus.PENDING_PAYMENT ? '继续支付' : '查看详情')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(order.status === OrderStatus.PENDING_PAYMENT ?
              this.theme().onBrand : this.theme().ink)
        }
        .height(44)
        .padding({ left: 18, right: 18 })
        .backgroundColor(order.status === OrderStatus.PENDING_PAYMENT ?
          this.theme().brandDeep : this.theme().surface)
        .borderWidth(1)
        .borderColor(order.status === OrderStatus.PENDING_PAYMENT ?
          this.theme().brandDeep : this.theme().line)
        .borderRadius(22)
        .onClick(() => {
          if (order.status === OrderStatus.PENDING_PAYMENT) {
            this.continuePayment(order);
          } else {
            this.openDetail(order);
          }
        })
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .width('100%')
    .padding(14)
    .margin({ top: 14 })
    .backgroundColor(this.theme().surface)
    .borderWidth(1)
    .borderColor(this.theme().line)
    .borderRadius(14)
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
          .fontSize(46)
          .fontColor([this.theme().brandDeep])
      }
      Text('还没有相关订单')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme().ink)
        .fontFamily(DISPLAY_FONT_FAMILY)
      Text('换个筛选条件看看\n或者去首页挑点喜欢的')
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
        this.goHome();
      })
    }
    .width('100%')
    .height(390)
    .justifyContent(FlexAlign.Center)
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
            .accessibilityText('返回')
            .onClick(() => {
              this.getUIContext().getRouter().back();
            })
          }
          .width('100%')
          .height(52)
          .padding({ top: 6 })

          Column({ space: 5 }) {
            Text('ORDERS')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
              .letterSpacing(1.6)
            Text('我的订单')
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().ink)
              .fontFamily(DISPLAY_FONT_FAMILY)
              .lineHeight(29)
          }
          .width('100%')
          .padding({ top: 4 })
          .alignItems(HorizontalAlign.Start)

          Scroll() {
            Row({ space: 6 }) {
              ForEach(this.filters, (filter: OrderFilter) => {
                this.filterChip(filter)
              }, (filter: OrderFilter) => filter.id)
            }
            .width('100%')
          }
          .width('100%')
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .margin({ top: 14 })

          if (this.visibleOrders().length === 0) {
            this.emptyState()
          } else {
            ForEach(this.visibleOrders(), (order: OrderRecord) => {
              this.orderCard(order)
            }, (order: OrderRecord) => `${order.id}-${order.status}`)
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
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.theme().pageBackground)
  }
}
