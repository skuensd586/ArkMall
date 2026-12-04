import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { ProfileManager, PROFILE_AVATARS } from '../viewmodel/ProfileManager';

@Entry
@Component
struct ProfileEdit {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @StorageLink('profileNickname') savedNickname: string = '林小满';
  @StorageLink('profileAvatarIndex') savedAvatarIndex: number = 0;
  @State draftNickname: string = '';
  @State draftAvatarIndex: number = 0;
  @State errorMessage: string = '';

  aboutToAppear(): void {
    this.draftNickname = this.savedNickname;
    this.draftAvatarIndex = this.savedAvatarIndex;
  }

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  private saveProfile(): void {
    const nickname: string = this.draftNickname;
    if (nickname.length === 0) {
      this.errorMessage = '昵称不能为空';
      return;
    }
    if (/\s/.test(nickname)) {
      this.errorMessage = '昵称不能包含空格或其他空白字符';
      return;
    }
    if (this.visibleCharacterCount(nickname) > 7) {
      this.errorMessage = '昵称最多输入 7 个可见字符';
      return;
    }

    this.errorMessage = '';
    ProfileManager.save(nickname, this.draftAvatarIndex);
    this.getUIContext().getRouter().back();
  }

  private visibleCharacterCount(value: string): number {
    let count: number = 0;
    let skipJoinedCharacter: boolean = false;
    const characters: string[] = Array.from(value);
    for (let index: number = 0; index < characters.length; index++) {
      const codePoint: number = characters[index].codePointAt(0) ?? 0;
      if (codePoint === 0x200D) {
        skipJoinedCharacter = true;
        continue;
      }
      if (skipJoinedCharacter) {
        skipJoinedCharacter = false;
        continue;
      }
      const isVariationSelector: boolean = codePoint >= 0xFE00 && codePoint <= 0xFE0F;
      const isSkinTone: boolean = codePoint >= 0x1F3FB && codePoint <= 0x1F3FF;
      const isCombiningMark: boolean = codePoint >= 0x0300 && codePoint <= 0x036F;
      if (isVariationSelector || isSkinTone || isCombiningMark) {
        continue;
      }
      count++;
    }
    return count;
  }

  @Builder
  private avatarOption(index: number, label: string) {
    Stack({ alignContent: Alignment.Center }) {
      Row() {
        Text(label)
          .fontSize(20)
          .fontWeight(FontWeight.Normal)
          .fontColor(ProfileManager.avatarForeground(index, this.isDarkMode))
          .fontFamily(DISPLAY_FONT_FAMILY)
      }
      .width(48)
      .height(48)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(ProfileManager.avatarBackground(index, this.isDarkMode))
      .borderWidth(this.draftAvatarIndex === index ? 2 : 0)
      .borderColor(this.theme().brandDeep)
      .borderRadius(24)
    }
    .width('100%')
    .height(66)
    .backgroundColor(this.draftAvatarIndex === index ?
      this.theme().selectedSurface : this.theme().sunken)
    .borderWidth(1)
    .borderColor(this.draftAvatarIndex === index ? this.theme().brand : this.theme().line)
    .borderRadius(12)
    .onClick(() => {
      this.draftAvatarIndex = index;
    })
  }

  build() {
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

        Blank()

        Text('修改后点保存')
          .fontSize(12)
          .fontColor(this.theme().muted)
      }
      .width('100%')
      .height(54)
      .padding({ left: 20, right: 20 })

      Scroll() {
        Column() {
          Column({ space: 5 }) {
            Text('ACCOUNT')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().brandDeep)
              .letterSpacing(1.8)
            Text('编辑资料')
              .fontSize(28)
              .fontWeight(FontWeight.Normal)
              .fontColor(this.theme().ink)
              .fontFamily(DISPLAY_FONT_FAMILY)
              .lineHeight(31)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding({ left: 20, right: 20 })

          Column() {
            Text('预设头像')
              .width('100%')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().muted)

            Grid() {
              ForEach(PROFILE_AVATARS, (avatar: string, index: number) => {
                GridItem() {
                  this.avatarOption(index, avatar)
                }
              }, (avatar: string, index: number) => `${avatar}-${index}`)
            }
            .width('100%')
            .height(138)
            .columnsTemplate('1fr 1fr 1fr')
            .rowsTemplate('1fr 1fr')
            .columnsGap(10)
            .rowsGap(10)
            .margin({ top: 10 })
            .scrollBar(BarState.Off)
            .enableScrollInteraction(false)
          }
          .width('100%')
          .padding(14)
          .margin({ top: 14 })
          .backgroundColor(this.theme().surface)
          .borderWidth(1)
          .borderColor(this.theme().line)
          .borderRadius(14)

          Column() {
            Text('昵称')
              .width('100%')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().muted)

            Row() {
              TextInput({
                text: this.draftNickname,
                placeholder: '给自己起个名字'
              })
                .layoutWeight(1)
                .height(44)
                .padding(0)
                .backgroundColor(Color.Transparent)
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().ink)
                .placeholderColor(this.theme().disabled)
                .onChange((value: string) => {
                  if (this.visibleCharacterCount(value) <= 7) {
                    this.draftNickname = value;
                    this.errorMessage = '';
                  } else {
                    this.errorMessage = '昵称最多输入 7 个可见字符';
                  }
                })

              Text(`${this.visibleCharacterCount(this.draftNickname)}/7`)
                .fontSize(10)
                .fontColor(this.errorMessage.length > 0 ? this.theme().brandDeep : this.theme().textWarm)
            }
            .width('100%')
            .height(52)
            .padding({ left: 14, right: 14 })
            .margin({ top: 9 })
            .backgroundColor(this.errorMessage.length > 0 ? this.theme().brandSoft : this.theme().sunken)
            .borderWidth(1)
            .borderColor(this.errorMessage.length > 0 ? this.theme().brand : this.theme().line)
            .borderRadius(12)

            if (this.errorMessage.length > 0) {
              Text(this.errorMessage)
                .width('100%')
                .margin({ top: 8 })
                .fontSize(12)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().brandDeep)
            } else {
              Text('昵称会显示在订单、评价和收货信息里')
                .width('100%')
                .margin({ top: 10 })
                .fontSize(12)
                .lineHeight(18)
                .fontColor(this.theme().muted)
            }
          }
          .width('100%')
          .padding(14)
          .margin({ top: 14, bottom: 16 })
          .backgroundColor(this.theme().surface)
          .borderWidth(1)
          .borderColor(this.theme().line)
          .borderRadius(14)
        }
        .width('100%')
        .padding({ left: 20, right: 20 })
      }
      .width('100%')
      .layoutWeight(1)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      Column() {
        Row() {
          Text('保存修改')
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
          this.saveProfile();
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 26 })
      .backgroundColor(this.theme().tabBar)
      .borderWidth({ top: 1 })
      .borderColor(this.theme().line)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.theme().pageBackground)
  }
}
