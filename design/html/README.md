# 赭橙柔光（E）· HTML 导出包

390 × 844 的设计稿，纯 HTML + CSS，无构建步骤，双击 `home-e.html` 即可在浏览器打开。

## 文件

| 文件 | 说明 |
|---|---|
| `home-e.html` | 首页（长列表推荐流，无顶部频道 Tabs） |
| `category-e.html` | 分类（左侧分类栏 + 商品网格） |
| `detail-e.html` | 商品详情（大图 / 价格 / 数量 / 加入购物车） |
| `cart-e.html` | 购物车（店铺分组 / 结算条 / 确认订单 / 支付成功） |
| `profile-e.html` | 我的（会员卡 / 订单 / 收藏 / 主题配色） |
| `profile-edit-e.html` | 编辑资料（昵称输入 + 预设头像） |
| `style-e.css` | 全部样式与主题变量（单独一个文件，便于交接） |
| `theme.js` | 主题切换：暖橙柔光 / 暗夜青柠 |
| `icons.svg` | 图标雪碧图（`<use href="icons.svg#图标名">`） |
| `assets/` | 页面用到的 11 张图片 |
| `dsh-fonts/` | 得意黑 Smiley Sans（SIL OFL 1.1，免费可商用） |

## 页面状态（URL 参数）

| 页面 | 参数 | 状态 |
|---|---|---|
| `home-e.html` | `?state=slide2` | 头图轮播第 2 帧 |
| `home-e.html` | `?state=refresh` | 下拉刷新中 |
| `category-e.html` | `?state=error` | 商品列表加载失败 |
| `cart-e.html` | `?state=empty` | 购物车空状态 |
| `cart-e.html` | `?state=confirm` | 确认订单弹层 |
| `cart-e.html` | `?state=paid` | 支付成功 |

## 主题

- 「我的 → 主题配色」可在**暖橙柔光**与**暗夜青柠**之间切换，选择记在 `localStorage`，翻页保持
- 也可用地址栏强制：`?theme=b`（深色）/ `?theme=e`（暖色）
- 深色主题只覆盖 CSS 变量，不改布局

## 使用说明

- 图片是 AI 生成的占位图（文件名带 `ai-photo-` 前缀），上线前替换为真实商品图
- 价格、销量、评分、地址、订单号均为演示数据，需接真实接口
- 促销与服务承诺（`立减 200`、`顺丰包邮`、`7 天无理由` 等）需运营/法务确认
- 字体 `dsh-fonts/smiley-sans.woff2` 为 SIL OFL 1.1 授权，可随包分发

## 交接建议

1. 直接打开 HTML 对照实现（交互是静态的，按钮无逻辑）
2. 颜色 / 圆角 / 间距 / 字号全部集中在 `style-e.css` 顶部的 `:root`，可整体平移到 ArkTS/小程序的设计变量
3. 组件尺寸与安全区见同目录外的《赭橙柔光 UI 设计规范导出说明》
