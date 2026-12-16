import { resolveTheme, ThemeColors } from '../common/Theme';
import { PageTitle } from '../components/MallControls';
import { GoodsCard } from '../components/GoodsCard';
import { catalogProducts, SortMode } from '../viewmodel/Catalog';
import { Product } from '../viewmodel/Product';

@Entry
@Component
struct ProductSearch {
  @StorageLink('isDarkMode') dark: boolean = false;
  @StorageLink('searchHistoryJson') saved: string = '[]';
  @StorageLink('cartTotalCount') cartCount: number = 0;
  @State history: string[] = [];
  @State query: string = '';
  @State results: Product[] = [];
  @State searched: boolean = false;
  private popular: string[] = ['咖啡', '耳机', '羊毛', '精华', '床品', '腕表'];

  aboutToAppear(): void {
    try {
      const saved: string[] = JSON.parse(this.saved) as string[];
      this.history = Array.isArray(saved) ? saved : [];
    } catch (error) {
      this.history = [];
    }
  }

  private search(value: string): void {
    this.query = value.trim();
    if (!this.query) {
      this.searched = false;
      return;
    }
    this.getUIContext().getFocusController().clearFocus();
    this.results = catalogProducts('all', this.query, SortMode.DEFAULT);
    this.searched = true;
    const recent = this.history.filter((word: string) => word !== this.query);
    recent.unshift(this.query);
    this.history = recent.slice(0, 10);
    this.saved = JSON.stringify(this.history);
  }

  @Builder
  private words(items: string[]) {
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach(items, (word: string) => {
        Text(word)
          .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
          .fontSize(14).fontColor(this.theme().textSecondary)
          .padding({ left: 14, right: 14, top: 11, bottom: 11 })
          .backgroundColor(this.theme().surface).borderRadius(20)
          .margin({ right: 8, bottom: 10 })
          .onClick(() => this.search(word))
      }, (word: string) => word)
    }
    .width('100%')
  }

  private theme(): ThemeColors {
    return resolveTheme(this.dark);
  }

  build() {
    Column() {
      PageTitle({ title: '搜索商品' })
      Row({ space: 12 }) {
        TextInput({ text: this.query, placeholder: '搜索商品、品类' })
          .layoutWeight(1).height(46).borderRadius(12).fontSize(14)
          .fontColor(this.theme().ink).placeholderColor(this.theme().muted)
          .backgroundColor(this.theme().surface).maxLength(40)
          .enterKeyType(EnterKeyType.Search)
          .defaultFocus(true)
          .onChange((value: string) => {
            if (this.query !== value) {
              this.query = value;
              this.searched = false;
            }
          })
          .onSubmit(() => this.search(this.query))
        Button('搜索').height(44).width(72).fontSize(14)
          .backgroundColor(this.theme().brandDeep).fontColor(this.theme().onBrand)
          .onClick(() => this.search(this.query))
      }
      .width('100%').margin({ bottom: 14 })
      Stack({ alignContent: Alignment.BottomEnd }) {
        Scroll() {
          Column({ space: 12 }) {
            if (this.searched && this.results.length > 0) {
              Text(`找到 ${this.results.length} 件商品`).fontSize(13).fontColor(this.theme().muted)
              GridRow({ columns: 2, gutter: { x: 12, y: 14 } }) {
                ForEach(this.results, (product: Product) => {
                  GridCol() {
                    GoodsCard({ product: product, sourceTab: 'search' })
                  }
                }, (product: Product) => product.id)
              }
            } else {
              if (this.searched) {
                Text('没有找到匹配的商品，换个关键词试试')
                  .width('100%').height(100).fontSize(14).fontColor(this.theme().muted).textAlign(TextAlign.Center)
              } else if (this.history.length > 0) {
                Row() {
                  Text('最近搜索').layoutWeight(1).fontSize(17).fontWeight(FontWeight.Bold).fontColor(this.theme().ink)
                  Text('清空').height(44).fontSize(13).fontColor(this.theme().muted)
                    .onClick(() => {
                      this.history = [];
                      this.saved = '[]';
                    })
                }
                .width('100%')
                this.words(this.history)
              }
              Text('热门搜索').fontSize(17).fontWeight(FontWeight.Bold).fontColor(this.theme().ink)
              this.words(this.popular)
            }
          }
          .alignItems(HorizontalAlign.Start).width('100%').padding({ bottom: this.searched ? 88 : 24 })
        }
        .width('100%').height('100%').align(Alignment.Top).scrollBar(BarState.Off)

        if (this.searched) {
          Stack({ alignContent: Alignment.TopEnd }) {
            Row() {
              SymbolGlyph($r('sys.symbol.cart')).fontSize(24).fontColor([this.theme().onBrand])
            }
            .justifyContent(FlexAlign.Center).width(54).height(54)
            .backgroundColor(this.theme().brandDeep).borderRadius(27)
            if (this.cartCount > 0) {
              Text(this.cartCount > 99 ? '99+' : this.cartCount.toString())
                .fontSize(11).fontWeight(FontWeight.Bold).fontColor(this.theme().brandDeep)
                .textAlign(TextAlign.Center).height(21).width(this.cartCount > 99 ? 30 : 23)
                .backgroundColor(this.theme().surface).borderRadius(11)
                .borderWidth(1).borderColor(this.theme().brandDeep)
            }
          }
          .margin({ bottom: 20 })
          .accessibilityText(`购物车，共 ${this.cartCount} 件商品`)
          .onClick(() => {
            AppStorage.setOrCreate<number>('mainTabIndex', 2);
            this.getUIContext().getRouter().back({ url: 'pages/Index' });
          })
        }
      }
      .width('100%').layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .padding({ left: 20, right: 20 })
    .backgroundColor(this.theme().pageBackground)
  }
}
