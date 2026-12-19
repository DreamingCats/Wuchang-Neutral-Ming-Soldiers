# Development

## Repository scope

The default entry waits for player and hook readiness, checks loaded AI once and handles subsequent initialization events. Each actor’s map path selects a chapter instance list and class list. The original targets.lua and ming_instances.lua are reference data only. The optional ming_neutral_reload command reloads the policy and checks loaded actors again.

Keep the existing `NeutralHumansDemo` deployment directory and module names when updating the public project title. Changing these internal names could leave users with duplicate installations.

## Build

Pushes to `main` build the installable ZIP under **Actions → Build mod ZIP → Artifacts**. Pushes to `develop` do not run the workflow.

To publish after merging, tag the merged commit on `main` with `v` followed by `VERSION` from `build_release.py` (for example, `v1.1.0`). Push the tag. The tag workflow checks the version and main history, builds once and attaches that run's ZIP to a new GitHub Release with generated notes. Existing releases are never overwritten.

Use Python 3 with no additional packages:

```sh
python build_release.py
```

The builder uses an explicit file list, updates the generated target-list appendix in the technical report, and creates `dist/Neutral-Ming-Soldiers-1.1.0.zip`. It checks the whitelist, absence of old keybindings/native team-write calls, and archive contents. `dist/` is not committed.

## Configuration-entry check

With an available Lua 5.3+ interpreter:

```sh
lua tests/verify_release.lua NeutralHumansDemo/Scripts
lua tests/verify_runtime.lua NeutralHumansDemo/Scripts
lua tests/verify_subtitle.lua NeutralHumansDemo/Scripts
```

The entry test checks 15 scripts and 245 paths. The runtime test simulates startup, chapter filtering, exclusions, damage and reload with stubbed UE4SS objects. The subtitle test checks caption behavior. These simulations do not verify gameplay.

## Game testing

Use Chapter 4 allies from game patch 1.5 as controls. Confirm that the mod skips them and preserves their existing damage rules. For a listed hostile soldier, check that a third-party hit leaves Wuchang filtered, that other targets remain available, and that a confirmed player hit enables retaliation only for that soldier. See the [technical report](TECHNICAL_REPORT_zh-CN.md#patch-15).

Install into a working [UE4SS for WFF](https://www.nexusmods.com/wuchangfallenfeathers/mods/384?tab=description) environment. The tested WFF package is 1.79, with core 3.0.1 Beta / cac01ee2; newer generic upstream replacements have not been validated. See [dependency rationale](UE4SS_DEPENDENCY.md). Fully exit and restart after changing source or configuration. Avoid Restart All Mods: a full reload crashed during local development while other mods were also being reinitialized.

For each new whitelist entry, test both configurations on a fresh, previously unhit instance. Record location, appearance, original attitude, passive application and retaliation. Include an abnormal/feathered enemy control where appropriate. Do not mark additional characters or chapters verified based solely on field writes or class names.

When modifying the AI logic, check forced targets, alarms, configuration resets and damage from non-player sources. Known limitations and earlier failed routes are documented in the technical report.

## Contributions and attribution

Keep each change focused and state what was actually tested. Use your own Git identity. AI-assisted contributions may record the tool in the commit message using `Assisted-by: OpenAI Codex (https://github.com/openai/codex)` or an equivalent accurate attribution. Do not list tools that did not contribute.

Contributions to this repository are intended to use its MIT license. Do not add game resources, saves, raw player logs, credentials, third-party executables or extracted SDK/usmap dumps. Describe investigation findings in original prose and keep raw evidence local.
