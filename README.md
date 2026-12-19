# v1.1.0 · Neutral Ming Soldiers for WUCHANG: Fallen Feathers

**Download**　[GitHub Releases](https://github.com/DreamingCats/Wuchang-Neutral-Ming-Soldiers/releases) · [Nexus Mods](https://www.nexusmods.com/wuchangfallenfeathers/mods/496)

[简体中文](README.zh-CN.md) · [Installation guide](docs/INSTALL_EN.md) · [技术报告](docs/TECHNICAL_REPORT_zh-CN.md) · [Development](docs/DEVELOPMENT.md) · [MIT](LICENSE)

Selected hostile Ming soldiers stay neutral until the mod can trace damage to Wuchang. You can still injure or kill them. A hit from another enemy does not give a soldier a reason to retaliate against you.

**How this relates to game patch 1.5**　Some unfeathered Ming soldiers in Chapter 4 are already friendly and cannot be attacked. Mod v1.1.0 uses the game’s faction check to skip friendly and neutral characters. For eligible hostile soldiers, it filters Wuchang out of target selection while leaving other targets available. See the [technical comparison in Chinese](docs/TECHNICAL_REPORT_zh-CN.md#patch-15).

**Test scope**　A player confirmed that the neutrality logic and on-screen messages worked in-game in v1.1.0. For v1.0.0 on PC Game Pass (WinGDK), the tester confirmed that Ming soldiers remained neutral both on the rooftop behind Tang Palace and just inside the gate of Puyuan Temple (普元寺). Steam, other chapters and quest progression have not been fully tested.

## Gameplay demos

### Tang Palace · Rear hillside rooftop

https://github.com/user-attachments/assets/3aa9ae23-3897-4325-802a-00a66981b877

### Puyuan Temple · Inside the gate

https://github.com/user-attachments/assets/ef869604-0a64-4df2-8650-d644f7345efc

## Installation

1. Exit the game and install Framecore’s **[UE4SS for WFF](https://www.nexusmods.com/wuchangfallenfeathers/mods/384?tab=description)**. Generic UE4SS builds are unsupported.
2. Copy the entire `NeutralHumansDemo` folder including `enabled.txt` to the matching directory.

   - Steam — `Project_Plague/Binaries/Win64/ue4ss/Mods/`
   - PC Game Pass — `Project_Plague/Binaries/WinGDK/ue4ss/Mods/`

Enabled automatically when you load a save. The optional console command `ming_neutral_reload` reloads `ming_policy.lua` only. Restart after changing configuration, lists or other scripts.

To disable, set `enabled = false` in `Scripts/config.lua` and restart.
