import { ThemeColors, resolveTheme } from '../common/Theme';
import { registerDesignTypography } from '../common/Typography';
import { CartManager } from '../viewmodel/CartManager';
import { PersistenceManager } from '../viewmodel/PersistenceManager';
import { ProfileManager } from '../viewmodel/ProfileManager';
import { CartPage } from './Cart';
import { CategoryPage } from './Category';
import { HomePage } from './Home';
import { ProfilePage } from './Profile';

@Entry
@Component
struct Index {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @StorageLink('mainTabIndex') currentIndex: number = 0;
  @StorageLink('cartTotalCount') cartTotalCount: number = 0;
  private tabsController: TabsController = new TabsController();

  aboutToAppear(): void {
    registerDesignTypography(this.getUIContext());
    PersistenceManager.initialize();
    AppStorage.setOrCreate<boolean>('isDarkMode', false);
    CartManager.initialize();
    ProfileManager.initialize();
    AppStorage.setOrCreate<number>('mainTabIndex', 0);
    AppStorage.setOrCreate<string>('categorySelectedId', 'home');
  }

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  @Builder
  private tabBuilder(index: number, title: string, icon: Resource, badge: string) {
    Row() {
      Column({ space: 2 }) {
        Stack({ alignContent: Alignment.TopEnd }) {
          SymbolGlyph(icon)
            .fontSize(22)
            .fontColor([this.currentIndex === index ? this.theme().brandDeep : this.theme().muted])

          if (badge.length > 0) {
            Text(badge)
              .width(16)
              .height(16)
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.theme().onBrand)
              .textAlign(TextAlign.Center)
              .lineHeight(13)
              .backgroundColor(this.theme().brandDeep)
              .borderWidth(1.5)
              .borderColor(this.theme().tabBar)
              .borderRadius(8)
              .offset({ x: 8, y: -5 })
          }
        }

        Text(title)
          .fontSize(10)
          .fontWeight(this.currentIndex === index ? FontWeight.Bold : FontWeight.Medium)
          .fontColor(this.currentIndex === index ? this.theme().brandDeep : this.theme().muted)
          .letterSpacing(0.3)
      }
      .width('92%')
      .height(58)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.currentIndex === index ? this.theme().brandSoft : Color.Transparent)
      .borderRadius(14)
      .accessibilityText(title)
      .accessibilitySelected(this.currentIndex === index)
    }
    .width('100%')
    .height(68)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Tabs({
      barPosition: BarPosition.End,
      index: this.currentIndex,
      controller: this.tabsController
    }) {
      TabContent() {
        HomePage()
      }
      .tabBar(this.tabBuilder(0, '首页', $r('sys.symbol.house'), ''))

      TabContent() {
        CategoryPage()
      }
      .tabBar(this.tabBuilder(1, '分类', $r('sys.symbol.grid'), ''))

      TabContent() {
        CartPage()
      }
      .tabBar(this.tabBuilder(
        2,
        '购物车',
        $r('sys.symbol.cart'),
        this.cartTotalCount > 0 ? this.cartTotalCount.toString() : ''
      ))

      TabContent() {
        ProfilePage()
      }
      .tabBar(this.tabBuilder(3, '我的', $r('sys.symbol.person'), ''))
    }
    .barMode(BarMode.Fixed)
    .barHeight(68)
    .barBackgroundColor(this.theme().tabBar)
    .divider({
      strokeWidth: 1,
      color: this.theme().line
    })
    .animationDuration(180)
    .scrollable(false)
    .onChange((index: number) => {
      this.currentIndex = index;
    })
    .width('100%')
    .height('100%')
    .backgroundColor(this.theme().pageBackground)
  }
}
