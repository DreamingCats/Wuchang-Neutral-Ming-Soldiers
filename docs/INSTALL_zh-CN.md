# v0.4.0 · Neutral Ming Soldiers / 明军中立

**手动启用 · 2026-12-12 · 需要 UE4SS for WFF**

载入场景后，打开游戏控制台（本机为 F10），输入 `ming_neutral_reload` 一次。换图、重生或刷出新士兵后需重新执行。保留随包的六个 Lua 文件和 `enabled.txt`，不要沿用旧版配置。

**已知限制**　执行命令时可能停顿约 10 秒，请勿连续输入。行宫后山屋顶测试中没有观察到完整攻击，但士兵仍会靠近、反复起手，无常仍可能进入战斗。尚未排除全部精英和 BOSS。

版本：0.4.0（手动启用版）｜游戏：《明末：渊虚之羽》｜类型：UE4SS Lua MOD

> [!WARNING]
> **必须安装 UE4SS for WFF，不能使用原版 UE4SS 通用发行包作为本 MOD 的前置。**
> 请下载 **[Framecore 的 UE4SS for WFF](https://www.nexusmods.com/wuchangfallenfeathers/mods/384?tab=description)**，并保留其游戏适配设置。本项目不支持用原版通用包替换；相关构建曾被报告有加载 Fatal Error、手柄启动无响应和游戏光标异常。

尝试关闭名单内敌对明军的视听感知，受击后恢复原设置。**旧版个案：唐王行宫的一名铠甲枪盾明军不主动攻击白无常，受到主角攻击后会反击。**

这是试验版。普通士兵、百姓和其他章节尚未全部验证，请先阅读文末的范围限制。

## 1. 安装前准备

- 必需前置为 **[UE4SS for WFF（Framecore，Nexus mod 384）](https://www.nexusmods.com/wuchangfallenfeathers/mods/384?tab=description)**。按该页面作者的说明先安装游戏专用包。本 MOD 仅含自编 Lua，不包含该前置、代理 DLL 或其他 MOD。
- 本机验证环境：PC Game Pass / WinGDK，游戏应用包版本 `1.13.2.0`，引擎运行时 `5.1.1`，WFF 专用包版本 `1.79`，UE4SS 核心 `3.0.1 Beta / cac01ee2`。游戏包版本、WFF 附件版本和核心版本是不同标识。
- Steam、其他游戏版本和其他 UE4SS 构建未完成本项目实测。已有可用 WFF 专用环境的玩家无需为了安装本包替换它。
- 不将原版 UE4SS 下载页作为本 MOD 的前置安装入口：改版作者报告游戏 1.7 更新后有加载 Fatal Error，并为此调整配置、开发工具配置及 Blueprint 加载脚本。较新上游构建还存在过输入初始化回归；上游已接受规避方案，但本项目未验证通用新版替换。以上不是“所有原版版本均不能运行”的结论。[改版作者说明](https://www.nexusmods.com/wuchangfallenfeathers/mods/384?tab=description)、[输入问题记录](https://github.com/UE4SS-RE/RE-UE4SS/issues/1499)。
- 完全退出游戏后安装。建议按平时习惯备份自己的存档。

## 2. 手动安装

以下步骤只安装 **Neutral Ming Soldiers 本体**，以游戏已能正常加载 UE4SS for WFF 为前提。

<a id="steam"></a>

### 2.1 Steam 版

1. 完全退出游戏。在 Steam 库中右键《明末：渊虚之羽》→ **管理 → 浏览本地文件**。如果使用了自定义 Steam 库，以这个入口实际打开的文件夹为准。
2. 从游戏根目录继续进入：

   ```text
   Project_Plague\Binaries\Win64\
   ```

   常见完整路径为：

   ```text
   <Steam库>\steamapps\common\Wuchang Fallen Feathers\Project_Plague\Binaries\Win64\
   ```

3. **使用本 MOD 的发布压缩包：** 解压后，将包内 `ue4ss` 文件夹合并到上述 `Win64` 目录。或者只把 `ue4ss\Mods\NeutralHumansDemo` 复制到已有的 `Win64\ue4ss\Mods\`。
4. **使用 Git 克隆或 GitHub 的源码 ZIP：** 打开源码根目录，只把 `NeutralHumansDemo` 文件夹复制到 `Win64\ue4ss\Mods\`。源码 ZIP 的外层仓库目录、`docs`、`tests` 和打包脚本都不需要复制到游戏中。
5. 确认这两个文件都在正确位置：

   ```text
   Project_Plague\Binaries\Win64\ue4ss\Mods\NeutralHumansDemo\enabled.txt
   Project_Plague\Binaries\Win64\ue4ss\Mods\NeutralHumansDemo\Scripts\main.lua
   ```

6. 按下方配置说明保留 `enabled = true`，重新启动游戏并载入存档。然后在控制台执行上方命令。

Steam 安装位置按 [Wuchang Minimap 作者的安装说明](https://www.nexusmods.com/wuchangfallenfeathers/mods/420?tab=description)、[同游戏 Lua MOD 的目录示例](https://www.nexusmods.com/wuchangfallenfeathers/mods/493?tab=description) 和 [UE4SS 的实际游戏 EXE 目录规则](https://docs.ue4ss.com/installation-guide.html) 整理。这里借鉴的是目录和复制方式，不引入这些其他 MOD 的依赖、按键或配置。**本项目仍未完成 Steam 版游戏内行为实测。**

<a id="xgp"></a>

### 2.2 PC Game Pass / XGP 版

本机实际目录为：

```text
C:\XboxGames\Wuchang PCGP\Content\Project_Plague\Binaries\WinGDK\
```

使用自己的实际安装盘符和路径。发布包的 `ue4ss` 文件夹合并到 `WinGDK`；Git 源码中的 `NeutralHumansDemo` 文件夹放入 `WinGDK\ue4ss\Mods\`。其余复制和检查步骤与 Steam 版相同；Steam 使用 `Win64`，本机 XGP 使用 `WinGDK`。

### 2.3 两个版本共用的目录检查

最终结构如下，`<游戏实际 EXE 目录>` 对应各自的 `Win64` 或 `WinGDK`：

```text
<游戏实际 EXE 目录>/
└─ ue4ss/
   └─ Mods/
      └─ NeutralHumansDemo/
         ├─ enabled.txt
         └─ Scripts/
            ├─ main.lua
            ├─ config.lua
            ├─ ming_instances.lua
            ├─ ming_policy.lua
            ├─ runtime.lua
            └─ targets.lua
```

- 不要放到最外层启动器旁边或 `Content/Paks/~mods`；这是 Lua MOD。
- 不要形成 `Mods\NeutralHumansDemo\NeutralHumansDemo\Scripts` 等多套一层的结构。
- 保留 `enabled.txt`，它让 UE4SS 加载本 MOD 入口；功能开关由 `Scripts/config.lua` 决定。若你自行在 `mods.txt` 中管理了此 MOD 的加载状态，请检查自己的条目，不要覆盖整个加载列表。
- 若前置采用自定义 UE4SS 工作目录，应将 `NeutralHumansDemo` 放入实际生效的 `Mods`，无需为了本 MOD 重排加载器目录。
- 执行命令时只检查静态名单，不进行周期扫描。日志位置见第 5 节。

本包提供手动安装结构，未制作或验证 Vortex/FOMOD 自动安装规则。

## 3. 通过配置开启或关闭

用记事本打开：

```text
ue4ss/Mods/NeutralHumansDemo/Scripts/config.lua
```

默认内容的有效配置如下：

```lua
return {
    enabled = true,
    testReload = true,
    manualOnly = true,
}
```

- `enabled = true`：开启。
- `enabled = false`：关闭。
- 使用小写 `true` / `false`，不要加引号。保留 `return`、花括号和逗号；保存为 UTF-8 的 `.lua` 文件，不要变成 `config.lua.txt`。
- **修改后完全退出并重启游戏。** 当前版本只在启动时读取配置，不会在游戏运行中自动重读。

0.4.0 没有注册任何快捷键。F8、F5 和早期版的 Ctrl+Alt 组合键均不再控制本 MOD。自由相机或小地图自身的按键功能由它们各自决定。

关闭配置后，下次启动只记录一条停用日志，不安装本 MOD 的 hook、扫描或感知修改。原型的修改保存在本次游戏进程内，没有主动写入存档的代码；重新启动会重新建立原版角色状态。

保持 `testReload` 和 `manualOnly` 为 `true`。只用 `enabled` 控制是否注册命令。

## 4. 更新与卸载

**更新：** 退出游戏，先保留你自己的 `Scripts/config.lua` 设置，再将新版同名文件覆盖到同一个 `NeutralHumansDemo` 目录。本包自带配置默认为 `true`，覆盖配置会重新开启。重启后旧版本注册的按键不会保留在新进程中。

**暂时停用：** 将配置改成 `false`，然后重启游戏。

**卸载：** 完全退出游戏，将 `ue4ss/Mods/NeutralHumansDemo` 文件夹移至回收站。如果你手动在 `mods.txt` 添加过本 MOD 的条目，一并移除该条目。其他 MOD 仍在使用 UE4SS 时，请保留共享的 UE4SS 和加载器。

请使用完整退出、重启的方式更新。调试期间本机使用 UE4SS 的 `Restart All Mods` 发生过崩溃，特别是该操作还会重载现有的小地图 DLL。

## 5. 如何确认生效

在 UE4SS 的 `UE4SS.log` 中搜索 `NeutralHumansDemo`。本机日志位于 `ue4ss/UE4SS.log`，其他 UE4SS 布局以实际工作目录为准。

开启时应出现：

```text
[NeutralHumansDemo] ready: manual only, no startup AI or timers
```

关闭时应出现：

```text
[NeutralHumansDemo] v0.4.0 disabled by Scripts/config.lua; no hooks or polling installed
```

`managed <角色路径>` 表示已对该实例应用感知设置；`retaliation <角色路径>` 表示已收到该实例的受击回调并恢复原设置。这些日志有助于定位问题，不能代替实际行为观察。

建议在新加载、尚未交战的场景中测试：先接近目标并等待，再主动攻击一次，观察是否反击。曾经受击的同一个实例在本次运行中会保持原版索敌；不要用它验证“重新中立”。

## 6. 范围、限制和兼容性

- 当前名单有 **53 个精确匹配的候选蓝图**，覆盖若干明军、官兵及章节变体；它不是已经逐个核实的“全部正常人”名单。
- **唐王行宫铠甲枪盾明军为旧版测试个案。** 普通士兵曾被报告仍主动攻击，当时存在旧版快捷键和自由相机冲突，尚未完成排除变量后的复测；不能据此宣称所有普通明军已通过。
- **百姓、全章节、全部羽化敌人对照测试尚未完成。** 明确位于羽化怪物专用目录的类没有列入名单；共享蓝图的异常变体仍可能需要进一步排除。
- 实现方式是暂时关闭选中角色的视觉、听觉主动索敌，因此也会影响其发现其他 NPC；尚未做到只对白无常过滤。
- 受击回调不区分伤害来源。被其他角色打到也可能恢复该实例的索敌；脱战后不会自动再次中立。
- 剧情强制目标、警报联动、特殊 AI、零伤害攻击等路径尚未全部验证。不是无敌、免伤或停止全部 AI 的 MOD。
- 不修改公共阵营表、原版 PAK 或伤害数值，不主动改写存档。本机曾与小地图及拍照 MOD 同时加载，但未完成所有组合和长时间稳定性测试。
- 其他改动 AI、感知、仇恨、同一批角色蓝图的 MOD 可能产生行为冲突；移除快捷键不能消除这类逻辑冲突。

## 7. 常见问题

**没有任何本 MOD 的日志：** 检查是否安装了可工作的 UE4SS，文件夹是否多套了一层，`enabled.txt` 是否存在，以及现有加载列表是否禁用了本 MOD。

**日志显示开启，但敌人仍主动攻击：** 先确认是正常明军或百姓、是新加载且没有受过攻击的实例，再检查有无该角色的 `managed` 日志。名单遗漏、特殊目标来源或其他 MOD 都需要进一步定位。反馈时提供章节/地点、武器和外观、何时受击，以及筛选后的 `NeutralHumansDemo` 日志行即可。

**改成 false 后仍有影响：** 完全退出游戏并重启；切回标题界面不等于重启进程。

**仍然看到旧的 F8/Ctrl+Alt 提示：** 旧进程或旧脚本仍在运行。检查是否装了两份同名 MOD，覆盖正确目录后完整重启。

**要不要重新打包 PAK 或放入 ~mods：** 不需要，这是 UE4SS Lua MOD。

更多原理、试验记录及验证边界见发布包的 `docs/NeutralHumans_TECHNICAL_REPORT_CN.md`。

## 8. 开源与许可

本项目自编 Lua、配置、名单、文档和构建脚本采用 MIT 许可证，允许商业使用、修改和再分发，须保留相应版权及许可声明。详见仓库根目录的 `LICENSE` 或发布包的 `LICENSE_NeutralMingSoldiers.txt`。游戏及 UE4SS 等第三方内容的权利不在本许可范围内。
