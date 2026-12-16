import { resolveTheme, ThemeColors } from '../common/Theme';
import { PageTitle, PrimaryAction } from '../components/MallControls';
import { AddressBook, SavedAddress } from '../viewmodel/AddressBook';

interface EditParams {
  id: string;
}

@Entry
@Component
struct AddressEdit {
  @StorageLink('isDarkMode') dark: boolean = false;
  @State addressId: string = '';
  @State receiver: string = '';
  @State phone: string = '';
  @State address: string = '';
  @State makeDefault: boolean = false;
  @State error: string = '';
  private saving: boolean = false;
  @State defaultRequired: boolean = false;

  aboutToAppear(): void {
    const params = this.getUIContext().getRouter().getParams() as EditParams;
    const entries: SavedAddress[] = AddressBook.entries();
    const item = entries.find((entry: SavedAddress) => entry.id === params?.id);
    if (item) {
      this.addressId = item.id;
      this.receiver = item.receiver;
      this.phone = item.phone;
      this.address = item.address;
    }
    this.defaultRequired = entries.length === 0 || entries[0].id === this.addressId;
    this.makeDefault = this.defaultRequired;
  }

  private save(): void {
    if (this.saving) {
      return;
    }
    const phone: string = this.phone.replace(/\s/g, '');
    if (this.receiver.trim().length === 0) {
      this.error = '请填写收货人姓名';
    } else if (!/^1[3-9]\d{9}$/.test(phone)) {
      this.error = '请填写 11 位手机号码';
    } else if (this.address.trim().length < 5) {
      this.error = '请填写所在地区、街道和门牌号';
    } else {
      this.saving = true;
      const id: string = this.addressId || Date.now().toString();
      AddressBook.save({ id: id, receiver: this.receiver.trim(), phone: phone, address: this.address.trim() },
        this.makeDefault);
      this.getUIContext().getRouter().back();
    }
  }

  private theme(): ThemeColors {
    return resolveTheme(this.dark);
  }

  build() {
    Column() {
      PageTitle({ title: this.addressId ? '编辑地址' : '新增地址' })
      Scroll() {
        Column({ space: 12 }) {
          Column({ space: 10 }) {
            Text('收货人').fontSize(13).fontColor(this.theme().textSecondary)
            TextInput({ text: this.receiver, placeholder: '姓名' })
              .height(48).maxLength(24).borderRadius(10)
              .backgroundColor(this.theme().sunken).fontColor(this.theme().ink)
              .placeholderColor(this.theme().muted)
              .onChange((value: string) => { this.receiver = value; })
            Text('手机号码').fontSize(13).fontColor(this.theme().textSecondary)
            TextInput({ text: this.phone, placeholder: '11 位手机号码' })
              .height(48).type(InputType.PhoneNumber).maxLength(16).borderRadius(10)
              .backgroundColor(this.theme().sunken).fontColor(this.theme().ink)
              .placeholderColor(this.theme().muted)
              .onChange((value: string) => { this.phone = value; })
            Text('详细地址').fontSize(13).fontColor(this.theme().textSecondary)
            TextArea({ text: this.address, placeholder: '省市区、街道、小区及门牌号' })
              .height(100).maxLength(120).borderRadius(10)
              .backgroundColor(this.theme().sunken).fontColor(this.theme().ink)
              .placeholderColor(this.theme().muted)
              .onChange((value: string) => { this.address = value; })
            Row() {
              Text('设为默认地址').fontSize(14).fontColor(this.theme().ink).layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.makeDefault })
                .selectedColor(this.theme().brand)
                .enabled(!this.defaultRequired)
                .onChange((value: boolean) => { this.makeDefault = value; })
            }
            .height(46)
          }
          .width('100%').alignItems(HorizontalAlign.Start)
          .padding(16).backgroundColor(this.theme().surface).borderRadius(14)
          if (this.error.length > 0) {
            Text(this.error).width('100%').fontSize(13).fontColor(this.theme().brandDeep)
          }
        }
        .width('100%')
      }
      .layoutWeight(1).align(Alignment.Top).scrollBar(BarState.Off)
      PrimaryAction({ label: '保存地址', onPress: () => this.save() })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 20, right: 20 })
    .backgroundColor(this.theme().pageBackground)
  }
}
