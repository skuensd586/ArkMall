import { GoodsCard } from '../components/GoodsCard';
import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import { MOCK_PRODUCTS } from '../viewmodel/MockData';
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
  selectedCategoryId: string = 'home';
  @State selectedSubcategory: string = '全部';
  @State filteredCount: number = 0;
  @State isRefreshing: boolean = false;
  @State isInitialLoading: boolean = false;
  @State initialLoadFailed: boolean = false;
  @State refreshFailed: boolean = false;
  @State loadedCount: number = 0;
  @State isLoadingMore: boolean = false;
  @State hasMoreProducts: boolean = true;

  private productDataSource: ProductDataSource = new ProductDataSource([]);
  private allFilteredProducts: Product[] = [];

  private categories: CategoryEntry[] = [
    { id: 'home', label: '家居生活' },
    { id: 'beauty', label: '美妆个护' },
    { id: 'fashion', label: '服饰鞋包' },
    { id: 'food', label: '食品生鲜' },
    { id: 'digital', label: '数码家电' },
    { id: 'sport', label: '运动户外' },
    { id: 'baby', label: '母婴玩具' },
    { id: 'book', label: '图书文具' },
    { id: 'auto', label: '汽车用品' },
    { id: 'all', label: '全部分类' }
  ];

  aboutToAppear(): void {
    if (!this.isValidCategory(this.selectedCategoryId)) {
      this.selectedCategoryId = 'home';
    }
    this.selectedSubcategory = '全部';
    this.loadInitialCategory();
  }

  onSelectedCategoryChanged(): void {
    if (!this.isValidCategory(this.selectedCategoryId)) {
      this.selectedCategoryId = 'home';
      return;
    }
    this.selectedSubcategory = '全部';
    this.applyFilter();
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

  private subcategories(): string[] {
    switch (this.selectedCategoryId) {
      case 'home':
        return ['全部', '床品', '灯具', '器皿'];
      case 'beauty':
        return ['全部', '精华'];
      case 'fashion':
        return ['全部', '针织', '外套', '包袋', '配饰'];
      case 'food':
        return ['全部', '咖啡'];
      case 'digital':
        return ['全部', '音频', '配件'];
      case 'sport':
        return ['全部', '训练', '恢复'];
      case 'baby':
        return ['全部', '玩具', '婴童'];
      case 'book':
        return ['全部', '阅读'];
      case 'auto':
        return ['全部', '车内', '收纳'];
      default:
        return ['全部'];
    }
  }

  private applyFilter(): void {
    const categoryId: string = this.selectedCategoryId;
    const subcategory: string = this.selectedSubcategory;
    let result: Product[] = MOCK_PRODUCTS.filter((product: Product) => {
      return categoryId === 'all' || product.categoryId === categoryId;
    });

    if (subcategory !== '全部') {
      result = result.filter((product: Product) => {
        return product.subcategory === subcategory;
      });
    }

    this.allFilteredProducts = result;
    this.filteredCount = result.length;
    this.loadedCount = Math.min(10, result.length);
    this.productDataSource.replaceAll(result.slice(0, this.loadedCount));
    this.hasMoreProducts = this.loadedCount < this.filteredCount;
  }

  private selectCategory(categoryId: string): void {
    if (this.selectedCategoryId === categoryId) {
      return;
    }
    this.selectedCategoryId = categoryId;
  }

  private selectSubcategory(subcategory: string): void {
    if (this.selectedSubcategory === subcategory) {
      return;
    }
    this.selectedSubcategory = subcategory;
    this.applyFilter();
  }

  private loadInitialCategory(): void {
    if (this.isInitialLoading && !this.initialLoadFailed) {
      return;
    }
    this.isInitialLoading = true;
    this.initialLoadFailed = false;
    setTimeout(() => {
      if (Math.random() < 0.2) {
        this.isInitialLoading = false;
        this.initialLoadFailed = true;
        return;
      }
      this.applyFilter();
      this.isInitialLoading = false;
    }, 1000);
  }

  private refreshCategory(): void {
    if (this.isRefreshing) {
      return;
    }
    this.isRefreshing = true;
    this.refreshFailed = false;
    setTimeout(() => {
      if (Math.random() < 0.2) {
        this.isRefreshing = false;
        this.refreshFailed = true;
        return;
      }
      this.selectedSubcategory = '全部';
      this.productDataSource.replaceAll([]);
      this.filteredCount = 0;
      setTimeout(() => {
        this.applyFilter();
        this.isRefreshing = false;
      }, 50);
    }, 1000);
  }

  private gridHeight(): number {
    if (this.loadedCount === 0) {
      return 0;
    }
    const rows: number = Math.ceil(this.loadedCount / 2);
    return rows * 202 + (rows - 1) * 12;
  }

  private loadMoreCategory(): void {
    if (this.isLoadingMore || !this.hasMoreProducts || this.isInitialLoading ||
      this.initialLoadFailed || this.isRefreshing) {
      return;
    }
    this.isLoadingMore = true;
    setTimeout(() => {
      const nextCount: number = Math.min(this.filteredCount, this.loadedCount + 10);
      this.loadedCount = nextCount;
      this.productDataSource.replaceAll(this.allFilteredProducts.slice(0, nextCount));
      this.hasMoreProducts = nextCount < this.filteredCount;
      this.isLoadingMore = false;
    }, 700);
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

  @Builder
  private subcategoryChip(subcategory: string) {
    Row() {
      Text(subcategory)
        .fontSize(12)
        .fontWeight(this.selectedSubcategory === subcategory ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.selectedSubcategory === subcategory ?
          this.theme().onBrand : this.theme().textSecondary)
    }
    .height(34)
    .padding({ left: 14, right: 14 })
    .backgroundColor(this.selectedSubcategory === subcategory ?
      this.theme().brandDeep : this.theme().surface)
    .borderWidth(1)
    .borderColor(this.selectedSubcategory === subcategory ?
      this.theme().brandDeep : this.theme().line)
    .borderRadius(17)
    .onClick(() => {
      this.selectSubcategory(subcategory);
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
          Text(`在${this.currentCategoryLabel()}中搜索`)
            .layoutWeight(1)
            .fontSize(13)
            .fontColor(this.theme().muted)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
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
        .width('25%')
        .height('100%')
        .padding({ top: 10, bottom: 20 })
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
        .backgroundColor(this.theme().sand)

        Refresh({ refreshing: this.isRefreshing }) {
          Stack({ alignContent: Alignment.Center }) {
            Scroll() {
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

            if (this.refreshFailed) {
              this.refreshFailedBanner()
            }

            List({ space: 6 }) {
              ForEach(this.subcategories(), (subcategory: string) => {
                ListItem() {
                  this.subcategoryChip(subcategory)
                }
              }, (subcategory: string) => subcategory)
            }
            .width('100%')
            .height(40)
            .listDirection(Axis.Horizontal)
            .scrollBar(BarState.Off)
            .edgeEffect(EdgeEffect.Spring)
            .margin({ top: 8 })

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
                  .height(202)
                }, (product: Product) => `category-${product.id}`)
              }
              .width('100%')
              .height(this.gridHeight())
              .columnsTemplate('1fr 1fr')
              .columnsGap(10)
              .rowsGap(12)
              .scrollBar(BarState.Off)
              .edgeEffect(EdgeEffect.None)
              .enableScrollInteraction(false)
              .cachedCount(4)
              .margin({ top: 12 })
            } else {
              Column({ space: 8 }) {
                SymbolGlyph($r('sys.symbol.bag'))
                  .fontSize(28)
                  .fontColor([this.theme().disabled])
                Text('暂无相关商品')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.theme().ink)
                Text('试试切换其他分类')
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
              Text(this.hasMoreProducts ?
                (this.isLoadingMore ? '加载中...' : '上滑加载更多') : '—— 已经到底了 ——')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.theme().brandDeep)
            }
            .width('100%')
            .height(44)
            .justifyContent(FlexAlign.Center)
            .margin({ top: 18, bottom: 12 })
            .borderWidth(1)
            .borderColor(this.theme().line)
            .borderRadius(10)
            }
            .width('100%')
            .padding({ left: 12, right: 16, top: 10, bottom: 12 })
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .height('100%')
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
          .backgroundColor(this.theme().pageBackground)
          .onReachEnd(() => {
            this.loadMoreCategory();
          })

          if (this.isInitialLoading || this.initialLoadFailed) {
            this.initialLoadOverlay()
          }
          }
            .width('100%')
            .height('100%')
        }
        .width('75%')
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
