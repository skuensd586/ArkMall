import { simulateLoadFailure } from '../common/LoadingSimulation';
import { GoodsCard } from '../components/GoodsCard';
import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { catalogProducts, SortMode } from '../viewmodel/Catalog';
import { ChoiceBar } from '../components/MallControls';
import { Product } from '../viewmodel/Product';
import { ProductDataSource } from '../viewmodel/ProductDataSource';

interface CategoryEntry {
  id: string;
  label: string;
}

@Component
export struct CategoryPage {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @StorageLink('categorySelectedId')
  @Watch('onSelectedCategoryChanged')
  selectedCategoryId: string = 'all';
  @StorageLink('categoryQuery') @Watch('onSelectedCategoryChanged') query: string = '';
  @StorageLink('categorySort') @Watch('onSelectedCategoryChanged') sortMode: number = SortMode.DEFAULT;
  @State filteredCount: number = 0;
  @State isRefreshing: boolean = false;
  @State isInitialLoading: boolean = false;
  @State initialLoadFailed: boolean = false;
  @State refreshFailed: boolean = false;
  @State loadedCount: number = 0;
  @State isLoadingMore: boolean = false;
  @State hasMoreProducts: boolean = true;
  @State loadMoreFailed: boolean = false;

  private productDataSource: ProductDataSource = new ProductDataSource([]);
  private allFilteredProducts: Product[] = [];
  private categoryScroller: Scroller = new Scroller();
  private loadTimer: number = -1;

  private categories: CategoryEntry[] = [
    { id: 'all', label: '全部分类' },
    { id: 'digital', label: '数码家电' },
    { id: 'beauty', label: '美妆个护' },
    { id: 'fashion', label: '服饰鞋包' },
    { id: 'food', label: '食品生鲜' },
    { id: 'home', label: '家居生活' },
    { id: 'sport', label: '运动户外' },
    { id: 'book', label: '图书文具' },
    { id: 'baby', label: '母婴玩具' },
    { id: 'auto', label: '汽车用品' }
  ];

  aboutToAppear(): void {
    if (!this.isValidCategory(this.selectedCategoryId)) {
      this.selectedCategoryId = 'all';
    }
    if (AppStorage.get<string>('loadedCategoryId') === this.selectedCategoryId &&
      AppStorage.get<string>('loadedCategoryQuery') === this.query) {
      this.applyFilter(AppStorage.get<number>('categoryLoadedCount') ?? 10);
    } else {
      AppStorage.setOrCreate<number>('categoryScrollOffset', 0);
      this.loadInitialCategory();
    }
  }

  aboutToDisappear(): void {
    clearTimeout(this.loadTimer);
  }

  onSelectedCategoryChanged(): void {
    if (!this.isValidCategory(this.selectedCategoryId)) {
      this.selectedCategoryId = 'all';
      return;
    }
    clearTimeout(this.loadTimer);
    this.isInitialLoading = false;
    this.initialLoadFailed = false;
    this.isRefreshing = false;
    this.refreshFailed = false;
    this.isLoadingMore = false;
    AppStorage.setOrCreate<number>('categoryScrollOffset', 0);
    this.applyFilter();
    setTimeout(() => {
      this.categoryScroller.scrollTo({ xOffset: 0, yOffset: 0, animation: { duration: 0 } });
    }, 20);
  }

  private restoreScrollPosition(): void {
    const offset: number = AppStorage.get<number>('categoryScrollOffset') ?? 0;
    if (offset > 0) {
      this.categoryScroller.scrollTo({ xOffset: 0, yOffset: offset, animation: { duration: 0 } });
    }
  }

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  private isValidCategory(categoryId: string): boolean {
    for (let index: number = 0; index < this.categories.length; index++) {
      if (this.categories[index].id === categoryId) {
        return true;
      }
    }
    return false;
  }

  private currentCategoryLabel(): string {
    const selectedId: string = this.selectedCategoryId;
    for (let index: number = 0; index < this.categories.length; index++) {
      if (this.categories[index].id === selectedId) {
        return this.categories[index].label;
      }
    }
    return '分类';
  }

  private applyFilter(count: number = 10): void {
    this.allFilteredProducts = catalogProducts(this.selectedCategoryId, this.query, this.sortMode);
    this.filteredCount = this.allFilteredProducts.length;
    this.showProducts(count);
  }

  private showProducts(count: number, append: boolean = false): void {
    this.loadMoreFailed = false;
    this.loadedCount = Math.min(count, this.filteredCount);
    if (append) {
      this.productDataSource.append(this.allFilteredProducts.slice(this.productDataSource.totalCount(), this.loadedCount));
    } else {
      this.productDataSource.replaceAll(this.allFilteredProducts.slice(0, this.loadedCount));
    }
    this.hasMoreProducts = this.loadedCount < this.filteredCount;
    AppStorage.setOrCreate<string>('loadedCategoryId', this.selectedCategoryId);
    AppStorage.setOrCreate<string>('loadedCategoryQuery', this.query);
    AppStorage.setOrCreate<number>('categoryLoadedCount', this.loadedCount);
  }

  private selectCategory(categoryId: string): void {
    if (this.selectedCategoryId === categoryId) {
      return;
    }
    this.selectedCategoryId = categoryId;
  }

  private loadInitialCategory(): void {
    if (this.isInitialLoading && !this.initialLoadFailed) {
      return;
    }
    const retry: boolean = this.initialLoadFailed;
    this.isInitialLoading = true;
    this.initialLoadFailed = false;
    this.loadTimer = setTimeout(() => {
      if (simulateLoadFailure(retry)) {
        this.isInitialLoading = false;
        this.initialLoadFailed = true;
        return;
      }
      this.applyFilter();
      this.isInitialLoading = false;
    }, 0);
  }

  private refreshCategory(): void {
    if (this.isRefreshing || this.isInitialLoading || this.initialLoadFailed) {
      return;
    }
    clearTimeout(this.loadTimer);
    this.isLoadingMore = false;
    const retry: boolean = this.refreshFailed;
    this.isRefreshing = true;
    this.refreshFailed = false;
    this.loadTimer = setTimeout(() => {
      this.isRefreshing = false;
      if (simulateLoadFailure(retry)) {
        this.refreshFailed = true;
        return;
      }
      this.applyFilter();
    }, 0);
  }

  private gridHeight(): number {
    if (this.loadedCount === 0) {
      return 0;
    }
    const rows: number = Math.ceil(this.loadedCount / 2);
    return rows * 206 + (rows - 1) * 12;
  }

  private loadMoreCategory(): void {
    if (this.isLoadingMore || !this.hasMoreProducts || this.isInitialLoading ||
      this.initialLoadFailed || this.isRefreshing) {
      return;
    }
    const retry: boolean = this.loadMoreFailed;
    this.isLoadingMore = true;
    this.loadMoreFailed = false;
    this.loadTimer = setTimeout(() => {
      this.isLoadingMore = false;
      if (simulateLoadFailure(retry)) {
        this.loadMoreFailed = true;
        return;
      }
      this.showProducts(this.loadedCount + 10, true);
    }, 0);
  }

  @Builder
  private initialLoadOverlay() {
    Column({ space: 12 }) {
      if (this.isInitialLoading) {
        LoadingProgress()
          .width(32)
          .height(32)
          .color(this.theme().brandDeep)
        Text('正在加载分类商品...')
          .fontSize(12)
          .fontColor(this.theme().muted)
      } else {
        SymbolGlyph($r('sys.symbol.info_circle'))
          .fontSize(40)
          .fontColor([this.theme().brandDeep])
        Text('网络加载失败')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().ink)
        Text('请检查网络后重试')
          .fontSize(11)
          .fontColor(this.theme().muted)
        Row() {
          Text('重试')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().onBrand)
        }
        .height(38)
        .padding({ left: 20, right: 20 })
        .backgroundColor(this.theme().brandDeep)
        .borderRadius(19)
        .onClick(() => {
          this.loadInitialCategory();
        })
      }
    }
    .width('88%')
    .height(200)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.theme().surface)
    .borderWidth(1)
    .borderColor(this.theme().line)
    .borderRadius(14)
    .shadow({
      radius: 14,
      color: this.theme().shadow,
      offsetY: 5
    })
  }

  @Builder
  private refreshFailedBanner() {
    Column({ space: 7 }) {
      Row({ space: 6 }) {
        SymbolGlyph($r('sys.symbol.info_circle'))
          .fontSize(15)
          .fontColor([this.theme().brandDeep])
        Text('刷新失败，已保留原商品列表')
          .fontSize(11)
          .fontColor(this.theme().textSecondary)
      }
      .width('100%')

      Row() {
        Text('重试')
          .fontSize(11)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().brandDeep)
      }
      .height(30)
      .padding({ left: 12, right: 12 })
      .backgroundColor(this.theme().surface)
      .borderRadius(15)
      .onClick(() => {
        this.refreshCategory();
      })
    }
    .width('100%')
    .padding(10)
    .backgroundColor(this.theme().brandSoft)
    .borderRadius(10)
  }

  @Builder
  private railItem(category: CategoryEntry) {
    Stack({ alignContent: Alignment.Start }) {
      Row() {
        Text(category.label)
          .fontSize(13)
          .fontWeight(this.selectedCategoryId === category.id ? FontWeight.Bold : FontWeight.Medium)
          .fontColor(this.selectedCategoryId === category.id ?
            this.theme().brandDeep : this.theme().textBody)
          .maxLines(1)
      }
      .width('100%')
      .height(48)
      .padding({ left: 12, right: 6 })
      .justifyContent(FlexAlign.Start)
      .backgroundColor(this.selectedCategoryId === category.id ?
        this.theme().surface : Color.Transparent)
      .borderRadius(8)

      if (this.selectedCategoryId === category.id) {
        Row()
          .width(3)
          .height(24)
          .backgroundColor(this.theme().brand)
          .borderRadius(2)
      }
    }
    .width('100%')
    .height(48)
    .margin({ left: 5, right: 5 })
    .accessibilityText(category.label)
    .accessibilitySelected(this.selectedCategoryId === category.id)
    .onClick(() => {
      this.selectCategory(category.id);
    })
  }

  build() {
    Column() {
      Row() {
        Column({ space: 5 }) {
          Text('CATEGORIES')
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().brandDeep)
            .letterSpacing(1.8)
          Text('分类')
            .fontSize(28)
            .fontWeight(FontWeight.Normal)
            .fontColor(this.theme().ink)
            .fontFamily(DISPLAY_FONT_FAMILY)
            .lineHeight(31)
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Row() {
          SymbolGlyph($r('sys.symbol.magnifyingglass'))
            .fontSize(22)
            .fontColor([this.theme().brandDeep])
        }
        .width(44)
        .height(44)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.theme().brandSoft)
        .borderWidth(1)
        .borderColor(this.theme().edge)
        .borderRadius(12)
        .accessibilityText('搜索商品')
        .onClick(() => {
          this.getUIContext().getFocusController().requestFocus('categorySearch');
        })
      }
      .width('100%')
      .height(64)
      .padding({ left: 20, right: 20, top: 4 })
      .alignItems(VerticalAlign.Bottom)

      Row() {
        Row({ space: 10 }) {
          SymbolGlyph($r('sys.symbol.magnifyingglass'))
            .fontSize(18)
            .fontColor([this.theme().ink])
          TextInput({ text: this.query, placeholder: `在${this.currentCategoryLabel()}中搜索` })
            .id('categorySearch')
            .layoutWeight(1)
            .height(40)
            .padding(0)
            .backgroundColor(Color.Transparent)
            .fontSize(13)
            .fontColor(this.theme().ink)
            .placeholderColor(this.theme().muted)
            .enterKeyType(EnterKeyType.Search)
            .onChange((value: string) => {
              this.query = value;
            })
          Row() {
            SymbolGlyph($r('sys.symbol.qrcode'))
              .fontSize(17)
              .fontColor([this.theme().brandDeep])
          }
          .width(34)
          .height(34)
          .justifyContent(FlexAlign.Center)
          .backgroundColor(this.theme().brandSoft)
          .borderRadius(8)
        }
        .width('100%')
        .height(44)
        .padding({ left: 14, right: 5 })
        .backgroundColor(this.theme().surface)
        .borderWidth(1)
        .borderColor(this.theme().line)
        .borderRadius(12)
      }
      .width('100%')
      .padding({ left: 20, right: 20 })
      .margin({ top: 10 })

      Row() {
        List({ space: 2 }) {
          ForEach(this.categories, (category: CategoryEntry) => {
            ListItem() {
              this.railItem(category)
            }
            .height(48)
          }, (category: CategoryEntry) => category.id)
        }
        .width(92)
        .height('100%')
        .padding({ top: 10, bottom: 20 })
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
        .backgroundColor(this.theme().sand)

        Refresh({ refreshing: this.isRefreshing }) {
          Stack({ alignContent: Alignment.TopStart }) {
            Scroll(this.categoryScroller) {
              Column() {
            Row({ space: 8 }) {
              Text(this.currentCategoryLabel())
                .fontSize(22)
                .fontWeight(FontWeight.Normal)
                .fontColor(this.theme().ink)
                .fontFamily(DISPLAY_FONT_FAMILY)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Blank()

              Text(`${this.filteredCount} 件`)
                .fontSize(10)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.theme().brandDeep)
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .backgroundColor(this.theme().brandSoft)
                .borderRadius(12)
            }
            .width('100%')
            .height(38)

            ChoiceBar({
              options: ['综合', '销量', this.sortMode === SortMode.PRICE_DESC ? '价格 ↓' : '价格 ↑'],
              active: Math.min(this.sortMode, 2),
              onSelect: (index: number) => {
                this.sortMode = index === 2 && this.sortMode === SortMode.PRICE_ASC ? SortMode.PRICE_DESC : index;
              }
            })

            if (this.refreshFailed) {
              this.refreshFailedBanner()
            }

            if (this.filteredCount > 0) {
              Grid() {
                LazyForEach(this.productDataSource, (product: Product) => {
                  GridItem() {
                    GoodsCard({
                      product: product,
                      compact: true,
                      sourceTab: 'category'
                    })
                  }
                  .height(206)
                }, (product: Product) => `category-${product.id}`)
              }
              .width('100%')
              .height(this.gridHeight())
              .align(Alignment.TopStart)
              .columnsTemplate('1fr 1fr')
              .columnsGap(10)
              .rowsGap(12)
              .scrollBar(BarState.Off)
              .edgeEffect(EdgeEffect.None)
              .enableScrollInteraction(false)
              .cachedCount(4)
              .margin({ top: 12 })
            } else if (!this.initialLoadFailed && !this.isInitialLoading) {
              Column({ space: 8 }) {
                SymbolGlyph($r('sys.symbol.bag'))
                  .fontSize(28)
                  .fontColor([this.theme().disabled])
                Text('暂无相关商品')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().ink)
                Text(this.query.trim().length > 0 ? '试试其他关键词或分类' : '试试切换其他分类')
                  .fontSize(11)
                  .fontColor(this.theme().muted)
              }
              .width('100%')
              .height(180)
              .justifyContent(FlexAlign.Center)
              .margin({ top: 12 })
              .backgroundColor(this.theme().surface)
              .borderRadius(14)
            }

            Row({ space: 6 }) {
              if (this.isLoadingMore) {
                LoadingProgress()
                  .width(16)
                  .height(16)
                  .color(this.theme().brandDeep)
              }
              Text(this.loadMoreFailed ? '加载失败 · 点击重试' :
                (this.hasMoreProducts ?
                  (this.isLoadingMore ? '加载中...' : '上滑加载更多') : '—— 已经到底了 ——'))
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.theme().brandDeep)
            }
            .width('100%')
            .height(44)
            .justifyContent(FlexAlign.Center)
            .margin({ top: 18, bottom: 12 })
            .visibility(this.initialLoadFailed || this.isInitialLoading || this.filteredCount === 0 ?
              Visibility.None : Visibility.Visible)
            .borderWidth(1)
            .borderColor(this.theme().line)
            .borderRadius(10)
            .onClick(() => {
              this.loadMoreCategory();
            })
            }
            .width('100%')
            .padding({ left: 12, right: 16, top: 10, bottom: 12 })
            .alignItems(HorizontalAlign.Start)
            .align(Alignment.TopStart)
          }
          .width('100%')
          .height('100%')
          .align(Alignment.TopStart)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
          .backgroundColor(this.theme().pageBackground)
          .onReachEnd(() => {
            if (!this.loadMoreFailed) {
              this.loadMoreCategory();
            }
          })
          .onScrollStop(() => {
            AppStorage.setOrCreate<number>('categoryScrollOffset', this.categoryScroller.currentOffset().yOffset);
          })
          .onAppear(() => {
            setTimeout(() => {
              this.restoreScrollPosition();
            }, 40);
          })

          if (this.isInitialLoading || this.initialLoadFailed) {
            this.initialLoadOverlay()
          }
          }
            .width('100%')
            .height('100%')
            .align(Alignment.TopStart)
        }
        .layoutWeight(1)
        .height('100%')
        .onRefreshing(() => {
          this.refreshCategory();
        })
      }
      .width('100%')
      .layoutWeight(1)
      .margin({ top: 14 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.theme().pageBackground)
  }
}
