# 赭橙柔光（E）· HTML 导出包 v1.1

390 × 844 的完整设计稿，纯 HTML + CSS，无构建步骤，双击 `home-e.html` 即可在浏览器打开。
本包只包含界面与状态稿，不含业务逻辑（唯一脚本是主题切换）。

## 页面（14 个）

| 文件 | 页面 | 状态参数 |
|---|---|---|
| `home-e.html` | 首页 | `?state=slide2` 轮播第 2 帧、`?state=refresh` 下拉刷新、`?state=added` 加购提示、`?state=morefail` 加载更多失败、`?state=error` 首屏失败 |
| `category-e.html` | 分类 | `?state=error` 加载失败 |
| `detail-e.html` | 商品详情 | `?state=fav` 已收藏、`?state=max` 数量上限 100 |
| `cart-e.html` | 购物车 | `?state=edit` 编辑态、`?state=empty` 空车 |
| `confirm-order-e.html` | 确认订单 | — |
| `pay-e.html` | 收银台 | `?state=none` 未选支付方式 |
| `paid-e.html` | 支付成功 | — |
| `orders-e.html` | 我的订单 | `?state=empty` 空订单 |
| `order-detail-e.html` | 订单详情 | `?state=pay` 待支付、`?state=shipped` 已发货、`?state=done` 已完成（默认待发货） |
| `profile-e.html` | 我的 | — |
| `settings-e.html` | 设置 | — |
| `profile-edit-e.html` | 编辑资料 | `?state=empty` 昵称为空、`?state=space` 含空格 |
| `favorites-e.html` | 我的收藏 | `?state=empty` 空收藏 |
| `history-e.html` | 浏览历史 | `?state=empty` 空历史 |

## 其他文件

| 文件 | 说明 |
|---|---|
| `style-e.css` | 全部样式与主题变量（颜色 / 圆角 / 间距 / 字号集中在文件顶部 `:root`） |
| `theme.js` | 主题切换：暖橙柔光 / 暗夜青柠 |
| `icons.svg` | 图标雪碧图（`<use href="icons.svg#名称">`） |
| `assets/` | 页面引用的 10 张图片 |
| `dsh-fonts/` | 得意黑 Smiley Sans（SIL OFL 1.1） |
| `DESIGN-SPEC-e.md` | UI 设计规范 v1.1（色彩 / 圆角 / 间距 / 字体 / 组件 / 页面状态清单） |

## 主题

- 切换入口：我的 → 设置 → 主题配色（两枚胶囊）
- 选择写入 `localStorage`，翻页/刷新保持；地址栏可用 `?theme=b` / `?theme=e` 强制
- 深色主题只覆盖 CSS 变量，不改布局

## 使用说明

- 图片是 AI 生成的占位图（`ai-photo-` 前缀），上线前替换为真实商品图
- 价格、销量、订单号、地址均為演示数据
- 促销与服务承诺（`立减 200`、`顺丰包邮`、`7 天无理由` 等）需运营/法务确认
- 字体 `smiley-sans.woff2` 为 SIL OFL 1.1 授权，可随包分发

## 交接建议

1. 对照 HTML 实现界面，交互另按《ArkMall 交互设计方案》开发
2. 颜色、圆角、间距、字号全部在 `style-e.css` 的 `:root`，可整体平移为 ArkTS / 小程序的设计变量
3. 状态切换用 `?state=`，方便对照“同页不同状态”的验收
