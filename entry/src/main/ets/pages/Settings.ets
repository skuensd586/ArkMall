import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';

@Entry
@Component
struct Settings {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  @Builder
  private filterIcon() {
    Column({ space: 2 }) {
      Row()
        .width(18)
        .height(1.8)
        .backgroundColor(this.theme().brandDeep)
        .borderRadius(1)
      Row()
        .width(12)
        .height(1.8)
        .backgroundColor(this.theme().brandDeep)
        .borderRadius(1)
      Row()
        .width(6)
        .height(1.8)
        .backgroundColor(this.theme().brandDeep)
        .borderRadius(1)
    }
    .width(20)
    .height(20)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  private themeDot(lightColor: string, darkColor: string) {
    Row() {
      Row()
        .width('50%')
        .height('100%')
        .backgroundColor(lightColor)
      Row()
        .width('50%')
        .height('100%')
        .backgroundColor(darkColor)
    }
    .width(12)
    .height(12)
    .borderRadius(6)
    .clip(true)
    .borderWidth(1)
    .borderColor(this.theme().line)
  }

  @Builder
  private themeCard(title: string, darkTheme: boolean, lightColor: string, darkColor: string) {
    Row({ space: 7 }) {
      this.themeDot(lightColor, darkColor)
      Text(title)
        .fontSize(12)
        .fontWeight(this.isDarkMode === darkTheme ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.isDarkMode === darkTheme ? this.theme().brandDeep : this.theme().textSecondary)
    }
    .layoutWeight(1)
    .height(44)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.isDarkMode === darkTheme ? this.theme().selectedSurface : this.theme().sunken)
    .borderWidth(1)
    .borderColor(this.isDarkMode === darkTheme ? this.theme().brand : this.theme().line)
    .borderRadius(12)
    .onClick(() => {
      this.isDarkMode = darkTheme;
    })
    .accessibilityText(`切换到${title}`)
    .accessibilitySelected(this.isDarkMode === darkTheme)
  }

  build() {
    Column() {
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
          Text('SETTINGS')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().brandDeep)
            .letterSpacing(1.6)
          Text('设置')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().ink)
            .fontFamily(DISPLAY_FONT_FAMILY)
            .lineHeight(29)
        }
        .width('100%')
        .padding({ top: 4 })
        .alignItems(HorizontalAlign.Start)

        Column() {
          Row({ space: 12 }) {
            this.filterIcon()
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
            this.themeCard('暖橙柔光', false, '#F7F2EA', '#C85A1E')
            this.themeCard('暗夜青柠', true, '#0B0B0C', '#D9FF3D')
          }
          .width('100%')
          .padding({ left: 14, right: 14, bottom: 14 })
        }
        .width('100%')
        .margin({ top: 18 })
        .backgroundColor(this.theme().surface)
        .borderWidth(1)
        .borderColor(this.theme().line)
        .borderRadius(14)
        .clip(true)

        Column() {
          Row({ space: 12 }) {
            SymbolGlyph($r('sys.symbol.bag'))
              .fontSize(20)
              .fontColor([this.theme().brandDeep])
            Text('应用名称')
              .layoutWeight(1)
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.theme().ink)
            Text('ArkMall')
              .fontSize(12)
              .fontColor(this.theme().muted)
          }
          .width('100%')
          .height(52)
          .padding({ left: 14, right: 14 })

          Divider()
            .strokeWidth(1)
            .color(this.theme().line)

          Row({ space: 12 }) {
            SymbolGlyph($r('sys.symbol.info_circle'))
              .fontSize(20)
              .fontColor([this.theme().brandDeep])
            Text('版本')
              .layoutWeight(1)
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.theme().ink)
            Text('v1.0.0')
              .fontSize(12)
              .fontColor(this.theme().muted)
          }
          .width('100%')
          .height(52)
          .padding({ left: 14, right: 14 })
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
      .padding({ left: 20, right: 20, bottom: 36 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Start)
    .backgroundColor(this.theme().pageBackground)
  }
}
