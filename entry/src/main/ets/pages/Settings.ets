import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';

@Entry
@Component
struct Settings {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  build() {
    Column() {
      Row({ space: 12 }) {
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

        Column({ space: 5 }) {
          Text('PREFERENCES')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().brandDeep)
            .letterSpacing(1.6)
          Text('设置')
            .fontSize(26)
            .fontWeight(FontWeight.Normal)
            .fontColor(this.theme().ink)
            .fontFamily(DISPLAY_FONT_FAMILY)
            .lineHeight(29)
        }
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .alignItems(VerticalAlign.Bottom)
      .padding({ top: 12 })

      Column() {
        Row({ space: 12 }) {
          Row() {
            SymbolGlyph($r('sys.symbol.paintpalette'))
              .fontSize(21)
              .fontColor([this.theme().brandDeep])
          }
          .width(42)
          .height(42)
          .justifyContent(FlexAlign.Center)
          .backgroundColor(this.theme().tile)
          .borderRadius(12)

          Column({ space: 4 }) {
            Text('深色模式')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().ink)
            Text(this.isDarkMode ? '暗夜青柠已启用' : '暖橙柔光已启用')
              .fontSize(12)
              .fontColor(this.theme().muted)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          Toggle({
            type: ToggleType.Switch,
            isOn: this.isDarkMode
          })
            .selectedColor(this.theme().brandDeep)
            .switchPointColor(this.isDarkMode ? this.theme().onBrand : this.theme().surface)
            .switchStyle({
              unselectedColor: this.theme().line,
              pointColor: this.theme().surface
            })
            .onChange((isOn: boolean) => {
              this.isDarkMode = isOn;
            })
        }
        .width('100%')
        .height(72)
        .padding({ left: 14, right: 14 })

        Divider()
          .strokeWidth(1)
          .color(this.theme().line)
          .margin({ left: 14, right: 14 })

        Row({ space: 12 }) {
          SymbolGlyph($r('sys.symbol.paintpalette'))
            .fontSize(20)
            .fontColor([this.theme().brandDeep])
          Text('当前主题')
            .layoutWeight(1)
            .fontSize(13)
            .fontColor(this.theme().ink)
          Text(this.isDarkMode ? '暗夜青柠' : '暖橙柔光')
            .fontSize(12)
            .fontColor(this.theme().muted)
        }
        .width('100%')
        .height(52)
        .padding({ left: 14, right: 14 })
      }
      .width('100%')
      .margin({ top: 22 })
      .backgroundColor(this.theme().surface)
      .borderWidth(1)
      .borderColor(this.theme().line)
      .borderRadius(14)
      .shadow({
        radius: 16,
        color: this.theme().shadow,
        offsetY: 6
      })

      Text('主题切换会同步应用到首页、分类、购物车和我的页面。')
        .width('100%')
        .margin({ top: 12 })
        .padding({ left: 4, right: 4 })
        .fontSize(12)
        .lineHeight(18)
        .fontColor(this.theme().muted)

      Blank()
    }
    .width('100%')
    .height('100%')
    .padding({ left: 20, right: 20, bottom: 24 })
    .backgroundColor(this.theme().pageBackground)
  }
}
