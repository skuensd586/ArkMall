import { openPage } from '../common/OpenPage';
import { router } from '@kit.ArkUI';
import { AddressBook } from '../viewmodel/AddressBook';
import { CouponWallet } from '../viewmodel/CouponWallet';
import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { BrowseHistoryManager } from '../viewmodel/BrowseHistoryManager';
import { FavoriteManager } from '../viewmodel/FavoriteManager';
import { ORDER_FILTER_KEY, OrderManager } from '../viewmodel/OrderManager';
import { OrderStatus } from '../viewmodel/Order';
import { Product } from '../viewmodel/Product';
import { ProfileManager } from '../viewmodel/ProfileManager';

interface StatItem {
  value: string;
  label: string;
  action: string;
}

@Component
export struct ProfilePage {
  @StorageLink('addressesJson') @Watch('refreshProfileData') addressesJson: string = '';
  @State addressCount: number = 0;
  @State couponCount: number = 0;
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @StorageLink('profileNickname') profileNickname: string = '林小满';
  @StorageLink('profileAvatarIndex') profileAvatarIndex: number = 0;
  @StorageLink('favoriteRevision')
  @Watch('refreshProfileData')
  favoriteRevision: number = 0;
  @StorageLink('historyRevision')
  @Watch('refreshProfileData')
  historyRevision: number = 0;
  @StorageLink('orderRevision') @Watch('refreshProfileData') orderRevision: number = 0;
  @State favoriteItems: Product[] = [];
  @State historyCount: number = 0;
  @State orderCounts: number[] = [0, 0, 0, 0];

  aboutToAppear(): void {
    this.refreshProfileData();
  }

  private refreshProfileData(): void {
    this.addressCount = AddressBook.entries().length;
    this.couponCount = CouponWallet.count();
    this.favoriteItems = FavoriteManager.getProducts();
    this.historyCount = BrowseHistoryManager.getCount();
    this.orderCounts = [
      OrderManager.countByStatus(OrderStatus.PENDING_PAYMENT),
      OrderManager.countByStatus(OrderStatus.TO_SHIP),
      OrderManager.countByStatus(OrderStatus.SHIPPED),
      OrderManager.countByStatus(OrderStatus.COMPLETED)
    ];
  }

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  @Builder
  private settingsIcon() {
    SymbolGlyph($r('sys.symbol.gearshape'))
      .fontSize(22)
      .fontColor([this.theme().brandDeep])
  }

  private openSettings(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/Settings'
    }, router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open settings: ${error.code} ${error.message}`);
      }
    });
  }

  private openOrders(filter: string): void {
    AppStorage.setOrCreate<string>(ORDER_FILTER_KEY, filter);
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/Orders'
    }, router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open orders: ${error.code} ${error.message}`);
      }
    });
  }

  private openFavorites(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/Favorites'
    }, router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open favorites: ${error.code} ${error.message}`);
      }
    });
  }

  private openHistory(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/History'
    }, router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open history: ${error.code} ${error.message}`);
      }
    });
  }

  private openProfileEdit(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/ProfileEdit'
    }, router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open profile edit: ${error.code} ${error.message}`);
      }
    });
  }

  private showComingSoon(): void {
    try {
      this.getUIContext().getPromptAction().showToast({
        message: '功能开发中'
      });
    } catch (error) {
      console.error(`Failed to show toast: ${JSON.stringify(error)}`);
    }
  }

  private stats(): StatItem[] {
    return [
      { value: this.favoriteItems.length.toString(), label: '收藏', action: 'favorites' },
      { value: this.historyCount.toString(), label: '浏览', action: 'history' },
      { value: this.couponCount.toString(), label: '优惠券', action: 'coupons' },
      { value: '860', label: '积分', action: 'soon' }
    ];
  }

  private openStat(action: string): void {
    if (action === 'favorites') {
      this.openFavorites();
    } else if (action === 'history') {
      this.openHistory();
    } else if (action === 'coupons') {
      openPage(this.getUIContext(), { url: 'pages/Coupons' });
    } else {
      this.showComingSoon();
    }
  }

  @Builder
  private cardHeader(icon: Resource, title: string, action: string, target: string) {
    Row() {
      Row({ space: 7 }) {
        if (target === 'settings') {
          this.settingsIcon()
        } else {
          SymbolGlyph(icon)
            .fontSize(20)
            .fontColor([this.theme().brandDeep])
        }
        Text(title)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().ink)
      }

      Blank()

      Row({ space: 2 }) {
        Text(action)
          .fontSize(12)
          .fontColor(this.theme().muted)
        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(12)
          .fontColor([this.theme().muted])
      }
      .height(34)
      .onClick(() => {
        if (target === 'orders') {
          this.openOrders('all');
        } else if (target === 'favorites') {
          this.openFavorites();
        } else {
          this.showComingSoon();
        }
      })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  private favoriteHeader() {
    Row() {
      Row({ space: 7 }) {
        SymbolGlyph($r('sys.symbol.heart'))
          .fontSize(20)
          .fontColor([this.theme().brandDeep])
        Text('我的收藏')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().ink)
      }

      Blank()

      Row({ space: 2 }) {
        Text(`全部 ${this.favoriteItems.length} 件`)
          .fontSize(12)
          .fontColor(this.theme().muted)
        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(12)
          .fontColor([this.theme().muted])
      }
      .height(34)
      .onClick(() => {
        this.openFavorites();
      })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  private orderItem(label: string, count: number, icon: Resource, filter: string) {
    Column({ space: 7 }) {
      Stack({ alignContent: Alignment.TopEnd }) {
        Row() {
          SymbolGlyph(icon)
            .fontSize(21)
            .fontColor([this.theme().brandDeep])
        }
        .width(42)
        .height(42)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.theme().tile)
        .borderRadius(12)

        if (count > 0) {
          Text(count.toString())
            .width(18)
            .height(18)
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().onBrand)
            .textAlign(TextAlign.Center)
            .lineHeight(15)
            .backgroundColor(this.theme().brandDeep)
            .borderWidth(1.5)
            .borderColor(this.theme().surface)
            .borderRadius(9)
            .offset({ x: 5, y: -5 })
        }
      }

      Text(label)
        .fontSize(12)
        .fontColor(this.theme().textSecondary)
    }
    .layoutWeight(1)
    .height(84)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.openOrders(filter);
    })
  }

  @Builder
  private listRow(icon: Resource, title: string, value: string, showDivider: boolean, target: string) {
    Column() {
      Row({ space: 12 }) {
        SymbolGlyph(icon)
          .fontSize(20)
          .fontColor([this.theme().brandDeep])
        Text(title)
          .layoutWeight(1)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.theme().ink)
        Text(value)
          .fontSize(12)
          .fontColor(this.theme().muted)
        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(12)
          .fontColor([this.theme().muted])
      }
      .width('100%')
      .height(52)
      .padding({ left: 14, right: 14 })

      if (showDivider) {
        Divider()
          .strokeWidth(1)
          .color(this.theme().line)
          .margin({ left: 14, right: 14 })
      }
    }
    .width('100%')
    .onClick(() => {
      if (target === 'settings') {
        this.openSettings();
      } else if (target === 'history') {
        this.openHistory();
      } else if (target === 'addresses') {
        openPage(this.getUIContext(), { url: 'pages/AddressList' });
      } else if (target === 'coupons') {
        this.openStat('coupons');
      } else {
        this.showComingSoon();
      }
    })
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column({ space: 5 }) {
            Text('PROFILE')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
              .letterSpacing(1.8)
            Text('我的')
              .fontSize(26)
              .fontWeight(FontWeight.Normal)
              .fontColor(this.theme().ink)
              .fontFamily(DISPLAY_FONT_FAMILY)
              .lineHeight(29)
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          Row() {
            this.settingsIcon()
          }
          .width(44)
          .height(44)
          .justifyContent(FlexAlign.Center)
          .backgroundColor(this.theme().surface)
          .borderWidth(1)
          .borderColor(this.theme().line)
          .borderRadius(12)
          .accessibilityText('设置')
          .onClick(() => {
            this.openSettings();
          })
        }
        .width('100%')
        .alignItems(VerticalAlign.Bottom)
        .margin({ top: 12 })

        Stack({ alignContent: Alignment.Center }) {
          Row({ space: 14 }) {
            Row() {
              Text(ProfileManager.avatarLabel(this.profileAvatarIndex))
                .fontSize(22)
                .fontWeight(FontWeight.Normal)
                .fontColor(this.theme().brandDeep)
                .fontFamily(DISPLAY_FONT_FAMILY)
            }
            .width(56)
            .height(56)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(this.theme().brandSoft)
            .borderWidth(1)
            .borderColor(this.theme().edge)
            .borderRadius(28)

            Column({ space: 4 }) {
              Text(this.profileNickname)
                .fontSize(22)
                .fontWeight(FontWeight.Normal)
                .fontColor(this.theme().ink)
                .fontFamily(DISPLAY_FONT_FAMILY)
                .lineHeight(26)
              Text('普通会员 · 积分 860')
                .fontSize(12)
                .fontColor(this.theme().muted)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Text('V2')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .backgroundColor(this.theme().brandSoft)
              .borderRadius(12)

            SymbolGlyph($r('sys.symbol.chevron_right'))
              .fontSize(14)
              .fontColor([this.theme().muted])
          }
          .width('100%')
          .height('100%')
          .padding({ left: 16, right: 16 })

          Row()
            .width('100%')
            .height('100%')
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              this.openProfileEdit();
            })
            .accessibilityText('编辑个人资料')
        }
        .width('100%')
        .height(88)
        .margin({ top: 16 })
        .backgroundColor(this.theme().surface)
        .borderWidth(1)
        .borderColor(this.theme().line)
        .borderRadius(16)
        .shadow({
          radius: 18,
          color: this.theme().shadow,
          offsetY: 7
        })

        Row() {
          ForEach(this.stats(), (item: StatItem, index: number) => {
            Row() {
              if (index > 0) {
                Divider()
                  .vertical(true)
                  .height(40)
                  .strokeWidth(1)
                  .color(this.theme().line)
              }

              Column({ space: 2 }) {
                Text(item.value)
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().ink)
                Text(item.label)
                  .fontSize(10)
                  .fontColor(this.theme().muted)
              }
              .layoutWeight(1)
              .height(58)
              .justifyContent(FlexAlign.Center)
            }
            .layoutWeight(1)
            .onClick(() => {
              this.openStat(item.action);
            })
          }, (item: StatItem) => `${item.label}-${item.value}`)
        }
        .width('100%')
        .height(76)
        .margin({ top: 12 })
        .backgroundColor(this.theme().surface)
        .borderWidth(1)
        .borderColor(this.theme().line)
        .borderRadius(12)

        Column() {
          this.cardHeader($r('sys.symbol.bag'), '我的订单', '全部订单', 'orders')

          Row() {
            this.orderItem('待支付', this.orderCounts[0],
              $r('sys.symbol.ticket_fill'), OrderStatus.PENDING_PAYMENT)
            this.orderItem('待发货', this.orderCounts[1],
              $r('sys.symbol.bag'), OrderStatus.TO_SHIP)
            this.orderItem('已发货', this.orderCounts[2],
              $r('sys.symbol.truck_box_fill'), OrderStatus.SHIPPED)
            this.orderItem('已完成', this.orderCounts[3],
              $r('sys.symbol.star'), OrderStatus.COMPLETED)
          }
          .width('100%')
          .margin({ top: 4 })
        }
        .width('100%')
        .padding(12)
        .margin({ top: 14 })
        .backgroundColor(this.theme().surface)
        .borderWidth(1)
        .borderColor(this.theme().line)
        .borderRadius(14)
        .shadow({
          radius: 12,
          color: this.theme().shadow,
          offsetY: 4
        })

        Column() {
          this.favoriteHeader()

          Grid() {
            ForEach(this.favoriteItems.slice(0, 3), (product: Product) => {
              GridItem() {
                Image($rawfile(product.image))
                  .width('100%')
                  .height('100%')
                  .objectFit(ImageFit.Cover)
              }
              .borderRadius(10)
              .clip(true)
              .onClick(() => {
                this.openFavorites();
              })
            }, (product: Product) => `profile-favorite-${product.id}`)

            if (this.favoriteItems.length > 0) {
              GridItem() {
                Row() {
                  Text(`+${this.favoriteItems.length}`)
                    .fontSize(22)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.theme().brandDeep)
                    .fontFamily(DISPLAY_FONT_FAMILY)
                }
                .width('100%')
                .height('100%')
                .justifyContent(FlexAlign.Center)
                .backgroundColor(this.theme().brandSoft)
              }
              .borderRadius(10)
              .clip(true)
              .onClick(() => {
                this.openFavorites();
              })
              .accessibilityText(`查看全部 ${this.favoriteItems.length} 件收藏`)
            }
          }
          .width('100%')
          .height(76)
          .columnsTemplate('1fr 1fr 1fr 1fr')
          .columnsGap(8)
          .rowsGap(8)
          .scrollBar(BarState.Off)
          .margin({ top: 6 })
        }
        .width('100%')
        .padding(12)
        .margin({ top: 14 })
        .backgroundColor(this.theme().surface)
        .borderWidth(1)
        .borderColor(this.theme().line)
        .borderRadius(14)
        .shadow({
          radius: 12,
          color: this.theme().shadow,
          offsetY: 4
        })

        Column() {
          this.listRow($r('sys.symbol.clock'), '浏览历史',
            `${this.historyCount} 件`, true, 'history')
          this.listRow($r('sys.symbol.truck_box_fill'), '收货地址', `${this.addressCount} 个`, true, 'addresses')
          this.listRow($r('sys.symbol.ticket_fill'), '我的优惠券', `${this.couponCount} 张`, true, 'coupons')
          this.listRow($r('sys.symbol.gearshape'), '设置', '应用设置', false, 'settings')
        }
        .width('100%')
        .margin({ top: 14 })
        .backgroundColor(this.theme().surface)
        .borderWidth(1)
        .borderColor(this.theme().line)
        .borderRadius(14)
        .clip(true)

        Column() {
          this.listRow($r('sys.symbol.bell'), '意见反馈', '', false, 'soon')
        }
        .width('100%')
        .margin({ top: 14 })
        .backgroundColor(this.theme().surface)
        .borderWidth(1)
        .borderColor(this.theme().line)
        .borderRadius(14)
        .clip(true)
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .backgroundColor(this.theme().pageBackground)
    .onVisibleAreaChange([0.0, 1.0], (isVisible: boolean, _currentRatio: number) => {
      if (isVisible) {
        this.refreshProfileData();
      }
    })
  }
}
