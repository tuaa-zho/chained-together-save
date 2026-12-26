# TeamReturn · Team checkpoints for Chained Together

[简体中文](README.md) · **English**　|　[GitHub](https://github.com/tuaa-zho/chained-together-save) · [Gitee](https://gitee.com/tuaa/chained-together-save)

Press **F5** to mark the team's position and **F6** to bring everyone back during a fall. The host can also pick one of the last five checkpoints by height from the game's teleport menu. Only the host needs to install the mod. It supports solo play and groups of 2–4.

**v3.6.1** · Windows x64 · Targets game version **1.12.15** · Includes UE4SS **4.0.0**

[Download ZIP from GitHub](https://github.com/tuaa-zho/chained-together-save/archive/refs/heads/main.zip) · [Download ZIP from Gitee](https://gitee.com/tuaa/chained-together-save/repository/archive/master.zip)

> **Checkpoints last for the current session only.** Starting a new level session or quitting clears the list. Use the game's own save and exit option to continue another day. Play in a private lobby with everyone's agreement.

## Host installation

1. Close the game. Download either ZIP above, extract it and open the included `Win64` folder.
2. In Steam, right-click **Chained Together** → **Manage** → **Browse local files**. Open `ChainedTogether\Binaries\Win64` and look for `ChainedTogether-Win64-Shipping.exe`.
3. **For a fresh install**, copy both `dwmapi.dll` and the `ue4ss` folder **inside** the extracted `Win64` into the folder containing the executable. Back up any existing files with the same names and follow the merge instructions below.
4. Start the game, host a lobby and enter a level. Press **F1** to check that the **全队回传** (Team Return) list appears.

```text
ChainedTogether\Binaries\Win64\
├── ChainedTogether-Win64-Shipping.exe
├── dwmapi.dll
└── ue4ss\
    ├── UE4SS.dll
    └── Mods\
        ├── mods.txt
        └── TeamReturn\Scripts\main.lua
```

- **Already using UE4SS 4.0.0?** Copy just the [TeamReturn folder](Win64/ue4ss/Mods/TeamReturn) into `ue4ss\Mods\`. Add or enable one line reading `TeamReturn : 1` in your existing `mods.txt`. Keep your other entries. The bundled [mods.txt](Win64/ue4ss/Mods/mods.txt) disables the other built-in mods.
- **Updating TeamReturn?** Close the game, replace only [main.lua](Win64/ue4ss/Mods/TeamReturn/Scripts/main.lua) and restart.
- **Disabling or removing it?** Close the game and change `TeamReturn : 1` to `TeamReturn : 0`. You can then remove the `TeamReturn` folder. Keep shared UE4SS files if other mods use them.

## Controls

**Mouse** — Press Esc and open the game settings tab with the teleport options. The mod's interface uses Chinese labels. Find **全队回传** (Team Return) on the right. When everyone has stable footing, click **保存当前位置** (Save current position). Click a row with a height to close settings and recall the team. If the menu stays open, close it manually to complete the recall. Empty rows have no destination.

**Keyboard** — During gameplay, recall keys act immediately. In the teleport menu, a recall key selects a checkpoint for when you close settings.

| Key | Action |
| --- | --- |
| F5 | Mark the team once everyone is standing still. Look for 存档成功 (saved) |
| F6 | Return to the newest checkpoint |
| F7 / F8 / F9 / F10 | Return to the second, third, fourth or fifth most recent checkpoint |
| F1 | Show or hide the temporary list. It closes after about 6.5 seconds |
| F2 | Cycle through sizes for the temporary list and notifications |
| F3 | Toggle the mod's mouse cursor outside the teleport menu |

**Example** — Save at 1,500 m and then at 1,600 m. F6 now takes you to 1,600 m and F7 to 1,500 m. The list follows save time, regardless of height. A sixth save replaces the oldest entry.

## Landing and troubleshooting

TeamReturn uses the game's rescue system and attempts to restore each player's saved world-facing direction and camera view. On moving or rotating platforms it recalculates each landing point relative to the platform and tracks movement for up to eight seconds after recall. After about 1.55 seconds, moving or jumping can end tracking early. Small platforms, rapid rotation and network latency can still affect landings.

| Message or symptom | What to do |
| --- | --- |
| 仅房主可用 (host only) | Ask the lobby host to install and operate the mod |
| 未保存 (save failed) | Have everyone stand on solid ground away from edges. Press F5 again. A failed save adds no entry |
| 队伍变化 (team changed) | Make a fresh checkpoint after a change of players or team size |
| 平台不稳 / 落点不安全 (unstable platform or unsafe landing) | The mod cancels a recall if it cannot confirm the original surface, the slope is too steep, players would land too close together or their spacing has changed too much. **The checkpoint stays in the list.** Wait for the platform to rotate back or choose another entry |
| Keys do nothing | Check for a nested `Win64` folder, verify `mods.txt` and look for `[TeamReturn] 3.6.1 ready` in `ue4ss\UE4SS.log`. Some keyboards require Fn |

## Source and credits

- [TeamReturn Lua source](Win64/ue4ss/Mods/TeamReturn/Scripts/main.lua) runs directly in UE4SS. For development, clone the repository and run `npm ci` followed by `npm test` in the root. The tests simulate menu clicks, key bindings and recall dispatch. Multiplayer physics require in-game testing. Players do not need Node.js.
- Thanks to [xiaoxiao921](https://github.com/xiaoxiao921), author of [UnchainedTogether](https://github.com/xiaoxiao921/UnchainedTogether), for inspiring the manual checkpoint and teleport features. TeamReturn is an independent UE4SS Lua implementation. It runs without UnchainedTogether or its `d3d12.dll`.
- Thanks to the [UE4SS team and contributors](https://github.com/UE4SS-RE/RE-UE4SS) for the Lua runtime and UEHelpers. The bundled [UE4SS v4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0) files retain their [MIT license and copyright notice](Win64/ue4ss/LICENSE).
- Thanks to Anegar Games and Lab42 for developing [Chained Together](https://store.steampowered.com/app/2567870/Chained_Together/). TeamReturn is an unofficial community mod.
