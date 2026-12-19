# v1.1.0 · 明末：渊虚之羽｜明军中立

**下载**　[GitHub Releases](https://github.com/DreamingCats/Wuchang-Neutral-Ming-Soldiers/releases) · [Nexus Mods](https://www.nexusmods.com/wuchangfallenfeathers/mods/496)

[English](README.md) · [安装说明](docs/INSTALL_zh-CN.md) · [技术报告](docs/TECHNICAL_REPORT_zh-CN.md) · [Development](docs/DEVELOPMENT.md) · [MIT](LICENSE)

名单内原本敌对的普通明军会保持中立，直到确认白无常伤到了该名士兵。玩家仍可攻击和击杀这些明军，其他敌人造成的伤害不会让他们转而报复无常。

**与游戏 1.5 的关系**　第四章部分未羽化明军在原版中已是友军，玩家无法攻击他们。v1.1.0 沿用游戏的阵营判断，跳过已有的友军和中立角色。对原本敌对的明军，模组只过滤指向无常的攻击目标，保留他们对其他敌人的反应。详见[原版对照与实现依据](docs/TECHNICAL_REPORT_zh-CN.md#patch-15)。

**测试范围**　玩家已确认 v1.1.0 的中立逻辑和字幕提示通过实机测试。v1.0.0 玩家在 PC Game Pass（WinGDK）版实测确认，唐王行宫·行宫后山屋顶和普元寺门后的明军均通过中立测试。Steam 版、其他章节和全部任务流程尚未逐一验证。

## 实机演示

### 唐王行宫 · 行宫后山屋顶

https://github.com/user-attachments/assets/3aa9ae23-3897-4325-802a-00a66981b877

### 普元寺 · 山门后

https://github.com/user-attachments/assets/ef869604-0a64-4df2-8650-d644f7345efc

## 安装

1. 退出游戏，安装 Framecore 的 **[UE4SS for WFF](https://www.nexusmods.com/wuchangfallenfeathers/mods/384?tab=description)**，通用版 UE4SS 不受支持。
2. 将完整的 `NeutralHumansDemo` 文件夹复制到对应目录，保留 `enabled.txt`。

   - Steam — `Project_Plague/Binaries/Win64/ue4ss/Mods/`
   - PC Game Pass — `Project_Plague/Binaries/WinGDK/ue4ss/Mods/`

安装后默认启用。载入存档即可，无需按键。控制台命令 `ming_neutral_reload` 可单独热重载 `ming_policy.lua`。修改配置、名单或其他脚本后请重启游戏。

要停用，请将 `Scripts/config.lua` 中的 `enabled` 改为 `false` 并重启游戏。
