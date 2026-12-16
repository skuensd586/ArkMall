import { resolveTheme, ThemeColors } from '../common/Theme';
import { PageTitle, SaleClock } from '../components/MallControls';
import { FLASH_SALE_PRODUCTS } from '../viewmodel/MockData';
import { Product } from '../viewmodel/Product';
import { GoodsCard } from '../components/GoodsCard';

@Entry
@Component
struct FlashSale {
  @StorageLink('isDarkMode') dark: boolean = false;

  private theme(): ThemeColors {
    return resolveTheme(this.dark);
  }

  build() {
    Column() {
      PageTitle({ title: '限时闪购' })
      Row() {
        Text('今日场 · 距结束').fontSize(14).fontColor(this.theme().textBody).layoutWeight(1)
        SaleClock()
      }
      .width('100%').margin({ bottom: 16 })
      Scroll() {
        GridRow({ columns: 2, gutter: { x: 12, y: 14 } }) {
          ForEach(FLASH_SALE_PRODUCTS, (product: Product) => {
            GridCol() {
              GoodsCard({ product: product, flashMode: true, sourceTab: 'sale' })
            }
          }, (product: Product) => product.id)
        }
        .width('100%').padding({ bottom: 24 })
      }
      .layoutWeight(1).align(Alignment.Top).scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .padding({ left: 20, right: 20 })
    .backgroundColor(this.theme().pageBackground)
  }
}
