# ArkMall

**鸿蒙全品类商城应用**

## 项目简介

ArkMall 是一款基于 HarmonyOS NEXT、ArkTS 和 ArkUI 开发的原生商城应用。项目采用 HarmonyOS Stage 模型与单 `entry` 模块结构，覆盖商品浏览、分类切换、商品详情、购物车、确认订单、模拟支付、订单管理、收藏、浏览历史和个人资料等核心场景。

应用使用本地 Mock 商品数据与本地持久化能力构建完整的演示闭环，无需后端服务即可体验从选购商品到完成模拟订单流转的全过程。界面提供“暖橙柔光”和“暗夜青柠”两套固定主题，并针对列表渲染、页面状态恢复和数据联动进行了统一设计。

> 本项目中的订单、支付、物流及用户资料均为课程演示用途的本地模拟数据，不接入真实交易、支付或物流系统。

## 核心功能亮点

- **四个核心入口**：首页、分类、购物车和“我的”四个底部 Tab，构成商城主要浏览路径。
- **商品发现与分类联动**：首页提供全品类快捷入口、限时活动、精选商品和人气榜；分类页支持分类切换、下拉刷新、触底加载与失败重试。
- **商品详情与来源恢复**：支持数量选择、加入购物车、收藏和浏览历史记录，并能根据来源恢复首页、分类、购物车、收藏页或历史页。
- **完整购物车交互**：支持单选、全选、半选、数量调整，以及正常态与编辑态切换；单件商品数量限制为 1 至 100。
- **本地订单闭环**：从购物车进入确认订单，创建待支付订单并完成模拟支付；订单支持待支付、待发货、已发货和已完成状态流转。
- **收藏与浏览历史**：商品可收藏或取消收藏，详情页访问会自动写入浏览历史，相关数据在应用重启后保留。
- **个人资料与主题设置**：支持预设头像、昵称编辑和输入校验，提供两套固定主题并持久化用户选择。
- **状态持久化**：购物车、订单、收藏、浏览历史、用户资料和主题设置均使用本地存储恢复。
- **长列表优化**：分类商品列表结合 `LazyForEach`、`IDataSource` 和可复用商品卡片提升渲染效率。

## 技术栈

| 类别 | 技术 |
| --- | --- |
| 开发平台 | HarmonyOS NEXT |
| 开发语言 | ArkTS |
| UI 框架 | ArkUI |
| 应用模型 | HarmonyOS Stage 模型 |
| 构建工具 | DevEco Studio、Hvigor、ohpm |
| 页面导航 | ArkUI Router |
| 状态管理 | `@State`、`@Prop`、`@StorageLink`、`@Watch`、`AppStorage` |
| 本地持久化 | `PersistentStorage` |
| 长列表能力 | `List`、`Grid`、`LazyForEach`、`IDataSource` |
| 数据来源 | 本地 Mock 数据 |

项目配置目标为 HarmonyOS 6.1.1（API 24），默认产品为 `default`，支持 `debug` 和 `release` 两种构建模式。

## 项目结构

```text
ArkMall/
├─ AppScope/                         # 应用级配置与全局图标资源
├─ entry/
│  └─ src/main/
│     ├─ ets/
│     │  ├─ common/                  # 主题色、字体及通用设计常量
│     │  ├─ components/              # 跨页面复用组件，如商品卡片
│     │  ├─ entryability/            # Stage 模型应用入口
│     │  ├─ entrybackupability/      # 应用备份能力入口
│     │  ├─ pages/                   # 首页、分类、购物车、订单与个人中心等页面
│     │  └─ viewmodel/               # 商品数据、购物车、订单、收藏及用户状态
│     ├─ resources/
│     │  ├─ base/                    # 字符串、颜色、媒体与页面配置
│     │  ├─ dark/                    # 深色模式资源配置
│     │  └─ rawfile/                 # 商品图片与自定义字体
│     └─ module.json5                # entry 模块配置
├─ docs/interaction/                 # 交互设计方案
├─ design/                           # UI 规范、设计稿与展示截图
├─ build-profile.json5               # 产品、SDK 与构建配置
├─ oh-package.json5                  # 项目依赖配置
└─ README.md
```

### 核心目录职责

- `entry/src/main/ets/pages/`：承载全部业务页面及主要交互流程。
- `entry/src/main/ets/components/`：存放跨页面复用的 ArkUI 组件。
- `entry/src/main/ets/viewmodel/`：集中管理商品模型、Mock 数据、购物车、订单、收藏、浏览历史和用户资料。
- `entry/src/main/ets/common/`：维护主题 Token、字体注册和通用视觉配置。
- `entry/src/main/resources/`：存放页面配置、颜色、媒体文件、商品图片和字体资源。
- `docs/interaction/`：记录页面职责、跳转关系、状态流转和异常处理规则。

## 如何运行

### 环境要求

- DevEco Studio 6.1.1 或兼容版本。
- HarmonyOS SDK 6.1.1，API 24。
- 已配置 HarmonyOS 模拟器或真机调试环境。

### 运行步骤

1. 克隆仓库：

   ```bash
   git clone https://github.com/skuensd586/ArkMall.git
   ```

2. 使用 DevEco Studio 打开项目根目录。
3. 按提示完成 `ohpm` 依赖同步，并配置 HarmonyOS SDK 6.1.1（API 24）。
4. 在 **File > Project Structure > Signing Configs** 中配置调试签名。
5. 选择 `entry` 模块和模拟器或真机设备。
6. 点击 **Run** 构建并启动应用。

### 命令行构建

在已完成 DevEco CLI 环境配置的 Windows 环境中，可执行：

```powershell
$env:DEVECO_CLI_STUDIO_PATH = 'D:\huawei\DevEco Studio'
devecocli build
```

项目默认生成未签名 Debug HAP；如需安装到设备，请先在 DevEco Studio 中配置签名。应用使用本地数据，无需配置后端地址、数据库或 API Key。
