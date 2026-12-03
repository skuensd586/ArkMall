import { router } from '@kit.ArkUI';
import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { ProfileManager } from '../viewmodel/ProfileManager';

interface StatItem {
  value: string;
  label: string;
}

@Component
export struct ProfilePage {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @StorageLink('profileNickname') profileNickname: string = '林小满';
  @StorageLink('profileAvatarIndex') profileAvatarIndex: number = 0;

  private stats: StatItem[] = [
    { value: '12', label: '收藏' },
    { value: '36', label: '浏览' },
    { value: '3', label: '优惠券' },
    { value: '860', label: '积分' }
  ];

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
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

  @Builder
  private cardHeader(icon: Resource, title: string, action: string) {
    Row() {
      Row({ space: 7 }) {
        SymbolGlyph(icon)
          .fontSize(20)
          .fontColor([this.theme().brandDeep])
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
        this.showComingSoon();
      })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  private orderItem(label: string, count: number, icon: Resource) {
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
      this.showComingSoon();
    })
  }

  @Builder
  private listRow(icon: Resource, title: string, value: string, showDivider: boolean) {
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
      this.showComingSoon();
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
            SymbolGlyph($r('sys.symbol.line_3_horizontal'))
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
          ForEach(this.stats, (item: StatItem, index: number) => {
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
          }, (item: StatItem) => item.label)
        }
        .width('100%')
        .height(76)
        .margin({ top: 12 })
        .backgroundColor(this.theme().surface)
        .borderWidth(1)
        .borderColor(this.theme().line)
        .borderRadius(12)

        Column() {
          this.cardHeader($r('sys.symbol.bag'), '我的订单', '全部订单')

          Row() {
            this.orderItem('待付款', 2, $r('sys.symbol.ticket_fill'))
            this.orderItem('待发货', 1, $r('sys.symbol.bag'))
            this.orderItem('待收货', 3, $r('sys.symbol.truck_box_fill'))
            this.orderItem('待评价', 0, $r('sys.symbol.star'))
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
          this.cardHeader($r('sys.symbol.heart'), '我的收藏', '全部 12 件')

          Grid() {
            GridItem() {
              Image($rawfile('favorite_bag.jpg'))
                .width('100%')
                .height('100%')
                .objectFit(ImageFit.Cover)
            }
            .borderRadius(10)
            .clip(true)

            GridItem() {
              Image($rawfile('favorite_serum.jpg'))
                .width('100%')
                .height('100%')
                .objectFit(ImageFit.Cover)
            }
            .borderRadius(10)
            .clip(true)

            GridItem() {
              Image($rawfile('favorite_coffee.jpg'))
                .width('100%')
                .height('100%')
                .objectFit(ImageFit.Cover)
            }
            .borderRadius(10)
            .clip(true)

            GridItem() {
              Row() {
                Text('+9')
                  .fontSize(22)
                  .fontWeight(FontWeight.Normal)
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
            .accessibilityText('查看全部 12 件收藏')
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
          this.listRow($r('sys.symbol.clock'), '浏览历史', '36 件', true)
          this.listRow($r('sys.symbol.truck_box_fill'), '收货地址', '2 个', true)
          this.listRow($r('sys.symbol.ticket_fill'), '我的优惠券', '3 张', false)
        }
        .width('100%')
        .margin({ top: 14 })
        .backgroundColor(this.theme().surface)
        .borderWidth(1)
        .borderColor(this.theme().line)
        .borderRadius(14)
        .clip(true)

        Column() {
          Row({ space: 12 }) {
            SymbolGlyph($r('sys.symbol.line_3_horizontal'))
              .fontSize(20)
              .fontColor([this.theme().brandDeep])
            Text('主题配色')
              .layoutWeight(1)
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.theme().ink)
            Text(this.isDarkMode ? '暗夜青柠' : '暖橙柔光')
              .fontSize(12)
              .fontColor(this.theme().muted)
          }
          .width('100%')
          .height(52)
          .padding({ left: 14, right: 14 })

          Row({ space: 8 }) {
            Row({ space: 7 }) {
              Circle()
                .width(12)
                .height(12)
                .fill(this.isDarkMode ? this.theme().muted : this.theme().brand)
              Text('暖橙柔光')
                .fontSize(12)
                .fontWeight(this.isDarkMode ? FontWeight.Medium : FontWeight.Bold)
                .fontColor(this.isDarkMode ? this.theme().textSecondary : this.theme().brandDeep)
            }
            .layoutWeight(1)
            .height(44)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(this.isDarkMode ? this.theme().sunken : this.theme().selectedSurface)
            .borderWidth(1)
            .borderColor(this.isDarkMode ? this.theme().line : this.theme().brand)
            .borderRadius(12)
            .onClick(() => {
              this.isDarkMode = false;
            })

            Row({ space: 7 }) {
              Circle()
                .width(12)
                .height(12)
                .fill(this.isDarkMode ? this.theme().brand : '#0B0B0C')
              Text('暗夜青柠')
                .fontSize(12)
                .fontWeight(this.isDarkMode ? FontWeight.Bold : FontWeight.Medium)
                .fontColor(this.isDarkMode ? this.theme().brandDeep : this.theme().textSecondary)
            }
            .layoutWeight(1)
            .height(44)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(this.isDarkMode ? this.theme().selectedSurface : this.theme().sunken)
            .borderWidth(1)
            .borderColor(this.isDarkMode ? this.theme().brand : this.theme().line)
            .borderRadius(12)
            .onClick(() => {
              this.isDarkMode = true;
            })
          }
          .width('100%')
          .padding({ left: 14, right: 14, bottom: 14 })
        }
        .width('100%')
        .margin({ top: 14 })
        .backgroundColor(this.theme().surface)
        .borderWidth(1)
        .borderColor(this.theme().line)
        .borderRadius(14)

        Column() {
          this.listRow($r('sys.symbol.info_circle'), '关于商城', 'v1.0.0', true)
          this.listRow($r('sys.symbol.bell'), '意见反馈', '', false)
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
  }
}
