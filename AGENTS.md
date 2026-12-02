# ArkMall 项目开发与工具规范

## 项目事实

- 项目根目录：`D:\huawei\ArkMall`
- 本项目已接入 Git 版本控制。当前仓库根为 `D:/huawei/ArkMall`，默认分支为 `main`，远端为 `https://github.com/skuensd586/ArkMall.git`。
- 工程类型为 HarmonyOS Stage 模型，应用包名为 `com.example.pura90`。
- 当前唯一业务模块为 `entry`，类型为 `entry`，目标设备为 `phone`，页面入口为 `entry/src/main/ets/pages/Index.ets`。
- 工程构建模型版本：`6.1.1`。
- 默认产品：`default`；构建模式：`debug`、`release`。
- `targetSdkVersion` 与 `compatibleSdkVersion` 均为 `6.1.1(24)`，`runtimeOS` 为 `HarmonyOS`。
- 当前未配置 `signingConfigs`。Debug 编译可以成功，但 HAP 会以未签名形式生成。

## 已验证的本机工具链

- DevEco Studio：`6.1.1.460`，构建号 `243.24978.46.36.611460`，安装目录 `D:\huawei\DevEco Studio`。
- DevEco CLI：`1.3.1-stable`，可从 `PATH` 直接调用。
- HarmonyOS SDK：`6.1.1.125`，API `24`，Release，默认 SDK 目录 `D:\huawei\DevEco Studio\sdk\default`。
- SDK 包名：`HarmonyOS 6.1.1`，SDK 路径标识 `HarmonyOS-6.1.1`。
- Hvigor：`6.24.7`。
- Hvigor OpenHarmony 插件：`6.24.7`。
- 工程测试依赖：`@ohos/hypium 1.0.25`、`@ohos/hamock 1.0.0`。

不要通过 `devecocli update`、DevEco Studio 或手工替换 SDK 文件来升级上述工具链。需要升级时，应先由项目负责人明确批准。

## PowerShell 调用约定

当前终端的 DevEco CLI 不能从默认安装位置自动发现 DevEco Studio。执行依赖 DevEco Studio 的命令前，应在每个 PowerShell 会话中设置：

```powershell
$env:DEVECO_CLI_STUDIO_PATH = 'D:\huawei\DevEco Studio'
```

以下命令均应从项目根目录 `D:\huawei\ArkMall` 执行。

## 已验证的 CLI 调用

### 版本检查

```powershell
devecocli --version
```

实测输出：

```text
1.3.1-stable
```

### 鸿蒙知识检索

列出本地文档目录：

```powershell
$env:DEVECO_CLI_STUDIO_PATH = 'D:\huawei\DevEco Studio'
devecocli docs catalog
```

搜索本地鸿蒙文档：

```powershell
$env:DEVECO_CLI_STUDIO_PATH = 'D:\huawei\DevEco Studio'
devecocli docs search List --limit 10
```

实测成功返回 `List`、`ListItem`、`ListItemGroup`、`LinkedList` 等 API 文档条目。检索使用 DevEco Studio 随附的本地文档，不需要网络。

### ArkTS 语法与规范检查

项目根检查：

```powershell
$env:DEVECO_CLI_STUDIO_PATH = 'D:\huawei\DevEco Studio'
devecocli check lint
```

显式检查主模块 ArkTS 源码目录：

```powershell
$env:DEVECO_CLI_STUDIO_PATH = 'D:\huawei\DevEco Studio'
devecocli check lint 'entry\src\main\ets'
```

显式检查单个文件：

```powershell
$env:DEVECO_CLI_STUDIO_PATH = 'D:\huawei\DevEco Studio'
devecocli check lint 'entry\src\main\ets\pages\Index.ets'
```

实测 Lint 命令可以成功执行并返回零缺陷，但当前 CLI/Code Linter 组合在零缺陷时会输出：

```text
Summary: Issues: 0 | Errors: 0 | Warnings: 0 | Suggestions: 0 | Files checked: 0
```

这个 `Files checked: 0` 不能单独解释为没有扫描输入。使用临时 ArkTS 语法错误文件验证时，Lint 正确报告了 `@parsing-error/parsing-error`，并显示 `Files checked: 1`。验证探针已在检查后删除，未保留为项目文件。

不要为了确认 Lint 工作而永久保留语法错误文件。编译级语法验证以 `devecocli build` 为准。

### 工程编译

默认 `default/debug` 构建：

```powershell
$env:DEVECO_CLI_STUDIO_PATH = 'D:\huawei\DevEco Studio'
devecocli build
```

实测构建成功，关键阶段包括 `CompileArkTS`、`ProcessResource`、`PackageHap` 和 `assembleHap`。生成产物：

```text
entry\build\default\outputs\default\entry-default-unsigned.hap
```

构建日志会提示当前工程没有 `signingConfigs`，因此跳过签名：

```text
WARN: Will skip sign 'hos_hap'. No signingConfigs profile is configured in current project.
```

这是当前工程的既定配置状态，不应在普通开发或验证任务中擅自生成签名材料或修改签名配置。

### DevEco MCP 配置

仓库级 MCP 配置位于 `.codex/config.toml`。当前有效配置必须指向本工程：

```toml
[mcp_servers.deveco-mcp]
type = "stdio"
command = "devecocli"
args = [ "serve", "mcp" ]
enabled = true

[mcp_servers.deveco-mcp.env]
PROJECT_PATH = "D:\\huawei\\ArkMall"
DEVECO_PATH = "D:\\huawei\\DevEco Studio"
```

可通过官方 CLI 重新写入项目级 MCP 配置：

```powershell
$env:DEVECO_CLI_STUDIO_PATH = 'D:\huawei\DevEco Studio'
devecocli init --mcp --agent codex --project 'D:\huawei\ArkMall' -f
```

该命令会重建 `command` 与 `PROJECT_PATH`，但不保证保留其他环境变量；执行后应复核并补回 `DEVECO_PATH`。MCP 的 `PROJECT_PATH` 和 `DEVECO_PATH` 必须在 Codex 启动 MCP 服务时加载。仅修改配置文件或在当前会话中执行 MCP 的 in-place restart 不会替换已启动进程的环境；配置变更后需要新建或重新加载 Codex/MCP 会话，再验证检查结果中显示的文件路径确实位于 `D:\huawei\ArkMall`。

## 开发规范

- 只修改任务要求的文件，不擅自改动 ArkTS 业务源码、资源、模块清单或构建配置。
- 保持 Stage 模型和现有 `entry` 模块结构；新增能力前先确认是否需要新模块、HAR 或 HSP，不要假设不存在的模块。
- 使用 ArkTS/ArkUI 时必须依据本地 `devecocli docs search` 返回的当前 SDK 文档核对 API 和组件行为，不凭记忆编造 API、参数、装饰器或配置项。
- `build-profile.json5`、`hvigor/hvigor-config.json5`、`entry/build-profile.json5` 与 `oh-package.json5` 属于构建契约。非任务要求不得改变 SDK、模型版本、产品、模块或依赖。
- 不升级 SDK、DevEco Studio、Hvigor、ohpm 或依赖版本，除非任务明确授权。
- 不提交 `local.properties`、`oh_modules`、`node_modules`、`.hvigor`、`.idea` 或任意 `build` 产物；这些路径由 `.gitignore` 排除。
- 不提交签名私钥、证书密码、访问令牌或 DevEco 账号凭据。
- 完成任务后至少执行适用的 `devecocli check lint` 和 `devecocli build`。业务代码变更还必须补充针对性的 ArkTS 编译或测试验证。
- Git 操作前先运行 `git status --short --untracked-files=all`，区分既有未提交文件与本次任务产生的文件。不得使用 `git reset --hard`、`git checkout --` 等命令覆盖用户改动。
- 本项目已接入 Git；提交前复核变更范围，提交信息应准确说明本次变更，不得把无关的环境、构建或用户文件一并提交。

## 本次验证快照

验证日期：`2026-12-02`

- DevEco CLI 安装与版本检查通过。
- 本地鸿蒙知识检索通过。
- Lint 命令执行通过；以临时解析错误探针确认 ArkTS 文件实际被检查，探针已删除。
- `devecocli build` 完整执行通过。
- 生成未签名 Debug HAP；签名因工程未配置 `signingConfigs` 而跳过。
- 未升级 SDK，未修改业务代码。
