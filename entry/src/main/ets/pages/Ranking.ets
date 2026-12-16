import { listingPrice } from '../common/ProductPresentation';
import { openPage } from '../common/OpenPage';
import { resolveTheme, ThemeColors } from '../common/Theme';
import { PageTitle, ChoiceBar } from '../components/MallControls';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { rankingProducts, SortMode } from '../viewmodel/Catalog';
import { Product } from '../viewmodel/Product';
import { MOCK_PRODUCTS } from '../viewmodel/MockData';

@Entry
@Component
struct Ranking {
  @StorageLink('isDarkMode') dark: boolean = false;
  @State tab: number = 0;
  @State category: string = '';
  @State products: Product[] = [];
  private categories: string[] = [];

  aboutToAppear(): void {
    MOCK_PRODUCTS.forEach((product: Product) => {
      if (!this.categories.includes(product.categoryId)) {
        this.categories.push(product.categoryId);
      }
    });
    this.category = this.categories[0];
    this.refresh();
  }

  private refresh(): void {
    this.products = rankingProducts(this.tab === 2 ? this.category : 'all',
      this.tab === 1 ? SortMode.NEWEST : SortMode.SALES);
  }

  private categoryName(id: string): string {
    return MOCK_PRODUCTS.find((product: Product) => product.categoryId === id)?.category ?? id;
  }

  private theme(): ThemeColors {
    return resolveTheme(this.dark);
  }

  build() {
    Column() {
      PageTitle({ title: '商品排行榜' })
      ChoiceBar({ options: ['热销榜', '新品榜', '分类榜'], active: this.tab,
        onSelect: (index: number) => {
          this.tab = index;
          this.refresh();
        } })
      if (this.tab === 2) {
        Scroll() {
          Row({ space: 18 }) {
            ForEach(this.categories, (id: string) => {
              Text(this.categoryName(id)).height(44).fontSize(14)
                .fontColor(this.category === id ? this.theme().brandDeep : this.theme().muted)
                .fontWeight(this.category === id ? FontWeight.Bold : FontWeight.Normal)
                .onClick(() => {
                  this.category = id;
                  this.refresh();
                })
            }, (id: string) => id)
          }
        }
        .width('100%').scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off)
      }
      List() {
        ForEach(this.products, (product: Product, index: number) => {
          ListItem() {
            Row({ space: 12 }) {
              Text((index + 1).toString().padStart(2, '0'))
                .width(26).fontFamily(DISPLAY_FONT_FAMILY).fontSize(22)
                .fontColor(index < 3 ? this.theme().brandDeep : this.theme().rankNumber)
              Image($rawfile(product.image)).width(62).height(62).objectFit(ImageFit.Cover).borderRadius(10)
              Column({ space: 5 }) {
                Text(product.title).fontSize(14).fontWeight(FontWeight.Bold).fontColor(this.theme().ink)
                  .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(product.salesText).fontSize(12).fontColor(this.theme().muted)
              }
              .layoutWeight(1).alignItems(HorizontalAlign.Start)
              Text(`¥${listingPrice(product)}`).fontSize(16).fontWeight(FontWeight.Bold).fontColor(this.theme().brandDeep)
            }
            .width('100%').padding(12).backgroundColor(this.theme().surface)
            .onClick(() => {
              openPage(this.getUIContext(), {
                url: 'pages/Detail', params: { productId: product.id, sourceTab: 'ranking' }
              });
            })
          }
        }, (product: Product, index: number) => `${index}-${product.id}`)
      }
      .width('100%').layoutWeight(1).borderRadius(14).clip(true)
      .divider({ strokeWidth: 1, color: this.theme().line })
      .margin({ top: 12, bottom: 20 }).scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .padding({ left: 20, right: 20 })
    .backgroundColor(this.theme().pageBackground)
  }
}
