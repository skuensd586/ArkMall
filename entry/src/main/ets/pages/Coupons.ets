import { resolveTheme, ThemeColors } from '../common/Theme';
import { PageTitle, ChoiceBar } from '../components/MallControls';
import { Coupon, CouponWallet } from '../viewmodel/CouponWallet';
import { CartManager } from '../viewmodel/CartManager';

interface CouponParams {
  choosing?: boolean;
}

@Entry
@Component
struct Coupons {
  @StorageLink('isDarkMode') dark: boolean = false;
  @State tab: number = 0;
  @State coupons: Coupon[] = [];
  @State choosing: boolean = false;
  @StorageLink('couponChoice') choice: string = 'auto';
  @StorageLink('cartSelectedTotal') subtotal: number = 0;

  onPageShow(): void {
    const params = this.getUIContext().getRouter().getParams() as CouponParams;
    this.choosing = params?.choosing === true;
    this.filter(this.tab);
  }

  private filter(index: number): void {
    this.tab = index;
    this.coupons = CouponWallet.all().filter((item: Coupon) => CouponWallet.status(item) === index);
  }

  private select(choice: string): void {
    this.choice = choice;
    this.getUIContext().getRouter().back();
  }

  private expiry(item: Coupon): string {
    const date: Date = new Date(item.expires);
    return `${date.getFullYear()}.${date.getMonth() + 1}.${date.getDate()} 到期`;
  }

  private label(item: Coupon): string {
    if (this.tab !== 0) {
      return this.tab === 1 ? '已使用' : '已过期';
    }
    if (!this.choosing) {
      return '去使用';
    }
    if (this.subtotal < item.threshold) {
      return `还差 ¥${item.threshold - this.subtotal}`;
    }
    return CouponWallet.eligible(this.subtotal, this.choice)?.id === item.id ? '已选中' : '选择';
  }

  @Builder
  private ticket(item: Coupon) {
    Row({ space: 12 }) {
      Column({ space: 4 }) {
        Text(`¥${item.amount}`).fontSize(26).fontWeight(FontWeight.Bold).fontColor(this.theme().brandDeep)
        Text(`满 ${item.threshold} 可用`).fontSize(11).fontColor(this.theme().textWarm)
      }
      .width(94).height(108).justifyContent(FlexAlign.Center).backgroundColor(this.theme().brandSoft)
      Column({ space: 5 }) {
        Text(item.title).fontSize(16).fontWeight(FontWeight.Bold).fontColor(this.theme().ink)
        Text(this.expiry(item)).fontSize(12).fontColor(this.theme().muted)
        Text(this.label(item)).fontSize(13).fontWeight(FontWeight.Medium)
          .fontColor(this.tab === 0 ? this.theme().brandDeep : this.theme().muted)
      }
      .layoutWeight(1).alignItems(HorizontalAlign.Start)
    }
    .width('100%').backgroundColor(this.theme().surface).borderRadius(14).clip(true)
    .onClick(() => {
      if (CouponWallet.status(item) !== 0) {
        this.filter(this.tab);
        return;
      }
      if (!this.choosing) {
        this.choice = item.id;
        AppStorage.setOrCreate<number>('mainTabIndex', 2);
        this.getUIContext().getRouter().back({ url: 'pages/Index' });
      } else if (this.subtotal >= item.threshold) {
        this.select(item.id);
      }
    })
  }

  private theme(): ThemeColors {
    return resolveTheme(this.dark);
  }

  build() {
    Column() {
      PageTitle({ title: this.choosing ? '选择优惠券' : '我的优惠券' })
      ChoiceBar({ options: ['可使用', '已使用', '已过期'], active: this.tab,
        onSelect: (index: number) => this.filter(index) })
      Text('全场通用，每单限用一张，提交订单后核销。')
        .width('100%').fontSize(12).fontColor(this.theme().muted).margin({ top: 16, bottom: 12 })
      List({ space: 12 }) {
        ForEach(this.coupons, (item: Coupon) => {
          ListItem() { this.ticket(item) }
        }, (item: Coupon) => item.id)
        if (this.coupons.length === 0) {
          ListItem() {
            Text('暂无相关优惠券').width('100%').height(160).textAlign(TextAlign.Center)
              .fontColor(this.theme().muted)
          }
        }
      }
      .width('100%').layoutWeight(1).scrollBar(BarState.Off)
      if (this.choosing) {
        Row() {
          Text('不使用优惠券').fontSize(14).fontColor(this.theme().textSecondary).height(48)
            .onClick(() => this.select('none'))
          Blank()
          Text(`自动选券 · 减 ¥${CartManager.discount(this.subtotal)}`)
            .fontSize(14).fontColor(this.theme().brandDeep).height(48)
            .onClick(() => this.select('auto'))
        }
        .width('100%').margin({ bottom: 16 })
      }
    }
    .width('100%')
    .height('100%')
    .padding({ left: 20, right: 20 })
    .backgroundColor(this.theme().pageBackground)
  }
}
