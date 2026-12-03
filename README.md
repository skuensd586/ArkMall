# ArkMall

**鸿蒙全品类商城应用**

ArkMall 是一款基于 HarmonyOS NEXT、ArkTS 与 ArkUI 开发的原生商城应用。项目采用 Stage 模型，覆盖商品浏览、分类筛选、商品详情、购物车、个人中心与资料编辑等核心购物流程，并通过双主题设计、响应式状态管理和长列表优化提供完整、流畅的移动端体验。

## 设计预览

| 浅色主题 | 深色主题 |
| --- | --- |
| ![首页浅色主题](design/home_light.png) | ![首页深色主题](design/home_dark.png) |
| ![分类页浅色主题](design/category_light.png) | ![分类页深色主题](design/category_dark.png) |
| ![购物车浅色主题](design/cart_light.png) | ![购物车深色主题](design/cart_dark.png) |
| ![个人中心浅色主题](design/profile_light.png) | ![个人中心深色主题](design/profile_dark.png) |

## 核心功能亮点

- **双主题切换**：提供“复古赭橙柔光”与“暗黑荧光绿”两套视觉方案，支持全局深浅色模式动态切换。
- **完善的列表交互**：首页与分类页支持下拉刷新、触底加载更多、加载状态、到底提示，以及模拟网络失败后的错误占位与重试。
- **高性能长列表**：使用 `LazyForEach` 与 `IDataSource` 实现按需渲染，并通过 `@Reusable` 商品卡片组件提升滑动流畅度。
- **全局购物车管理**：集中管理商品数量、勾选状态、全选状态、商品总件数及选中金额，并通过持久化保证应用重启后数据不丢失。
- **分类与详情联动**：分类页支持一级分类与二级标签联动筛选；商品详情页使用路由参数动态加载商品，并支持加入购物车及来源页返回。
- **完整账户体验**：个人中心包含数据统计、订单入口、收藏与功能列表，支持昵称和预设头像编辑及持久化保存。
- **输入边界保护**：购物车数量限制为 `1–100`，昵称长度与纯空格输入均有校验，删除商品提供即时轻提示。

## 技术栈

| 类别 | 技术 |
| --- | --- |
| 开发语言 | ArkTS |
| UI 框架 | ArkUI |
| 应用模型 | HarmonyOS Stage 模型 |
| 状态管理 | `@State`、`@Prop`、`@StorageLink`、`@Watch`、`AppStorage` |
| 数据持久化 | `PersistentStorage` |
| 页面导航 | ArkUI Router、`router.pushUrl`、`router.back` |
| 长列表能力 | `List`、`Grid`、`LazyForEach`、`IDataSource`、`@Reusable` |
| 开发工具 | DevEco Studio、Hvigor |

## 项目结构

```text
ArkMall/
├─ AppScope/                         # 应用级配置与图标资源
├─ design/                           # UI 规范、HTML 设计稿与高保真截图
├─ docs/                             # 存放项目设计、开发及测试相关文档
│  └─ interaction/                   # 交互设计方案与 Mermaid 流程说明
├─ entry/
│  └─ src/main/
│     ├─ ets/
│     │  ├─ common/                  # 主题色 Token、字体与通用样式
│     │  ├─ components/              # 可复用 UI 组件，如商品卡片
│     │  ├─ entryability/            # Stage 模型应用入口
│     │  ├─ pages/                   # 首页、分类、购物车、详情、个人中心等页面
│     │  └─ viewmodel/               # 商品模型、Mock 数据、购物车与用户状态管理
│     └─ resources/
│        ├─ base/                    # 应用字符串、颜色、图标与页面配置
│        └─ rawfile/                 # 商品图片与自定义字体资源
├─ build-profile.json5               # 工程构建配置
├─ oh-package.json5                  # 项目依赖配置
└─ README.md
```

### 核心目录职责

- `pages/`：承载首页、分类页、购物车、商品详情、个人中心、设置和资料编辑等页面。
- `components/`：存放跨页面复用的 ArkUI 组件，目前以 `GoodsCard` 商品卡片为主。
- `viewmodel/`：定义产品模型、Mock 数据源、购物车状态、用户资料状态和持久化入口。
- `common/`：统一维护双主题颜色 Token、字体注册与设计系统常量。
- `docs/`：存放项目设计、开发及测试相关文档；当前包含 `interaction/` 子目录，用于 ArkMall 交互设计方案及 Mermaid 流程图。

## 如何运行

### 环境要求

- DevEco Studio 6.1.1 或兼容版本。
- HarmonyOS SDK 6.1.1，API 24。
- 已配置 HarmonyOS 模拟器或真机调试环境。

### 运行步骤

1. 克隆仓库并使用 DevEco Studio 打开项目根目录。

   ```bash
   git clone https://github.com/skuensd586/ArkMall.git
   ```

2. 等待 DevEco Studio 完成 `ohpm` 依赖同步。
3. 在 **File > Project Structure > Signing Configs** 中配置调试签名。
4. 选择 `entry` 模块及目标模拟器或真机。
5. 点击 **Run** 启动应用；也可以打开 `pages/Index.ets` 使用 Previewer 进行页面预览。

### 命令行构建

在已配置 DevEco CLI 的 Windows 环境中，可执行：

```powershell
$env:DEVECO_CLI_STUDIO_PATH = 'D:\huawei\DevEco Studio'
devecocli build
```

当前项目使用本地 Mock 商品数据，无需配置后端服务、网络地址或额外 API Key。

## 开发说明

- 主页面入口为 `entry/src/main/ets/pages/Index.ets`。
- 双主题颜色统一定义在 `entry/src/main/ets/common/Theme.ets`。
- 购物车与用户资料通过 `PersistentStorage` 持久化至应用本地。
- 新增页面后需同步注册到 `entry/src/main/resources/base/profile/main_pages.json`。
