import { resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';

@Component
export struct PageTitle {
  @StorageLink('isDarkMode') dark: boolean = false;
  @Prop title: string = '';
  @Prop action: string = '';
  onAction: () => void = () => {};

  build() {
    Row({ space: 12 }) {
      Row() {
        SymbolGlyph($r('sys.symbol.chevron_left'))
          .fontSize(21)
          .fontColor([resolveTheme(this.dark).ink])
      }
      .width(44)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(resolveTheme(this.dark).surface)
      .borderWidth(1)
      .borderColor(resolveTheme(this.dark).line)
      .borderRadius(12)
      .accessibilityText('返回')
      .onClick(() => this.getUIContext().getRouter().back())

      Text(this.title)
        .layoutWeight(1)
        .fontSize(25)
        .fontFamily(DISPLAY_FONT_FAMILY)
        .fontColor(resolveTheme(this.dark).ink)
      if (this.action.length > 0) {
        Text(this.action)
          .height(44)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(resolveTheme(this.dark).brandDeep)
          .onClick(() => this.onAction())
      }
    }
    .width('100%')
    .height(70)
  }
}

@Component
export struct ChoiceBar {
  @StorageLink('isDarkMode') dark: boolean = false;
  @Prop options: string[] = [];
  @Prop active: number = 0;
  onSelect: (index: number) => void = () => {};

  build() {
    Row({ space: 4 }) {
      ForEach(this.options, (label: string, index: number) => {
        Row() {
          Text(label)
            .fontSize(13)
            .fontWeight(this.active === index ? FontWeight.Bold : FontWeight.Medium)
            .fontColor(this.active === index ? resolveTheme(this.dark).brandDeep : resolveTheme(this.dark).muted)
        }
        .height(36)
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.active === index ? resolveTheme(this.dark).brandSoft : Color.Transparent)
        .borderRadius(10)
        .accessibilitySelected(this.active === index)
        .onClick(() => this.onSelect(index))
      }, (label: string) => label)
    }
    .height(44)
    .width('100%')
    .padding(4)
    .backgroundColor(resolveTheme(this.dark).surface)
    .borderRadius(12)
  }
}

@Component
export struct PrimaryAction {
  @StorageLink('isDarkMode') dark: boolean = false;
  @Prop label: string = '';
  onPress: () => void = () => {};

  build() {
    Button(this.label)
      .fontSize(15)
      .fontWeight(FontWeight.Bold)
      .fontColor(resolveTheme(this.dark).onBrand)
      .backgroundColor(resolveTheme(this.dark).brandDeep)
      .width('100%')
      .height(50)
      .borderRadius(25)
      .margin({ top: 12, bottom: 20 })
      .onClick(() => this.onPress())
  }
}

@Component
export struct SaleClock {
  @StorageLink('isDarkMode') dark: boolean = false;
  @State remaining: string = '';
  private timer: number = -1;
  private clock: Date = new Date();

  aboutToAppear(): void {
    this.tick();
    this.timer = setInterval(() => this.tick(), 1000);
  }

  aboutToDisappear(): void {
    clearInterval(this.timer);
  }

  private tick(): void {
    const now: number = Date.now();
    this.clock.setTime(now);
    const midnight: number = this.clock.setHours(24, 0, 0, 0);
    const seconds: number = Math.ceil((midnight - now) / 1000);
    this.remaining = [Math.floor(seconds / 3600), Math.floor(seconds / 60) % 60, seconds % 60]
      .map((n: number) => n.toString().padStart(2, '0')).join(':');
  }

  build() {
    Text(this.remaining)
      .height(24)
      .padding({ left: 9, right: 9 })
      .fontSize(12)
      .fontWeight(FontWeight.Bold)
      .fontColor(resolveTheme(this.dark).brandDeep)
      .backgroundColor(resolveTheme(this.dark).brandSoft)
      .borderRadius(12)
  }
}
