import { Product } from './Product';

interface Variant {
  spec: string;
  price?: number;
}

export interface ProductContent {
  variants: Variant[];
  intro: string;
  review: string;
}

const CONTENT: Record<string, ProductContent> = {
  '铸铁壶铃': {
    variants: [
      { spec: '8 kg · 黑色' },
      { spec: '12 kg · 黑色', price: 279 },
      { spec: '16 kg · 黑色', price: 349 }
    ],
    intro: '适合在家完成硬拉、深蹲和提拉训练。底面平整，组间休息时可以直接放回训练垫。',
    review: '握把留给双手的空间够用，放在垫子上也很稳。'
  },
  '植鞣皮手提包': {
    variants: [
      { spec: '焦糖棕 · 中号' },
      { spec: '黑色 · 中号' },
      { spec: '焦糖棕 · 大号', price: 1099 }
    ],
    intro: '以简洁的轮廓搭配温润的皮面，日常通勤可装入随身本、钥匙和卡包。',
    review: '焦糖色很衬浅色外套，提在手里尺寸正好。'
  },
  '极简钢带腕表': {
    variants: [
      { spec: '银色 · 40 mm' },
      { spec: '银色 · 36 mm' }
    ],
    intro: '细刻度与钢带相互呼应，表盘留白充足，搭衬衫或针织衫都自然。',
    review: '表盘干净，抬手看时间很清楚。'
  },
  '陶杯与晨读灯': {
    variants: [
      { spec: '暖白 · 含 5 W 灯泡' },
      { spec: '三色调光 · 7 W', price: 199 }
    ],
    intro: '把陶杯和暖光小灯放在床头柜，给早晚翻书留一小块柔和的光。',
    review: '灯放在小床头柜上还有位置摆书。'
  },
  '云杉亚麻四件套': {
    variants: [
      { spec: '1.8 m 床 · 燕麦色' },
      { spec: '2.0 m 床 · 燕麦色', price: 569 },
      { spec: '1.5 m 床 · 燕麦色' }
    ],
    intro: '低饱和的燕麦色配合亚麻自然纹理。整套包含被套、床单和两只枕套，适合搭配原木卧室。',
    review: '颜色接近浅燕麦，洗后保留了一点自然褶皱。'
  },
  '晨雾手冲套装': {
    variants: [
      { spec: '白色 · 手冲壶套装' },
      { spec: '白色 · 含电子秤', price: 348 },
      { spec: '黑色 · 手冲壶套装' }
    ],
    intro: '细长壶嘴方便控制注水方向，简洁的白色器具适合常放在早餐台上。',
    review: '早上冲一人份刚好，绕圈注水很顺手。'
  },
  '琥珀修护精华': {
    variants: [
      { spec: '30 ml' },
      { spec: '50 ml', price: 488 },
      { spec: '100 ml', price: 828 }
    ],
    intro: '小容量精华适合放在日常梳妆台。使用顺序和用量以瓶身说明为准。',
    review: '瓶子小巧，放进出差洗漱包很方便。'
  },
  '折叠羊绒针织衫': {
    variants: [
      { spec: '米白 · M 码' },
      { spec: '米白 · S 码' },
      { spec: '米白 · L 码' }
    ],
    intro: '柔和米白配细密针织，单穿或叠在大衣内都合适。收纳时建议平铺折叠。',
    review: '领口很服帖，搭深色长裤很好看。'
  },
  '雾灰羊毛长大衣': {
    variants: [
      { spec: '雾灰 · M 码' },
      { spec: '雾灰 · S 码' },
      { spec: '雾灰 · L 码' }
    ],
    intro: '长款线条搭配雾灰色调，内搭针织衫或衬衫都能保留利落的轮廓。',
    review: '肩线自然，里面穿一件薄毛衣也有余量。'
  },
  '原木床头氛围灯': {
    variants: [
      { spec: '原木色 · 单盏' },
      { spec: '原木色 · 双盏', price: 599 },
      { spec: '胡桃色 · 单盏' }
    ],
    intro: '用木质底座为床头或阅读角增添暖意，适合放在小边桌上。',
    review: '木纹和家里的床头柜很搭。'
  },
  '云朵通勤托特包': {
    variants: [
      { spec: '奶油白 · 中号' },
      { spec: '奶油白 · 大号', price: 529 },
      { spec: '燕麦色 · 中号' }
    ],
    intro: '柔软包身搭配宽提手，通勤时能把水杯、随身本和折伞集中收好。',
    review: '上下班带的零碎物品都装得下。'
  },
  '植萃柔光精华': {
    variants: [
      { spec: '30 ml' },
      { spec: '50 ml', price: 438 },
      { spec: '100 ml', price: 758 }
    ],
    intro: '日常护肤用的小容量精华，适合与其他护理用品一起收纳，使用前请查看包装说明。',
    review: '瓶身轻巧，放在小置物架上很合适。'
  },
  '针织通勤两件套': {
    variants: [
      { spec: '燕麦色 · L 码' },
      { spec: '燕麦色 · S 码' },
      { spec: '燕麦色 · M 码' }
    ],
    intro: '内外两件采用相近色调，可以整套搭配，也可以拆开与衬衫或牛仔裤混搭。',
    review: '早上出门省心，外搭单穿也好看。'
  },
  '经典钢带石英腕表': {
    variants: [
      { spec: '银色 · 38 mm' },
      { spec: '黑色 · 38 mm' },
      { spec: '银色 · 42 mm', price: 1380 }
    ],
    intro: '简洁刻度搭配金属表带，适合办公通勤和日常穿搭。',
    review: '刻度看得清，搭袖口也不显厚。'
  },
  '手冲咖啡礼盒': {
    variants: [
      { spec: '礼盒装 · 2 人份' },
      { spec: '礼盒装 · 4 人份', price: 498 }
    ],
    intro: '将手冲用品集中收纳在礼盒中，适合作为搬家或节日礼物。',
    review: '包装整齐，送给喜欢手冲的朋友很合适。'
  },
  '水洗亚麻床品套件': {
    variants: [
      { spec: '浅米色 · 1.5 m 床' },
      { spec: '浅米色 · 1.8 m 床', price: 499 },
      { spec: '浅米色 · 2.0 m 床', price: 559 }
    ],
    intro: '水洗亚麻带有自然肌理，适合搭配木色家具与素色靠枕。',
    review: '面料有自然的纹路，铺上很耐看。'
  },
  '居家弹力训练组合': {
    variants: [
      { spec: '基础 · 3 条装' },
      { spec: '进阶 · 5 条装', price: 319 }
    ],
    intro: '可用于居家热身和拉伸练习，使用后卷起收纳，适合空间有限的房间。',
    review: '收起来不占空间，出差也会带着。'
  },
  '精装生活手记': {
    variants: [
      { spec: '精装 · 横线内页' },
      { spec: '精装 · 方格内页' },
      { spec: '精装 · 双册装', price: 159 }
    ],
    intro: '适合记录每日计划、随手摘抄和旅行见闻。精装封面方便长期收藏。',
    review: '每天睡前写几行，翻阅起来很方便。'
  },
  '轻暖羊毛针织开衫': {
    variants: [
      { spec: '浅灰 · M 码' },
      { spec: '浅灰 · S 码' },
      { spec: '浅灰 · L 码' }
    ],
    intro: '开襟剪裁便于叠穿，适合换季早晚或空调房里搭在肩头。',
    review: '配连衣裙很自然，开合也方便。'
  },
  '慢生活陶杯组合': {
    variants: [
      { spec: '陶瓷 · 2 只装' },
      { spec: '陶瓷 · 4 只装', price: 239 }
    ],
    intro: '温润的杯身适合盛放日常茶饮或咖啡，放在餐桌与茶盘上都协调。',
    review: '杯子握起来舒服，早餐用得最多。'
  },
  '清透保湿精华': {
    variants: [
      { spec: '50 ml' },
      { spec: '100 ml', price: 428 }
    ],
    intro: '常规容量适合日常护理，建议依照包装说明使用并避光收纳。',
    review: '瓶身容量足，日常用很方便。'
  },
  '复古植鞣皮斜挎包': {
    variants: [
      { spec: '焦糖棕 · 小号' },
      { spec: '深棕色 · 小号' },
      { spec: '焦糖棕 · 中号', price: 799 }
    ],
    intro: '复古皮色搭配简洁包型，适合周末轻装出行，手机和卡包随取随用。',
    review: '小包搭风衣好看，逛街很轻便。'
  },
  '降噪蓝牙耳机': {
    variants: [
      { spec: '石墨黑 · 标准版' },
      { spec: '云雾白 · 标准版' },
      { spec: '石墨黑 · 长续航版', price: 499 }
    ],
    intro: '面向通勤与办公的无线耳机，可在听音乐和接听电话之间切换。',
    review: '地铁上听播客方便，收纳也省空间。'
  },
  '桌面蓝牙音箱': {
    variants: [
      { spec: '沙色 · 20 W' },
      { spec: '沙色 · 40 W', price: 799 },
      { spec: '炭黑色 · 20 W' }
    ],
    intro: '适合书桌与床头的小型音箱，可通过蓝牙连接手机播放音乐。',
    review: '放在显示器旁边尺寸很合适。'
  },
  '随身数码收纳包': {
    variants: [
      { spec: '深灰 · 单层' },
      { spec: '深灰 · 双层', price: 239 }
    ],
    intro: '集中收纳充电线、耳机和小配件，减少背包里线材缠绕。',
    review: '几条线分开放，找充电器快多了。'
  },
  '儿童益智积木': {
    variants: [
      { spec: '基础款 · 60 块' },
      { spec: '进阶款 · 120 块', price: 269 }
    ],
    intro: '多种造型可供自由拼搭，适合亲子互动。适用年龄及使用要求以包装为准。',
    review: '一起搭了小房子，收纳起来也方便。'
  },
  '婴童柔棉盖毯': {
    variants: [
      { spec: '70 × 90 cm' },
      { spec: '100 × 120 cm', price: 199 }
    ],
    intro: '柔和色调与简洁织纹适合日常出行携带，洗护方式请参考水洗标。',
    review: '折起来很小，外出携带方便。'
  },
  '车载香氛氛围灯': {
    variants: [
      { spec: '木质香 · 单瓶' },
      { spec: '白茶香 · 单瓶' },
      { spec: '木质香 · 含补充装', price: 329 }
    ],
    intro: '将车内香氛与柔和灯光结合，适合布置车内休息空间。',
    review: '灯光柔和，夜间看起来很舒服。'
  },
  '车载折叠收纳箱': {
    variants: [
      { spec: '深灰 · 30 L' },
      { spec: '深灰 · 50 L', price: 289 },
      { spec: '深灰 · 70 L', price: 359 }
    ],
    intro: '用于分类整理后备箱里的日用品和出游装备，闲置时可折叠存放。',
    review: '购物袋终于不会在后备箱里到处倒了。'
  },
  '城市阅读手册': {
    variants: [
      { spec: '平装 · 中文版' },
      { spec: '平装 · 英文版' },
      { spec: '精装 · 中英双语', price: 119 }
    ],
    intro: '从街道与日常生活出发认识城市，适合通勤时翻阅或周末漫步前阅读。',
    review: '篇幅适合在地铁上分段读。'
  },
  '运动恢复滚轴': {
    variants: [
      { spec: '标准款 · 30 cm' },
      { spec: '加长款 · 60 cm', price: 189 }
    ],
    intro: '适合训练后进行轻柔的滚动放松，使用后可与瑜伽垫一起收纳。',
    review: '长度合适，放在家里的运动角刚好。'
  }
};

export function contentFor(product: Product): ProductContent {
  return CONTENT[product.title] ?? { variants: [{ spec: product.subcategory }], intro: product.title, review: '' };
}

export function specsFor(product: Product): string[] {
  return contentFor(product).variants.map((variant: Variant) => variant.spec);
}

export function priceFor(product: Product, spec: string): number {
  const variant = contentFor(product).variants.find((item: Variant) => item.spec === spec);
  return variant?.price ?? product.price;
}
