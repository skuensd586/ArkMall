import { openPage } from '../common/OpenPage';
import { resolveTheme, ThemeColors } from '../common/Theme';
import { PageTitle, PrimaryAction } from '../components/MallControls';
import { AddressBook, SavedAddress } from '../viewmodel/AddressBook';

interface AddressParams {
  choosing?: boolean;
}

@Entry
@Component
struct AddressList {
  @StorageLink('isDarkMode') dark: boolean = false;
  @State entries: SavedAddress[] = [];
  @State choosing: boolean = false;
  @State deleting: string = '';
  @StorageLink('checkoutAddressId') selectedId: string = '';

  onPageShow(): void {
    const params = this.getUIContext().getRouter().getParams() as AddressParams;
    this.choosing = params?.choosing === true;
    this.entries = AddressBook.entries();
    this.deleting = '';
  }

  private edit(id: string): void {
    openPage(this.getUIContext(), { url: 'pages/AddressEdit', params: { id: id } });
  }

  private select(item: SavedAddress): void {
    if (this.choosing) {
      this.selectedId = item.id;
      this.getUIContext().getRouter().back();
    } else {
      this.edit(item.id);
    }
  }

  @Builder
  private addressRow(item: SavedAddress, index: number) {
    Column() {
      Column({ space: 6 }) {
        Row({ space: 8 }) {
          Text(item.receiver)
            .layoutWeight(1)
            .fontSize(16)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().ink)
          Text(item.phone).fontSize(13).fontColor(this.theme().textSecondary)
        }
        Text(item.address)
          .width('100%')
          .fontSize(14)
          .lineHeight(21)
          .fontColor(this.theme().textBody)
        if (this.choosing) {
          Text(this.selectedId === item.id ? '已选收货地址' : '配送至此')
            .fontSize(13)
            .fontColor(this.theme().brandDeep)
        }
      }
      .alignItems(HorizontalAlign.Start)
      .padding({ top: 16, bottom: 14 })
      .onClick(() => this.select(item))
      Divider().color(this.theme().line)
      Row({ space: 16 }) {
        if (this.deleting === item.id) {
          Text('确定删除该地址？').layoutWeight(1).fontSize(13).fontColor(this.theme().ink)
          Text('取消').height(44).fontSize(13).fontColor(this.theme().muted)
            .onClick(() => { this.deleting = ''; })
          Text('确认删除').height(44).fontSize(13).fontColor(this.theme().brandDeep)
            .onClick(() => {
              AddressBook.remove(item.id);
              this.entries = AddressBook.entries();
              this.deleting = '';
            })
        } else {
          Text(index === 0 ? '默认地址' : '设为默认')
            .layoutWeight(1)
            .height(44)
            .fontSize(13)
            .fontColor(index === 0 ? this.theme().brandDeep : this.theme().muted)
            .onClick(() => {
              AddressBook.save(item, true);
              this.entries = AddressBook.entries();
            })
          Text('编辑').height(44).fontSize(13).fontColor(this.theme().ink)
            .onClick(() => this.edit(item.id))
          Text('删除').height(44).fontSize(13).fontColor(this.theme().muted)
            .onClick(() => { this.deleting = item.id; })
        }
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
    .backgroundColor(this.theme().surface)
    .borderRadius(14)
    .borderWidth(1)
    .borderColor(this.choosing && item.id === this.selectedId ? this.theme().brand : this.theme().line)
  }

  private theme(): ThemeColors {
    return resolveTheme(this.dark);
  }

  build() {
    Column() {
      PageTitle({ title: this.choosing ? '选择收货地址' : '收货地址' })
      List({ space: 12 }) {
        if (this.entries.length === 0) {
          ListItem() {
            Text('暂无收货地址').width('100%').height(180).textAlign(TextAlign.Center)
              .fontColor(this.theme().muted)
          }
        }
        ForEach(this.entries, (item: SavedAddress, index: number) => {
          ListItem() {
            this.addressRow(item, index)
          }
        }, (item: SavedAddress, index: number) => `${index}-${JSON.stringify(item)}`)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      PrimaryAction({ label: '新增收货地址', onPress: () => this.edit('') })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 20, right: 20 })
    .backgroundColor(this.theme().pageBackground)
  }
}
