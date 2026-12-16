import { variantImage } from '../common/ProductPresentation';
import { resolveTheme, ThemeColors } from '../common/Theme';
import { CartManager } from '../viewmodel/CartManager';
import { EMPTY_PRODUCT, Product } from '../viewmodel/Product';
import { priceFor, specsFor } from '../viewmodel/ProductContent';
import { PrimaryAction } from './MallControls';

@Component
export struct VariantPicker {
  @StorageLink('isDarkMode') dark: boolean = false;
  @Prop product: Product = EMPTY_PRODUCT;
  @Prop chooseOnly: boolean = false;
  @Prop initialSpec: string = '';
  @Prop initialQuantity: number = 1;
  @State selected: string = '';
  @State quantity: number = 1;
  @State warning: string = '';
  onAdded: (spec: string, quantity: number) => void = () => {};

  aboutToAppear(): void {
    const specs = specsFor(this.product);
    this.selected = specs.includes(this.initialSpec) ? this.initialSpec : specs[0];
    this.quantity = this.initialQuantity;
  }

  private theme(): ThemeColors {
    return resolveTheme(this.dark);
  }

  private confirm(): void {
    if (this.chooseOnly || CartManager.addProduct(this.product, this.quantity, this.selected)) {
      this.onAdded(this.selected, this.quantity);
    } else {
      this.warning = '该商品各型号合计最多 100 件';
    }
  }

  @Builder
  private step(delta: number) {
    Text(delta > 0 ? '+' : '−')
      .width(44).height(44).textAlign(TextAlign.Center).fontSize(20)
      .fontColor(this.quantity + delta > 100 || this.quantity + delta < 1 ? this.theme().disabled : this.theme().ink)
      .accessibilityText(delta > 0 ? '增加数量' : '减少数量')
      .onClick(() => {
        this.quantity = Math.max(1, Math.min(this.quantity + delta, 100));
        this.warning = '';
      })
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          Row({ space: 14 }) {
            Image($rawfile(variantImage(this.product, this.selected)))
              .width(100).height(100).objectFit(ImageFit.Cover).borderRadius(12)
            Column({ space: 5 }) {
              Text(this.product.title).fontSize(15).fontColor(this.theme().ink)
                .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(`¥${priceFor(this.product, this.selected)}`).fontSize(24).fontWeight(FontWeight.Bold)
                .fontColor(this.theme().brandDeep)
              Text(`已选 ${this.selected}`).fontSize(13).fontColor(this.theme().textSecondary)
            }
            .layoutWeight(1).alignItems(HorizontalAlign.Start)
          }
          .width('100%').padding({ right: 32 })
          Text('选择规格').fontSize(16).fontWeight(FontWeight.Bold).fontColor(this.theme().ink)
            .margin({ top: 20, bottom: 12 })
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(specsFor(this.product), (spec: string) => {
              Text(spec).fontSize(14).height(44).padding({ left: 13, right: 13 })
                .fontColor(this.selected === spec ? this.theme().brandDeep : this.theme().ink)
                .backgroundColor(this.selected === spec ? this.theme().brandSoft : this.theme().sunken)
                .borderWidth(1).borderRadius(10)
                .borderColor(this.selected === spec ? this.theme().brandDeep : this.theme().sunken)
                .margin({ right: 8, bottom: 8 })
                .accessibilityText(this.selected === spec ? `已选 ${spec}` : spec)
                .onClick(() => {
                  this.selected = spec;
                })
            }, (spec: string) => spec)
          }.width('100%')
          Row() {
            Text('购买数量').fontSize(16).fontWeight(FontWeight.Bold).fontColor(this.theme().ink)
            Blank()
            Row() {
              this.step(-1)
              Text(this.quantity.toString()).width(32).textAlign(TextAlign.Center)
                .fontSize(15).fontWeight(FontWeight.Bold).fontColor(this.theme().ink)
              this.step(1)
            }
            .backgroundColor(this.theme().sunken).borderRadius(10)
          }
          .width('100%').margin({ top: 10 })
        }
        .alignItems(HorizontalAlign.Start).width('100%')
      }
      .layoutWeight(1).width('100%').align(Alignment.Top).scrollBar(BarState.Off)
      if (this.warning) {
        Text(this.warning).fontSize(13).fontColor(this.theme().brandDeep)
      }
      PrimaryAction({
        label: `${this.chooseOnly ? '确认选择' : '确认加入购物车'}  ·  ¥${priceFor(this.product, this.selected) * this.quantity}`,
        onPress: () => this.confirm()
      })
    }
    .height('100%').width('100%').padding({ top: 10, left: 20, right: 20 })
    .backgroundColor(this.theme().surface)
  }
}

@Builder
export function variantSheet(product: Product, spec: string, quantity: number,
  onAdded: (spec: string, quantity: number) => void, chooseOnly: boolean = false) {
  VariantPicker({
    product: product,
    chooseOnly: chooseOnly,
    initialSpec: spec,
    initialQuantity: quantity,
    onAdded: onAdded
  })
}
