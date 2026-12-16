import { resolveTheme, ThemeColors } from '../common/Theme';
import { ChoiceBar, PageTitle } from '../components/MallControls';
import { GoodsCard } from '../components/GoodsCard';
import { SortMode } from '../viewmodel/Catalog';
import { SearchListing, searchListings } from '../viewmodel/SearchListings';

@Entry
@Component
struct ProductSearch {
  @StorageLink('isDarkMode') dark: boolean = false;
  @StorageLink('searchHistoryJson') saved: string = '[]';
  @StorageLink('cartTotalCount') cartCount: number = 0;
  @State history: string[] = [];
  @State query: string = '';
  @State results: SearchListing[] = [];
  @State sortMode: SortMode = SortMode.DEFAULT;
  @State showRange: boolean = false;
  @State lower: string = '';
  @State upper: string = '';
  @State draftLower: string = '';
  @State draftUpper: string = '';
  @State rangeError: string = '';
  private scroller: Scroller = new Scroller();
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
    this.sortMode = SortMode.DEFAULT;
    this.clearRange();
    this.searched = true;
    const recent = this.history.filter((word: string) => word !== this.query);
    recent.unshift(this.query);
    this.history = recent.slice(0, 10);
    this.saved = JSON.stringify(this.history);
  }

  private updateResults(): void {
    this.results = searchListings(this.query, this.sortMode, Number(this.lower),
      this.upper.length > 0 ? Number(this.upper) : Number.MAX_SAFE_INTEGER);
    this.scroller.scrollTo({ xOffset: 0, yOffset: 0 });
  }

  private clearRange(): void {
    this.lower = '';
    this.upper = '';
    this.rangeError = '';
    this.showRange = false;
    this.updateResults();
  }

  private applyRange(): void {
    if (!/^\d*$/.test(this.draftLower) || !/^\d*$/.test(this.draftUpper)) {
      this.rangeError = '请输入整数金额';
      return;
    }
    if (this.draftUpper.length > 0 && Number(this.draftLower) > Number(this.draftUpper)) {
      this.rangeError = '最低价不能高于最高价';
      return;
    }
    this.lower = this.draftLower;
    this.upper = this.draftUpper;
    this.rangeError = '';
    this.showRange = false;
    this.updateResults();
  }

  private filtered(): boolean {
    return this.lower.length > 0 || this.upper.length > 0;
  }

  @Builder
  private filters() {
    Row({ space: 8 }) {
      Column() {
        ChoiceBar({
          options: ['综合', '销量', this.sortMode === SortMode.PRICE_DESC ? '价格 ↓' : '价格 ↑'],
          active: Math.min(this.sortMode, 2),
          onSelect: (index: number) => {
            this.sortMode = index === 2 && this.sortMode === SortMode.PRICE_ASC ? SortMode.PRICE_DESC : index;
            this.updateResults();
          }
        })
      }.layoutWeight(1)
      Text(this.showRange ? '收起' : (this.filtered() ? '已筛选' : '筛选'))
        .fontSize(14).textAlign(TextAlign.Center).height(44).width(72).borderRadius(12)
        .backgroundColor(this.filtered() || this.showRange ? this.theme().brandSoft : this.theme().surface)
        .fontColor(this.theme().brandDeep)
        .onClick(() => {
          this.draftLower = this.lower;
          this.draftUpper = this.upper;
          this.rangeError = '';
          this.showRange = !this.showRange;
        })
    }
    .width('100%').margin({ bottom: 10 })
    if (this.showRange) {
      Row({ space: 6 }) {
        TextInput({ text: this.draftLower, placeholder: '最低价' })
          .type(InputType.Number).maxLength(7).fontSize(13).height(44).layoutWeight(1)
          .fontColor(this.theme().ink).placeholderColor(this.theme().muted)
          .backgroundColor(this.theme().surface).borderRadius(10)
          .onChange((value: string) => { this.draftLower = value; this.rangeError = ''; })
          .onSubmit(() => this.applyRange())
        Text('–').fontColor(this.theme().muted)
        TextInput({ text: this.draftUpper, placeholder: '最高价' })
          .type(InputType.Number).maxLength(7).fontSize(13).height(44).layoutWeight(1)
          .fontColor(this.theme().ink).placeholderColor(this.theme().muted)
          .backgroundColor(this.theme().surface).borderRadius(10)
          .onChange((value: string) => { this.draftUpper = value; this.rangeError = ''; })
          .onSubmit(() => this.applyRange())
        Text('重置').fontSize(14).width(44).height(44).textAlign(TextAlign.Center)
          .fontColor(this.theme().textSecondary).onClick(() => this.clearRange())
        Button('确定').width(60).height(44).fontSize(14).fontColor(this.theme().onBrand)
          .backgroundColor(this.theme().brandDeep).onClick(() => this.applyRange())
      }.width('100%').margin({ bottom: 10 })
      if (this.rangeError.length > 0) {
        Text(this.rangeError).width('100%').fontColor(this.theme().brandDeep).fontSize(13).margin({ bottom: 8 })
      }
    }
    Row() {
      Text(`找到 ${this.results.length} 件商品`).fontSize(13).fontColor(this.theme().muted)
      Blank()
      if (this.filtered()) {
        Text(`¥${this.lower || '0'} – ${this.upper ? '¥' + this.upper : '不限'}  ×`)
          .fontSize(13).fontColor(this.theme().brandDeep).height(38)
          .accessibilityText('清除价格筛选').onClick(() => this.clearRange())
      }
    }.width('100%').margin({ bottom: 10 })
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
      if (this.searched) {
        this.filters()
      }
      Stack({ alignContent: Alignment.BottomEnd }) {
        Scroll(this.scroller) {
          Column({ space: 12 }) {
            if (this.searched && this.results.length > 0) {
              GridRow({ columns: 2, gutter: { x: 12, y: 14 } }) {
                ForEach(this.results, (item: SearchListing) => {
                  GridCol() {
                    GoodsCard({
                      product: item.product, sourceTab: 'search', preferredSpec: item.specs[0],
                      matchedSpecs: item.specs
                    })
                  }
                }, (item: SearchListing) => `${item.product.id}-${item.specs.join('|')}`)
              }
            } else if (this.searched && this.filtered()) {
              Text('这个价格区间内没有匹配的商品')
                .width('100%').margin({ top: 40 }).fontSize(14).fontColor(this.theme().muted)
                .textAlign(TextAlign.Center)
              Text('清除价格筛选').width('100%').height(44).fontSize(14).fontColor(this.theme().brandDeep)
                .textAlign(TextAlign.Center).onClick(() => this.clearRange())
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
