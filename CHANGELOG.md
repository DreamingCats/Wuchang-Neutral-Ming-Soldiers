# 更新记录 / Changelog

## v1.1.0 · 2026-12-18

保留原版视听与目标查询，通过 SetCurrentTarget 和 AITargetManager 的蓝图回调过滤玩家目标。AfterTakeDamage 从 F_HitData 读取伤害来源，只为确认受到玩家伤害的实例放行反击。来源未知时维持中立。底部旁白合并重复提示，约 3.2 秒后消失。需要完整重启游戏。离线模拟通过。玩家已确认 v1.1.0 的中立逻辑和字幕提示通过实机测试。

Player-specific target filtering and damage attribution with Chinese subtitles. Restart the game after upgrading. A player confirmed that the neutrality logic and on-screen messages worked in-game in v1.1.0.

**适用范围 / Scope**　沿用原版阵营判断，跳过第四章已有的友军。符合名单的敌对明军仍可受伤和反击，未套用原版友军的受击限制。

The game’s faction check excludes existing allies, including those in Chapter 4. Eligible hostile soldiers remain vulnerable and can retaliate against Wuchang.

## v1.0.0 · 2026-12-13

### 简体中文

在 PC Game Pass（WinGDK）版的实机测试中，明军的中立行为和游戏流畅度均表现正常。行宫后山屋顶和普元寺门后的明军均通过中立测试。其他章节和任务尚未逐一验证。

- 按当前章节加载明军名单，跳过已识别的精英、特殊怪和 Boss。
- 安装后默认自动启用，载入存档即可生效。
- 保留策略热重载。修改并保存 `ming_policy.lua` 后，在游戏中按 `F10` 打开 UE4SS 控制台，输入 `ming_neutral_reload` 并按回车即可应用更改，无需重启游戏。

### English

In testing on PC Game Pass (WinGDK), Ming soldiers behaved as expected and the game ran smoothly. Ming soldiers passed the neutrality test on the rooftop behind Tang Palace and just inside the gate of Puyuan Temple (普元寺). Testing has yet to cover every chapter and quest.

- The mod loads the Ming soldier list for the current chapter and skips known elites, special enemies, and bosses.
- The mod is enabled by default and takes effect when you load a save.
- Policy hot reload is still available. After saving your changes to `ming_policy.lua`, press `F10` in-game to open the UE4SS console, type `ming_neutral_reload`, and press Enter to apply the changes without restarting the game.

## 0.4.0 · 2026-12-12

- 使用游戏控制台命令 `ming_neutral_reload` 手动检查 276 个候选实例，不再每秒扫描。无模组快捷键。
- 行宫后山实测中持续运行较流畅。重载约停顿 10 秒，仍会出现攻击起手和战斗状态。WinGDK 在命令结束后可能报告 `FOutputDevice::Serialize` 输出错误，请检查 `UE4SS.log` 中的 `manual pass`。
- Run `ming_neutral_reload` after the area loads. There is no periodic scan or mod hotkey. The command can stall for about 10 seconds. Combat entry and attack windups remain possible. On WinGDK check the `manual pass` line in UE4SS.log if console output fails.

## Steam installation documentation — 2026-11-16

- 为本 MOD 补充 Steam 版安装步骤、Win64 路径和与 XGP WinGDK 的对照。
- 区分发布 ZIP 的 ue4ss 文件夹合并方式和 Git/GitHub 源码中的单独 MOD 文件夹复制方式。
- 补充最终目录、常见套层错误及目录依据；Steam 游戏内行为仍未实测。

## Dependency documentation — 2026-11-16

- 中英文 README、安装教程和发布元数据将前置明确为 Framecore 的 UE4SS for WFF（Nexus mod 384）。
- 按改版作者说明解释游戏适配原因，并区分上游输入回归、已接受的规避方案与本项目尚未验证的替换方案。
- 补充独立依赖说明及来源链接，安装包同步附带；不修改 MOD Lua 或游戏内已安装的加载器。

## Source repository — 2026-11-15

- 对外名称统一为 Neutral Ming Soldiers，保留内部 NeutralHumansDemo 标识。
- 整理完整自编 Lua、配置、名单、文档、入口检查和构建脚本，采用 MIT 许可。
- 构建产物移至 dist，附带 MIT 许可；本次仓库整理不改变 0.3.0 游戏行为代码。

## 0.3.0 — 2026-11-15

- 改为 `Scripts/config.lua` 的 `enabled` 配置，默认开启，修改后重启生效。
- 删除所有快捷键和未完成验证的按键屏幕提示；配置关闭时不加载 runtime、不注册 hook 或轮询。
- 保留已测试的角色筛选、感知控制、受击恢复逻辑和 53 个候选蓝图。
- 补充唐王行宫铠甲枪盾明军的玩家实测通过结果及对应受击回调日志。
- 增加中英文安装说明、完整技术报告及 Nexus 页面文案草稿。

## 0.2 — 开发中间版 / development build

- F8 与自由相机冲突后，曾改为 Ctrl+Alt+N 开启、Ctrl+Alt+M 关闭。
- 该中间版的日志记录了唐王行宫枪盾官兵的 `retaliation`。

## 0.1 — 开发原型 / development prototype

- 采用 F8/F5 调试感知设置与读回。
- 修复原版配置重置开关的问题，改用 `ChangeAlertStatu` 并处理 `LoadGlobalConfig`。
- 弃用导致异常的原生阵营写入试验，取消运行中热重载。
