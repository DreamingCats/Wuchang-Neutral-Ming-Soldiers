# v1.0.0 · 明末：渊虚之羽｜明军中立

[English](README.md) · [安装说明](docs/INSTALL_zh-CN.md) · [技术报告](docs/TECHNICAL_REPORT_zh-CN.md) · [Development](docs/DEVELOPMENT.md) · [MIT](LICENSE)

让普通明军在白无常未主动攻击时保持中立，保留受击和反击能力。

**测试范围**　玩家在 PC Game Pass（WinGDK）版实测确认，唐王行宫·行宫后山屋顶和普元寺门后的明军均通过中立测试。Steam 版、其他章节和全部任务流程尚未逐一验证。

## 实机演示

| 唐王行宫 · 行宫后山屋顶 | 普元寺 · 山门后 |
| :---: | :---: |
| [![唐王行宫 · 行宫后山屋顶](docs/media/明军中立-唐王行宫.gif)](docs/media/明军中立-唐王行宫.mp4?raw=true) | [![普元寺 · 山门后](docs/media/明军中立-普元寺.gif)](docs/media/明军中立-普元寺.mp4?raw=true) |
| [下载完整视频 · MP4 · 17 秒](docs/media/明军中立-唐王行宫.mp4?raw=true) | [下载完整视频 · MP4 · 15 秒](docs/media/明军中立-普元寺.mp4?raw=true) |

## 安装

1. 退出游戏，安装 Framecore 的 **[UE4SS for WFF](https://www.nexusmods.com/wuchangfallenfeathers/mods/384?tab=description)**，通用版 UE4SS 不受支持。
2. 将完整的 `NeutralHumansDemo` 文件夹复制到对应目录，保留 `enabled.txt`。

   - Steam — `Project_Plague/Binaries/Win64/ue4ss/Mods/`
   - PC Game Pass — `Project_Plague/Binaries/WinGDK/ue4ss/Mods/`

安装后默认启用。载入存档即可，无需按键。控制台命令 `ming_neutral_reload` 可单独热重载 `ming_policy.lua`。修改配置、名单或其他脚本后请重启游戏。

要停用，请将 `Scripts/config.lua` 中的 `enabled` 改为 `false` 并重启游戏。
