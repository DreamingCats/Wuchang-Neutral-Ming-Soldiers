# v1.0.0 · Neutral Ming Soldiers for WUCHANG: Fallen Feathers

Aims to keep ordinary Ming soldiers neutral until attacked while preserving damage and retaliation.

**Test scope**　PC Game Pass (WinGDK), Chapter 1, rooftop behind Tang Palace. The tester reported normal behavior with the chapter-based rules. Steam, other chapters and quest progression have not been fully tested.

## Installation

1. Exit the game and install Framecore’s **[UE4SS for WFF](https://www.nexusmods.com/wuchangfallenfeathers/mods/384?tab=description)**. Generic UE4SS builds are unsupported.
2. Copy the entire `NeutralHumansDemo` folder including `enabled.txt` to the matching directory.

   - Steam — `Project_Plague/Binaries/Win64/ue4ss/Mods/`
   - PC Game Pass — `Project_Plague/Binaries/WinGDK/ue4ss/Mods/`

Enabled automatically when you load a save. The optional console command `ming_neutral_reload` reloads `ming_policy.lua` only. Restart after changing configuration, lists or other scripts.

To disable, set `enabled = false` in `Scripts/config.lua` and restart.

[简体中文](README.zh-CN.md) · [Installation guide](docs/INSTALL_EN.md) · [技术报告](docs/TECHNICAL_REPORT_zh-CN.md) · [Development](docs/DEVELOPMENT.md) · [MIT](LICENSE)
