# TeamReturn · Team checkpoints for Chained Together

[简体中文](README.md) · **English**　|　[GitHub](https://github.com/tuaa-zho/chained-together-save) · [Gitee](https://gitee.com/tuaa/chained-together-save)

Press **F5** to mark the host's position and **F6** to bring everyone back during a fall. The host can also pick one of the last five checkpoints by height from the game's teleport menu. Only the host needs to install the mod. It supports solo play and groups of 2–4.

**v3.10.0** · Windows x64 · Targets game version **1.12.15** · Includes UE4SS **4.0.0**

[Download ZIP from GitHub](https://github.com/tuaa-zho/chained-together-save/archive/refs/heads/main.zip) · [Download ZIP from Gitee](https://gitee.com/tuaa/chained-together-save/repository/archive/master.zip)

> **Checkpoints last for the current session only.** Starting a new level session or quitting clears the list. Use the game's own save and exit option to continue another day. Play in a private lobby with everyone's agreement.

## Host installation

### Steam Workshop

[TeamReturn | 随时存档 · 全队传送 | Save & Teleport](https://steamcommunity.com/sharedfiles/filedetails/?id=3863526457)

1. Close the game, subscribe and wait for Steam to finish downloading. Only the host needs to install.
2. Open `steamapps\workshop\content\2567870\3863526457` in the Steam library containing the game. For first-time setup or migration from the ZIP, run `Install.exe` once and confirm the game path. Keep the `Win64` folder beside it.
3. Restart after Steam finishes downloading script updates. To disable, unsubscribe and restart after Steam removes the files. To remove the loader, close the game and run `Uninstall.exe` before unsubscribing. Shared UE4SS files remain.

### Manual ZIP installation

The steps below apply only to the standalone ZIP. Keep the installer-generated loader intact when using the Workshop version.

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

## Delete a checkpoint

As host, go to Esc → Game → Teleport → 全队回传. Click 删除 (Delete), select a checkpoint and click 确认删除 (Confirm) at the top. Click 返回 (Back) to leave or cancel before confirming. Shortcuts pause during deletion. The remaining marks move up in order and empty rows cannot teleport. If you delete the newest mark, F6 now recalls the previous one by default. Only this session’s mod checkpoints are affected. Native game saves stay intact.

## Custom key bindings

Go to Esc → Game → Teleport → 全队回传 → 改键. Click an action and press a new key. Changes apply and save immediately. Click the same row to cancel or use the bottom button to disable the selected shortcut. Page 2 lets you reset all keys. Use F1–F10, digits, numpad digits or letters except WASD.

Alternatively, close the game and run **Keybinds.exe** beside Install.exe in the Workshop folder. Choose keys, click Save and restart. NUM means numpad (enable Num Lock). OFF disables a shortcut without disabling mouse controls. Click Reset then Save to restore defaults.

The editor rejects duplicates and excludes WASD, Space, Esc, F11 and F12. A key already registered by another UE4SS mod is skipped and shown as “—”. Other games, overlays and custom controls can still conflict. Try unused numpad keys first. Workshop updates preserve `%LOCALAPPDATA%\TeamReturn-Keys.ini`. Manual users can create this text file with one setting per line. Omitted entries use defaults.

~~~ini
Save=F5
Return1=F6
Return2=F7
Return3=F8
Return4=F9
Return5=F10
List=F1
Size=F2
Cursor=F3
~~~

## Controls

**Mouse** — Press Esc and open the game settings tab with the teleport options. The mod's interface uses Chinese labels. Find **全队回传** (Team Return) on the right. Click **保存当前位置** (Save current position). Click a row with a height to close settings and recall the team. If the menu stays open, close it manually to complete the recall. Empty rows are dimmed and inactive. Hover and press effects use the native teleport button style when available, with a translucent highlight as a fallback.

**Keyboard** — During gameplay, recall keys act immediately. In the teleport menu, a recall key selects a checkpoint for when you close settings.

| Key | Action |
| --- | --- |
| F5 | Save the host's current position. Look for 存档成功 (saved) |
| F6 | Return to the newest checkpoint |
| F7 / F8 / F9 / F10 | Return to the second, third, fourth or fifth most recent checkpoint |
| F1 | Show or hide the temporary list. It closes after about 6.5 seconds |
| F2 | Cycle through sizes for the temporary list and notifications |
| F3 | Toggle the mod's mouse cursor outside the teleport menu |

**Example** — Save at 1,500 m and then at 1,600 m. F6 now takes you to 1,600 m and F7 to 1,500 m. The list follows save time, regardless of height. A sixth save replaces the oldest entry.

## Landing and troubleshooting

All players target the same point 10 cm above the host's mark. Teammates can be airborne when you save. There are no slope, spacing or player collision checks. If the platform disappears, recall uses the saved world coordinates and you may fall. Game physics can push players apart. Mark the center of a platform when possible.

TeamReturn uses the game's rescue system and attempts to restore each player's saved world-facing direction and camera view. On moving or rotating platforms it recalculates each landing point relative to the platform and tracks movement for up to eight seconds after recall. After about 1.55 seconds, moving or jumping can end tracking early. Small platforms, rapid rotation and network latency can still affect landings.

| Message or symptom | What to do |
| --- | --- |
| 仅房主可用 (host only) | Ask the lobby host to install and operate the mod |
| Keys do nothing | Check for a nested `Win64` folder, verify `mods.txt` and look for `[TeamReturn] 3.10.0 ready` in `ue4ss\UE4SS.log`. Some keyboards require Fn |

## Source and credits

- [TeamReturn Lua source](Win64/ue4ss/Mods/TeamReturn/Scripts/main.lua) runs directly in UE4SS. For development, clone the repository and run `npm ci` followed by `npm test` in the root. The tests simulate menu clicks, key bindings and recall dispatch. Multiplayer physics require in-game testing. Players do not need Node.js.
- Thanks to [xiaoxiao921](https://github.com/xiaoxiao921), author of [UnchainedTogether](https://github.com/xiaoxiao921/UnchainedTogether), for inspiring the manual checkpoint and teleport features. TeamReturn is an independent UE4SS Lua implementation. It runs without UnchainedTogether or its `d3d12.dll`.
- Thanks to the [UE4SS team and contributors](https://github.com/UE4SS-RE/RE-UE4SS) for the Lua runtime and UEHelpers. The bundled [UE4SS v4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0) files retain their [MIT license and copyright notice](Win64/ue4ss/LICENSE).
- Thanks to Anegar Games and Lab42 for developing [Chained Together](https://store.steampowered.com/app/2567870/Chained_Together/). TeamReturn is an unofficial community mod.
