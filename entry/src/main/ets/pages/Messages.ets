import { openPage } from '../common/OpenPage';
import { resolveTheme, ThemeColors } from '../common/Theme';
import { PageTitle, ChoiceBar } from '../components/MallControls';
import { Notice, notices, readNoticeIds } from '../viewmodel/Inbox';
import { OrderRecord } from '../viewmodel/Order';

@Entry
@Component
struct Messages {
  @StorageLink('isDarkMode') dark: boolean = false;
  @StorageLink('orders') orders: OrderRecord[] = [];
  @StorageLink('readMessagesJson') saved: string = '[]';
  @State tab: number = 0;
  private kinds: string[] = ['全部', '订单', '活动', '系统'];

  private visible(): Notice[] {
    return notices(this.orders).filter((item: Notice) => this.tab === 0 || item.kind === this.kinds[this.tab]);
  }

  private open(item: Notice): void {
    const ids = readNoticeIds(this.saved);
    if (!ids.includes(item.id)) {
      ids.push(item.id);
      this.saved = JSON.stringify(ids);
    }
    const context = this.getUIContext();
    if (item.orderId.length > 0) {
      openPage(context, { url: 'pages/OrderDetail', params: { orderId: item.orderId } });
    } else if (item.id === 'sale') {
      openPage(context, { url: 'pages/FlashSale' });
    } else {
      openPage(context, { url: 'pages/Settings' });
    }
  }

  private theme(): ThemeColors {
    return resolveTheme(this.dark);
  }

  build() {
    Column() {
      PageTitle({ title: '消息中心', action: '全部已读', onAction: () => {
        this.saved = JSON.stringify(notices(this.orders).map((item: Notice) => item.id));
      } })
      ChoiceBar({ options: this.kinds, active: this.tab, onSelect: (index: number) => { this.tab = index; } })
      List({ space: 10 }) {
        if (this.visible().length === 0) {
          ListItem() {
            Text('暂无消息').width('100%').height(160).fontColor(this.theme().muted).textAlign(TextAlign.Center)
          }
        }
        ForEach(this.visible(), (item: Notice) => {
          ListItem() {
            Row({ space: 12 }) {
              Circle().width(8).height(8)
                .fill(readNoticeIds(this.saved).includes(item.id) ? this.theme().line : this.theme().brand)
              Column({ space: 7 }) {
                Text(item.title).fontSize(15).fontWeight(FontWeight.Bold).fontColor(this.theme().ink)
                Text(item.body).fontSize(13).lineHeight(20).fontColor(this.theme().textBody)
              }
              .layoutWeight(1).alignItems(HorizontalAlign.Start)
              SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(14).fontColor([this.theme().muted])
            }
            .width('100%').padding(16).backgroundColor(this.theme().surface).borderRadius(14)
            .onClick(() => this.open(item))
          }
        }, (item: Notice) => item.id)
      }
      .width('100%').layoutWeight(1).margin({ top: 14, bottom: 16 }).scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .padding({ left: 20, right: 20 })
    .backgroundColor(this.theme().pageBackground)
  }
}
