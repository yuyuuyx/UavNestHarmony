# 无人机机巢管控系统 · 鸿蒙版（HarmonyOS / ArkTS）

把同目录上一级的 Web 版（`index.html` + `styles.css` + `app.js` + `i18n.js`）完整移植为
**HarmonyOS NEXT 原生应用**：Stage 模型、ArkTS + ArkUI 声明式界面，界面与功能一一对应。

- 语言 / 框架：ArkTS + ArkUI（声明式）
- 工程模型：Stage 模型，单 HAP（`entry`）
- 编译验证：DevEco Studio 26.0.1 + HarmonyOS SDK API 26，`hvigorw assembleHap` 构建通过
  （0 个 ArkTS 错误 / 0 个 ArkTS 警告，仅有「未配置签名」提示）
- API 版本（统一为 HarmonyOS 6.1.1 / API 24，与本机模拟器镜像一致）：

  | 配置项 | 值 | 说明 |
  | --- | --- | --- |
  | `compatibleSdkVersion` | `6.1.1(24)` | 最低兼容 HarmonyOS 6.1.1（API 24），可装进本机 6.1.1 模拟器 |
  | `targetSdkVersion` | `6.1.1(24)` | 目标版本同为 6.1.1（API 24） |
  | `compileSdkVersion` | 不显式配置 | 由 IDE 用本机已装的 HarmonyOS 26.0.1 SDK 编译，避免与兼容版本冲突 |

  构建产物 `module.json` 实测：`compileSdkVersion 26.0.1.130`、`minAPIVersion 6.1.1(24)`、
  `targetAPIVersion 6.1.1(24)`。全部界面只用了 API 12 及以下的接口，因此编译基线抬到 26 也没有兼容告警。

  > 若 IDE 同步时提示找不到 6.1.1 的 SDK，在 **SDK Manager** 里安装 HarmonyOS 6.1.1 (API 24) 即可；
  > 只想在 26 的设备/模拟器上跑，也可以把两处 `6.1.1(24)` 一起改成 `26.0.1`。
- Bundle 名：`com.example.uavnest`

---

## 一、界面与功能对照

| Web 版 | 鸿蒙版实现 | 说明 |
| --- | --- | --- |
| `#landingView` 入口主页 | `view/LandingView.ets` | Logo + 系统名 + 登录 / 注册按钮 |
| `#loginView` 登录页 | `view/LoginView.ets` | 账号密码、显隐密码、记住登录、演示账号一键填充、忘记密码、协议入口、恢复演示数据 |
| `#registerView` 注册页 | `view/RegisterView.ets` | 账号 / 密码 / 确认密码，实时校验与重名检测，注册成功回填登录页 |
| `#homeView` 首页 | `view/HomeView.ets` | 欢迎卡、当前账号 / 角色 / 登录时间、按权限过滤的 5 个功能入口 |
| `#logsView` 后台日志 | `view/LogsView.ets` | 日志列表（按类型配色）、条数统计、清空日志（二次确认） |
| `#usersView` 用户管理 | `view/UsersView.ets` | 账号表格（用户名 / 密码 / 角色 / 操作） |
| `#editModal` 修改账号弹窗 | `view/EditDialog.ets` | 覆盖式弹窗，点遮罩或取消关闭，保存后同步当前会话 |
| `.hero-panel` 横屏主题区 | `view/HeroPanel.ets` | 宽屏（≥720vp 且横屏）显示，标题随当前页面切换 |
| `.settings-bar` 主题 / 语言 | `view/Common.ets` → `SettingsBar` | 明暗主题切换、中英文切换，均持久化 |
| `i18n.js` 中英字典 | `i18n/I18n.ets` | 全部 150+ 条文案，日志文案按类型实时翻译 |
| `app.js` 业务逻辑 | `pages/Index.ets` + `service/Repository.ets` | 状态机与六个页面切换、登录/注册/改账号/日志/权限 |
| `localStorage` 持久化 | `@ohos.data.preferences` | 键名与 Web 版一致，见下文 |

### 交互细节

- **权限模型**：管理员拥有 `monitor / control / config / logs / users`，普通用户只有 `monitor / control`。
  首页入口按权限隐藏；越权调用会弹出「无权访问」提示。
- **登录态**：勾选「记住登录状态」写入 Preferences（等价 localStorage），不勾选只保存在内存
  （等价 sessionStorage，退出应用即失效）；会话有效期 12 小时。
- **日志**：最多保留 100 条，最新在前；类型（系统启动 / 登录成功 / 登录失败 / 注册 / 功能访问 /
  日志清空 / 修改用户 / 退出登录）各有配色，切换语言后历史日志也跟随翻译。
- **主题**：浅色 / 深色两套完整调色板（`theme/Palette.ets` 与 `styles.css` 的颜色一一对应），
  深色模式下背景图自动压暗。
- **系统返回键**：`onBackPress` 已接管——弹窗 → 关闭弹窗，日志/用户管理 → 首页，
  登录/注册 → 入口主页，首页 → 交还系统（退出应用）。

## 二、目录结构

```
UavNestHarmony/
├── AppScope/
│   ├── app.json5                     # bundleName / 版本 / 应用图标
│   └── resources/base/              # 应用名、应用图标
├── entry/src/main/
│   ├── module.json5                  # 模块与 Ability 配置
│   ├── ets/
│   │   ├── entryability/EntryAbility.ets   # 启动入口：先读数据后加载页面
│   │   ├── pages/Index.ets                 # 唯一页面：六个视图的切换与全部动作
│   │   ├── view/                           # 六个界面 + 弹窗 + 通用控件
│   │   ├── service/Repository.ets           # 账号 / 会话 / 日志 / 主题 / 语言的持久化与业务规则
│   │   ├── model/Models.ets                 # Account / Session / LogEntry / 角色与权限
│   │   ├── i18n/I18n.ets                    # 中英文字典
│   │   ├── theme/Palette.ets                # 浅色 / 深色调色板
│   │   └── common/                          # 时间与日志文案格式化、表单校验
│   └── resources/base/
│       ├── media/background.png             # 背景图（沿用 Web 版）
│       ├── media/drone_logo.svg             # 无人机 Logo（沿用 Web 版图形）
│       ├── media/app_icon.png / startIcon.png
│       └── profile/main_pages.json
├── tools/
│   ├── gen_assets.py                 # 生成应用图标（Pillow）
│   └── build.cmd                     # 命令行构建脚本（调用本机 DevEco 的 hvigor）
└── build-profile.json5 / oh-package.json5 / hvigorfile.ts
```

## 三、运行

### 用 DevEco Studio（推荐）

1. `File → Open` 选择 `UavNestHarmony` 目录。
2. 首次打开会提示同步，等待 `indexing` 完成。
3. 需要签名：`File → Project Structure → Signing Configs` 勾选 *Automatically generate signature*
   （需登录华为开发者账号），或使用已有调试证书。
4. 选择模拟器 / 真机，点击 ▶ 运行。

### 命令行构建（本机已配置好的方式）

```cmd
tools\build.cmd
```

产物：`entry\build\default\outputs\default\entry-default-unsigned.hap`
（未签名，可直接用于校验编译；装到设备上需要先配签名）

脚本内部使用本机 DevEco Studio 自带的 hvigor：

```
DEVECO_SDK_HOME=D:\DevEco Studio\sdk
JAVA_HOME=D:\DevEco Studio\jbr
NODE_HOME=D:\DevEco Studio\tools\node
```

若 DevEco 安装路径不同，改 `tools\build.cmd` 顶部的三个变量即可。

> 首次在命令行构建时，hvigor 会向 npm 拉取一次 pnpm 并缓存到工作区上层的 `.hvigor-home\`，
> 需要联网；之后可离线构建。构建缓存与 `entry\build\` 均已在 `.gitignore` 中排除。

## 四、演示账号与数据

| 账号 | 密码 | 角色 |
| --- | --- | --- |
| `admin` | `123456` | 管理员（可看后台日志、用户管理） |
| `user` | `123456` | 普通用户（仅监控、远程控制） |

Preferences 存储键（与 Web 版 localStorage 同名）：

| Key | 内容 |
| --- | --- |
| `uavNest.users` | 账号列表 JSON |
| `uavNest.session` | 登录会话 JSON（12 小时过期） |
| `uavNest.logs` | 操作日志 JSON（最多 100 条） |
| `uavNest.theme` | `light` / `dark` |
| `uavNest.lang` | `zh` / `en` |

「恢复演示数据」会清空注册账号、改号记录与日志，并还原 `admin/123456`、`user/123456`。

## 五、与 Web 版的差异说明

1. **密码明文**：与 Web 版一致，演示环境明文保存与展示；正式项目应改为服务端鉴权 + 密码哈希，
   客户端不保留可读明文（代码注释中已标注）。
2. **日志文案实时翻译**：Web 版把中文动作名直接存进 localStorage，切英文后历史日志仍是中文；
   鸿蒙版改为存「类型 + 参数」，展示时按当前语言渲染，因此历史日志也会跟随切换。
3. **返回键 / 横竖屏**：Web 版靠浏览器前进后退与响应式断点；鸿蒙版用系统返回键、窗口尺寸监听实现，
   断点同为「宽 ≥ 720vp 且横屏」时显示左侧主题区。
4. **界面布局**：卡片宽度、圆角、配色、字号、间距均按 `styles.css` 的数值 1:1 映射为 vp；
   Web 的 `backdrop-filter: blur()` 用 ArkUI 的 `backdropBlur()` 实现。
5. **提示浮层**：Web 把提示写死在首页的一行文字里；鸿蒙版改为全局底部浮层（2.6 秒自动消失），
   在任意页面都能给出「无权访问 / 页面待开发 / 保存成功」等反馈。