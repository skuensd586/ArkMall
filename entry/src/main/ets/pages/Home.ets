import { router } from '@kit.ArkUI';
import { openPage } from '../common/OpenPage';
import { SaleClock } from '../components/MallControls';
import { SortMode, rankingProducts } from '../viewmodel/Catalog';
import { notices, readNoticeIds } from '../viewmodel/Inbox';
import { OrderRecord } from '../viewmodel/Order';
import { GoodsCard } from '../components/GoodsCard';
import { ThemeColors, resolveTheme } from '../common/Theme';
import { DISPLAY_FONT_FAMILY } from '../common/Typography';
import {
  FEATURED_PRODUCTS,
  FLASH_SALE_PRODUCTS
} from '../viewmodel/MockData';
import { Product } from '../viewmodel/Product';
import { ProductDataSource } from '../viewmodel/ProductDataSource';

const RANKING_PRODUCTS: Product[] = rankingProducts('all', SortMode.SALES).slice(0, 3);
const FIRST_PAGE_SIZE: number = 4;
const MORE_PAGE_SIZE: number = 6;

interface HeroSlide {
  eyebrow: string;
  productId: string;
  title: string;
  subtitle: string;
  description: string;
  action: string;
  image: string;
}

interface CategoryItem {
  id: string;
  label: string;
  icon: Resource;
  highlighted: boolean;
}

interface ServiceItem {
  label: string;
  icon: Resource;
}

@Component
export struct HomePage {
  @StorageLink('isDarkMode') isDarkMode: boolean = false;
  @StorageLink('homeScrollTarget') @Watch('scrollToFeatured') scrollTarget: string = '';
  @StorageLink('orders') orders: OrderRecord[] = [];
  @StorageLink('readMessagesJson') readMessages: string = '[]';
  @State isRefreshing: boolean = false;
  @State isInitialLoading: boolean = false;
  @State initialLoadFailed: boolean = false;
  @State refreshFailed: boolean = false;
  @StorageLink('homeFeaturedCount') featuredCount: number = 0;
  @State isLoadingMore: boolean = false;
  @State loadMoreFailed: boolean = false;
  @State heroIndex: number = 0;

  private flashDataSource: ProductDataSource = new ProductDataSource([]);
  private featuredOffset: number = 0;
  private loadTimer: number = -1;
  private homeScroller: Scroller = new Scroller();

  private heroSlides: HeroSlide[] = [
    {
      eyebrow: 'FLASH SALE',
      productId: 'p011',
      title: '6折',
      subtitle: '秋冬精选 200+ 款',
      description: '立减 200',
      action: '立即抢购',
      image: 'product_coat.jpg'
    },
    {
      eyebrow: 'HOME WEEK',
      productId: 'p005',
      title: '8折',
      subtitle: '家居专场 128 件新品',
      description: '亚麻 / 陶器 / 香薰',
      action: '逛逛专场',
      image: 'product_bedding.jpg'
    }
  ];

  private categories: CategoryItem[] = [
    { id: 'all', label: '全部', icon: $r('sys.symbol.grid'), highlighted: true },
    { id: 'digital', label: '数码家电', icon: $r('sys.symbol.phone'), highlighted: false },
    { id: 'beauty', label: '美妆个护', icon: $r('sys.symbol.drop'), highlighted: false },
    { id: 'fashion', label: '服饰鞋包', icon: $r('sys.symbol.shirt'), highlighted: false },
    { id: 'food', label: '食品生鲜', icon: $r('sys.symbol.cup'), highlighted: false },
    { id: 'home', label: '家居生活', icon: $r('sys.symbol.house'), highlighted: false },
    { id: 'sport', label: '运动户外', icon: $r('sys.symbol.dumbbell'), highlighted: false },
    { id: 'book', label: '图书文具', icon: $r('sys.symbol.book'), highlighted: false }
  ];

  private services: ServiceItem[] = [
    { label: '正品保障', icon: $r('sys.symbol.checkmark_shield') },
    { label: '次日达', icon: $r('sys.symbol.truck_box_fill') },
    { label: '7 天无理由', icon: $r('sys.symbol.arrow_counterclockwise') }
  ];

  private theme(): ThemeColors {
    return resolveTheme(this.isDarkMode);
  }

  private unreadBadge(): string {
    const read = readNoticeIds(this.readMessages);
    const count = notices(this.orders).filter((item) => !read.includes(item.id)).length;
    return count === 0 ? '' : (count > 99 ? '99+' : count.toString());
  }

  private openProduct(productId: string): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/Detail',
      params: {
        productId: productId,
        sourceTab: 'home'
      }
    }, router.RouterMode.Single, (error) => {
      if (error) {
        console.error(`Failed to open detail: ${error.code} ${error.message}`);
      }
    });
  }

  private openCategory(categoryId: string): void {
    AppStorage.setOrCreate<string>('categoryQuery', '');
    AppStorage.setOrCreate<string>('categorySelectedId', categoryId);
    AppStorage.setOrCreate<number>('mainTabIndex', 1);
  }

  aboutToAppear(): void {
    if (this.featuredCount > 0) {
      this.flashDataSource.replaceAll(FLASH_SALE_PRODUCTS);
      return;
    }
    this.loadInitialHome();
  }

  aboutToDisappear(): void {
    clearTimeout(this.loadTimer);
  }

  private loadProducts(): void {
    this.flashDataSource.replaceAll(FLASH_SALE_PRODUCTS);
    this.featuredCount = Math.min(FIRST_PAGE_SIZE, FEATURED_PRODUCTS.length);
    this.loadMoreFailed = false;
  }

  private loadInitialHome(): void {
    if (this.isInitialLoading && !this.initialLoadFailed) {
      return;
    }
    const retry: boolean = this.initialLoadFailed;
    this.isInitialLoading = true;
    this.initialLoadFailed = false;
    this.loadTimer = setTimeout(() => {
      if (!retry && Math.random() < 0.2) {
        this.isInitialLoading = false;
        this.initialLoadFailed = true;
        return;
      }
      this.loadProducts();
      this.isInitialLoading = false;
    }, 1000);
  }

  private refreshHome(): void {
    if (this.isRefreshing || this.isInitialLoading || this.initialLoadFailed) {
      return;
    }
    clearTimeout(this.loadTimer);
    this.isLoadingMore = false;
    this.isRefreshing = true;
    const retry: boolean = this.refreshFailed;
    this.refreshFailed = false;
    this.loadTimer = setTimeout(() => {
      this.isRefreshing = false;
      if (!retry && Math.random() < 0.2) {
        this.refreshFailed = true;
        return;
      }
      this.loadProducts();
    }, 1000);
  }

  private loadMore(): void {
    if (this.isLoadingMore || this.isRefreshing || this.featuredCount === 0 ||
      this.featuredCount >= FEATURED_PRODUCTS.length) {
      return;
    }
    const retry: boolean = this.loadMoreFailed;
    this.loadMoreFailed = false;
    this.isLoadingMore = true;
    this.loadTimer = setTimeout(() => {
      this.isLoadingMore = false;
      if (!retry && Math.random() < 0.2) {
        this.loadMoreFailed = true;
        return;
      }
      this.featuredCount = Math.min(this.featuredCount + MORE_PAGE_SIZE, FEATURED_PRODUCTS.length);
    }, 700);
  }

  private scrollToFeatured(): void {
    if (this.scrollTarget === 'featured' && this.featuredOffset > 0 && this.featuredCount > 0) {
      this.homeScroller.scrollTo({ xOffset: 0, yOffset: this.featuredOffset, animation: { duration: 260 } });
      this.scrollTarget = '';
    }
  }

  private restoreScrollPosition(): void {
    const offset: number = AppStorage.get<number>('homeScrollOffset') ?? 0;
    if (offset > 0) {
      this.homeScroller.scrollTo({ xOffset: 0, yOffset: offset, animation: { duration: 0 } });
    }
  }

  @Builder
  private productGrid(firstPage: boolean) {
    GridRow({ columns: 2, gutter: { x: 12, y: 14 } }) {
      ForEach(firstPage ? FEATURED_PRODUCTS.slice(0, Math.min(FIRST_PAGE_SIZE, this.featuredCount)) :
        FEATURED_PRODUCTS.slice(FIRST_PAGE_SIZE, this.featuredCount), (product: Product) => {
        GridCol() {
          GoodsCard({ product: product, sourceTab: 'home' })
        }
      }, (product: Product) => product.id)
    }
    .width('100%')
    .margin({ top: 12 })
  }

  private formatPrice(price: number): string {
    const value: string = price.toString();
    if (value.length <= 3) {
      return value;
    }
    return `${value.slice(0, value.length - 3)},${value.slice(value.length - 3)}`;
  }

  @Builder
  private actionButton(icon: Resource, accessibilityLabel: string, badge: string) {
    Stack({ alignContent: Alignment.TopEnd }) {
      Row() {
        SymbolGlyph(icon)
          .fontSize(21)
          .fontColor([this.theme().ink])
      }
      .width(44)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.theme().surface)
      .borderWidth(1)
      .borderColor(this.theme().line)
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: this.theme().shadow,
        offsetY: 4
      })
      .accessibilityText(accessibilityLabel)

      if (badge.length > 0) {
        Text(badge)
          .width(badge.length > 1 ? 25 : 17)
          .height(17)
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().onBrand)
          .textAlign(TextAlign.Center)
          .lineHeight(13)
          .backgroundColor(this.theme().brandDeep)
          .borderWidth(2)
          .borderColor(this.theme().pageBackground)
          .borderRadius(9)
          .offset({ x: 5, y: -5 })
      }
    }
  }

  @Builder
  private heroSlide(slide: HeroSlide) {
    Stack({ alignContent: Alignment.Start }) {
      Row() {
        Blank()
        Image($rawfile(slide.image))
          .width('62%')
          .height('100%')
          .objectFit(ImageFit.Cover)
      }
        .width('100%')
        .height('100%')

      Row()
        .width('72%')
        .height('100%')
        .linearGradient({
          angle: 90,
          colors: [
            [this.theme().brandSoft, 0],
            [this.theme().brandSoft, 0.66],
            [Color.Transparent, 1]
          ]
        })

      Column({ space: 0 }) {
        Row({ space: 3 }) {
          Text(slide.eyebrow)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().brandDeep)
            .letterSpacing(1.3)
        }

        Text(slide.title)
          .margin({ top: 14 })
          .fontSize(40)
          .fontWeight(FontWeight.Normal)
          .fontColor(this.theme().ink)
          .fontFamily(DISPLAY_FONT_FAMILY)
          .lineHeight(40)

        Text(slide.subtitle)
          .margin({ top: 13 })
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().ink)

        Text(slide.description)
          .margin({ top: 10 })
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.theme().textBody)

        Blank()

        Row({ space: 5 }) {
          Text(slide.action)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().onBrand)
          SymbolGlyph($r('sys.symbol.arrow_right'))
            .fontSize(14)
            .fontColor([this.theme().onBrand])
        }
        .height(44)
        .padding({ left: 16, right: 16 })
        .backgroundColor(this.theme().brandDeep)
        .borderRadius(22)
      }
      .width('66%')
      .height('100%')
      .padding({ left: 20, right: 4, top: 22, bottom: 20 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height(252)
    .backgroundColor(this.theme().brandSoft)
    .borderRadius(16)
    .clip(true)
    .onClick(() => {
      this.openProduct(slide.productId);
    })
  }

  @Builder
  private sectionTitle(title: string, action: string, categoryTarget: string) {
    Row() {
      Text(title)
        .fontSize(22)
        .fontWeight(FontWeight.Normal)
        .fontColor(this.theme().ink)
        .fontFamily(DISPLAY_FONT_FAMILY)
      if (action.length > 0) {
        Blank()
        Row({ space: 2 }) {
          Text(action)
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.theme().brandDeep)
          SymbolGlyph($r('sys.symbol.chevron_right'))
            .fontSize(13)
            .fontColor([this.theme().brandDeep])
        }
        .height(34)
        .onClick(() => {
          if (categoryTarget.length > 0) {
            this.openCategory(categoryTarget);
          }
        })
      }
    }
    .width('100%')
    .height(34)
  }

  @Builder
  private categoryTile(item: CategoryItem) {
    Column({ space: 5 }) {
      SymbolGlyph(item.icon)
        .fontSize(23)
        .fontColor([this.theme().brandDeep])
      Text(item.label)
        .fontSize(11)
        .fontWeight(FontWeight.Medium)
        .fontColor(item.highlighted ? this.theme().brandDeep : this.theme().ink)
        .maxLines(1)
    }
    .width('100%')
    .height(78)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(item.highlighted ? this.theme().brandSoft : this.theme().surface)
    .borderWidth(1)
    .borderColor(item.highlighted ? this.theme().edge : this.theme().line)
    .borderRadius(12)
    .onClick(() => {
      this.openCategory(item.id);
    })
  }

  @Builder
  private rankingItem(product: Product, index: number) {
    Row({ space: 12 }) {
      Text((index + 1).toString().padStart(2, '0'))
        .width(24)
        .fontSize(20)
        .fontWeight(FontWeight.Normal)
        .fontColor(index === 0 ? this.theme().brandDeep : this.theme().brand)
        .fontFamily(DISPLAY_FONT_FAMILY)

      Image($rawfile(product.image))
        .width(52)
        .height(52)
        .objectFit(ImageFit.Cover)
        .borderRadius(10)

      Column({ space: 3 }) {
        Text(product.title)
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().ink)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(`${product.category} · ${product.salesText}`)
          .fontSize(10)
          .fontColor(this.theme().muted)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Text(`¥${this.formatPrice(product.price)}`)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.theme().brandDeep)
    }
    .width('100%')
    .height(76)
    .padding({ left: 12, right: 12 })
    .onClick(() => this.openProduct(product.id))

    if (index < RANKING_PRODUCTS.length - 1) {
      Divider()
        .strokeWidth(1)
        .color(this.theme().line)
    }
  }

  @Builder
  private initialLoadOverlay() {
    Column({ space: 12 }) {
      if (this.isInitialLoading) {
        LoadingProgress()
          .width(34)
          .height(34)
          .color(this.theme().brandDeep)
        Text('正在加载商品...')
          .fontSize(13)
          .fontColor(this.theme().muted)
      } else {
        SymbolGlyph($r('sys.symbol.info_circle'))
          .fontSize(44)
          .fontColor([this.theme().brandDeep])
        Text('网络加载失败')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().ink)
        Text('请检查网络后重试')
          .fontSize(12)
          .fontColor(this.theme().muted)
        Row() {
          Text('重试')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.theme().onBrand)
        }
        .height(42)
        .padding({ left: 22, right: 22 })
        .margin({ top: 4 })
        .backgroundColor(this.theme().brandDeep)
        .borderRadius(21)
        .onClick(() => {
          this.loadInitialHome();
        })
      }
    }
    .width('calc(100% - 40vp)')
    .height(220)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.theme().surface)
    .borderWidth(1)
    .borderColor(this.theme().line)
    .borderRadius(16)
    .shadow({
      radius: 16,
      color: this.theme().shadow,
      offsetY: 6
    })
  }

  @Builder
  private refreshFailedBanner() {
    Row({ space: 8 }) {
      SymbolGlyph($r('sys.symbol.info_circle'))
        .fontSize(17)
        .fontColor([this.theme().brandDeep])
      Text('刷新失败，已保留原商品列表')
        .layoutWeight(1)
        .fontSize(12)
        .fontColor(this.theme().textSecondary)
      Row() {
        Text('重试')
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.theme().brandDeep)
      }
      .height(34)
      .padding({ left: 12, right: 12 })
      .backgroundColor(this.theme().surface)
      .borderRadius(17)
      .onClick(() => {
        this.refreshHome();
      })
    }
    .width('100%')
    .height(46)
    .padding({ left: 12, right: 8 })
    .backgroundColor(this.theme().brandSoft)
    .borderRadius(12)
  }

  build() {
    Refresh({ refreshing: this.isRefreshing }) {
      Stack({ alignContent: Alignment.Center }) {
        Scroll(this.homeScroller) {
          Column() {
        Row() {
          Text() {
            Span('ARK')
              .fontSize(26)
              .fontWeight(FontWeight.Normal)
              .fontColor(this.theme().ink)
              .fontFamily(DISPLAY_FONT_FAMILY)
              .letterSpacing(0.4)
            Span('MALL')
              .fontSize(26)
              .fontWeight(FontWeight.Normal)
              .fontColor(this.theme().brandDeep)
              .fontFamily(DISPLAY_FONT_FAMILY)
              .letterSpacing(0.4)
            Span('®')
              .fontSize(9)
              .fontWeight(FontWeight.Normal)
              .fontColor(this.theme().ink)
              .fontFamily(DISPLAY_FONT_FAMILY)
          }
          .fontFamily(DISPLAY_FONT_FAMILY)

          Blank()

          Row({ space: 8 }) {
            Row() {
              this.actionButton($r('sys.symbol.bell'), '消息通知', this.unreadBadge())
            }
            .onClick(() => openPage(this.getUIContext(), { url: 'pages/Messages' }))
            Row() {
              this.actionButton($r('sys.symbol.bag'), '购物袋', '')
            }
            .onClick(() => {
              AppStorage.setOrCreate<number>('mainTabIndex', 2);
            })
          }
        }
        .width('100%')
        .height(46)
        .padding({ left: 16, right: 16, top: 2 })
        .alignItems(VerticalAlign.Center)

        Row() {
          Row({ space: 10 }) {
            SymbolGlyph($r('sys.symbol.magnifyingglass'))
              .fontSize(18)
              .fontColor([this.theme().ink])

            Text('搜索')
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
          .shadow({
            radius: 8,
            color: this.theme().shadow,
            offsetY: 3
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .margin({ top: 10 })
        .onClick(() => {
          openPage(this.getUIContext(), { url: 'pages/ProductSearch' });
        })

        if (this.refreshFailed) {
          Column() {
            this.refreshFailedBanner()
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
          .margin({ top: 8 })
        }

        Column() {
          Swiper() {
            ForEach(this.heroSlides, (slide: HeroSlide) => {
              this.heroSlide(slide)
            }, (slide: HeroSlide) => slide.eyebrow)
          }
          .width('100%')
          .height(252)
          .loop(true)
          .autoPlay(true)
          .interval(4500)
          .indicator(false)
          .onChange((index: number) => {
            this.heroIndex = index;
          })
        }
        .width('100%')
        .padding({ left: 20, right: 20 })
        .margin({ top: 16 })
        .alignItems(HorizontalAlign.Center)

        Row({ space: 5 }) {
          ForEach(this.heroSlides, (_slide: HeroSlide, index: number) => {
            Row()
              .width(this.heroIndex === index ? 14 : 5)
              .height(5)
              .backgroundColor(this.heroIndex === index ? this.theme().brandDeep : this.theme().dot)
              .borderRadius(3)
          }, (_slide: HeroSlide, index: number) => `hero-dot-${index}`)
        }
        .width('100%')
        .height(20)
        .justifyContent(FlexAlign.Center)
        .margin({ top: 6 })

        Row() {
          Row() {
            ForEach(this.services, (service: ServiceItem, index: number) => {
              Row({ space: 5 }) {
                SymbolGlyph(service.icon)
                  .fontSize(15)
                  .fontColor([this.theme().brandDeep])
                Text(service.label)
                  .fontSize(11)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.theme().ink)
              }
              .layoutWeight(1)
              .height(40)
              .justifyContent(FlexAlign.Center)
              .borderWidth(index > 0 ? { left: 1 } : 0)
              .borderColor(this.theme().line)
            }, (service: ServiceItem) => service.label)
          }
          .width('100%')
          .height(44)
          .backgroundColor(this.theme().surface)
          .borderWidth(1)
          .borderColor(this.theme().line)
          .borderRadius(12)
        }
        .width('100%')
        .padding({ left: 20, right: 20 })
        .margin({ top: 12 })

        Column() {
          this.sectionTitle('全品类', '查看全部', 'all')

          Grid() {
            ForEach(this.categories, (item: CategoryItem) => {
              GridItem() {
                this.categoryTile(item)
              }
            }, (item: CategoryItem) => item.label)
          }
          .width('100%')
          .height(165)
          .columnsTemplate('1fr 1fr 1fr 1fr')
          .rowsTemplate('1fr 1fr')
          .columnsGap(9)
          .rowsGap(9)
          .scrollBar(BarState.Off)
          .enableScrollInteraction(false)
          .margin({ top: 12 })
        }
        .width('100%')
        .padding({ left: 20, right: 20 })
        .margin({ top: 22 })

        Column() {
          Row({ space: 9 }) {
            Text('限时闪购')
              .fontSize(21)
              .fontWeight(FontWeight.Normal)
              .fontColor(this.theme().ink)
              .fontFamily(DISPLAY_FONT_FAMILY)
            SaleClock()
            Blank()
            Row({ space: 2 }) {
              Text('全部')
                .fontSize(12)
                .fontColor(this.theme().muted)
              SymbolGlyph($r('sys.symbol.chevron_right'))
                .fontSize(13)
                .fontColor([this.theme().muted])
            }
            .height(44)
            .constraintSize({ minWidth: 44 })
            .onClick(() => {
              openPage(this.getUIContext(), { url: 'pages/FlashSale' });
            })
          }
          .width('100%')
          .height(34)
          .padding({ right: 16 })

          List({ space: 9 }) {
            LazyForEach(this.flashDataSource, (product: Product) => {
              ListItem() {
                GoodsCard({
                  product: product,
                  flashMode: true,
                  sourceTab: 'home'
                })
              }
              .width(136)
            }, (product: Product) => `flash-${product.id}`)
          }
          .width('100%')
          .height(232)
          .listDirection(Axis.Horizontal)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
          .cachedCount(3)
          .margin({ top: 8 })
        }
        .width('100%')
        .padding({ left: 20, right: 0 })
        .margin({ top: 22 })

        Column() {
          this.sectionTitle('精选商品', '', '')

          this.productGrid(true)
        }
        .width('100%')
        .padding({ left: 20, right: 20 })
        .margin({ top: 22 })
        .onAreaChange((_oldArea: Area, area: Area) => {
          this.featuredOffset = Number(area.position.y);
          this.scrollToFeatured();
        })

        Column() {
          Row() {
            Text('人气榜')
              .fontSize(21)
              .fontWeight(FontWeight.Normal)
              .fontColor(this.theme().ink)
              .fontFamily(DISPLAY_FONT_FAMILY)
            Blank()
            Text('完整榜单 ›')
              .height(44)
              .fontSize(13)
              .fontColor(this.theme().brandDeep)
              .onClick(() => openPage(this.getUIContext(), { url: 'pages/Ranking' }))
          }
          .width('100%')
          .height(34)

          Column() {
            ForEach(RANKING_PRODUCTS, (product: Product, index: number) => {
              this.rankingItem(product, index)
            }, (product: Product) => `rank-${product.id}`)
          }
          .width('100%')
          .margin({ top: 8 })
          .backgroundColor(this.theme().surface)
          .borderWidth(1)
          .borderColor(this.theme().line)
          .borderRadius(14)
          .clip(true)

          if (this.featuredCount > FIRST_PAGE_SIZE) {
            this.productGrid(false)
          }
          Text(this.loadMoreFailed ? '加载失败 · 点击重试' : (this.isLoadingMore ? '加载中...' :
            (this.featuredCount < FEATURED_PRODUCTS.length ? '上滑加载更多' : '已经到底了')))
            .width('100%')
            .height(44)
            .margin({ top: 12 })
            .fontSize(12)
            .fontColor(this.loadMoreFailed ? this.theme().brandDeep : this.theme().muted)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.loadMore();
            })
        }
        .width('100%')
        .padding({ left: 20, right: 20 })
        .margin({ top: 22 })
        }
        .width('100%')
        .padding({ top: 4, bottom: 16 })
        }
        .width('100%')
        .height('100%')
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
        .backgroundColor(this.theme().pageBackground)
        .onReachEnd(() => {
          if (!this.loadMoreFailed) {
            this.loadMore();
          }
        })
        .onDidScroll((_offset: number, _state: ScrollState) => {
          AppStorage.setOrCreate<number>('homeScrollOffset', this.homeScroller.currentOffset().yOffset);
        })
        .onAppear(() => {
          setTimeout(() => {
            if (this.scrollTarget === 'featured') {
              this.scrollToFeatured();
            } else {
              this.restoreScrollPosition();
            }
          }, 40);
        })

        if (this.isInitialLoading || this.initialLoadFailed) {
          this.initialLoadOverlay()
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .onRefreshing(() => {
      this.refreshHome();
    })
  }
}
