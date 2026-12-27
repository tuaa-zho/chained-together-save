# TeamReturn · 链在一起全队回传

**简体中文** · [English](README.en.md)　|　[GitHub](https://github.com/tuaa-zho/chained-together-save) · [Gitee](https://gitee.com/tuaa/chained-together-save)

房主按 **F5** 记录房主当前位置，掉落时按 **F6** 回到最近一次存点。也可以打开游戏的「传送」页，按高度从最近五个存点里选一个。仅房主需要安装，支持单人和 2–4 人房间。

**v3.10.0** · Windows x64 · 目标游戏版本 **1.12.15** · 内含 UE4SS **4.0.0**

[下载 ZIP（GitHub）](https://github.com/tuaa-zho/chained-together-save/archive/refs/heads/main.zip) · [下载 ZIP（Gitee）](https://gitee.com/tuaa/chained-together-save/repository/archive/master.zip)

> **存点只在本局有效。** 进入新关卡会话或退出游戏后清空。需要下次接着玩时，请使用游戏自带的「保存并退出游戏」。建议在队友同意的私人房间使用。

## 房主安装

### Steam 创意工坊

[TeamReturn | 随时存档 · 全队传送 | Save & Teleport](https://steamcommunity.com/sharedfiles/filedetails/?id=3863526457)

1. 退出游戏，订阅并等待 Steam 下载完成。仅房主需要安装。
2. 打开游戏所在 Steam 库的 `steamapps\workshop\content\2567870\3863526457`。首次安装或从手动版切换时，运行一次 `Install.exe` 并确认游戏路径。保留旁边的 `Win64` 文件夹。
3. 脚本更新后，等 Steam 下载完成再重启游戏。取消订阅后，等 Steam 移除文件，重启即可停用。要移除加载脚本，请先退出游戏并运行 `Uninstall.exe`，再取消订阅。共用的 UE4SS 会保留。

### 手动安装 ZIP

以下步骤仅适用于手动版。使用工坊版时请保留安装器生成的加载脚本。

1. 退出游戏，下载并解压上方任意一个 ZIP。打开其中的 `Win64` 文件夹。
2. 在 Steam 库中右键《Chained Together》→ 管理 → 浏览本地文件，再进入 `ChainedTogether\Binaries\Win64`。确认能看到 `ChainedTogether-Win64-Shipping.exe`。
3. **首次安装**时，把压缩包内 `Win64` **里面的** `dwmapi.dll` 和 `ue4ss` 文件夹复制到这个目录。若已有同名文件，先备份，并按下方说明合并。
4. 重启游戏，自己创建房间并进入关卡。按 **F1**，能看到「全队回传」列表就说明脚本已加载。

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

- **已有 UE4SS 4.0.0**，仅复制 [TeamReturn 文件夹](Win64/ue4ss/Mods/TeamReturn) 到 `ue4ss\Mods\`，在原有 `mods.txt` 中添加或启用一行 `TeamReturn : 1`。整包的 [mods.txt](Win64/ue4ss/Mods/mods.txt) 会关闭其他内置 Mod，请保留自己的配置。
- **从上一版升级**，退出游戏，仅替换 [main.lua](Win64/ue4ss/Mods/TeamReturn/Scripts/main.lua)，然后重启。
- **停用**，退出游戏，将 `TeamReturn : 1` 改为 `TeamReturn : 0`。要卸载可再移走 `TeamReturn` 文件夹。其他 Mod 可能共用 UE4SS，请保留共用文件。

## 删除存点

房主打开 Esc → 游戏 → 传送 → 全队回传，点击「删除」，选中要移除的存点，再点上方「确认删除」。点「返回」退出删除模式。未确认时可直接返回取消。删除期间暂停快捷键，删除后其余存点按时间前移，空行不可传送。例如删除最新存点后，默认 F6 会回到原来的第二个存点。仅影响本局的 Mod 存点，不改动游戏原生存档。

## 自定义快捷键

游戏内按 Esc → 游戏 → 传送 → 全队回传 → 改键。点击要修改的操作，再按新键，立即生效并自动保存。再点同一行取消选择，也可禁用所选按键。第二页可恢复全部默认键。支持 F1–F10、数字、小键盘数字和除 WASD 外的字母。

也可在退出游戏后，在工坊目录中双击与 Install.exe 同级的 **Keybinds.exe**。选择按键，点击「保存」，再启动游戏。可调整全部 9 项。NUM 表示数字小键盘（打开 Num Lock），OFF 关闭该快捷键，鼠标仍可操作。恢复默认后也需保存。

工具会拦截重复按键，避开 WASD、空格、Esc、F11 和 F12。脚本会跳过已被其他 UE4SS 模组注册的同名单键，显示为「—」。无法检测游戏自定义键或其他软件的全部快捷键，建议优先用空闲的小键盘键。配置保存在 `%LOCALAPPDATA%\TeamReturn-Keys.ini`，不会随工坊更新覆盖。手动版也可用记事本创建此文件，每行一项，未填写的沿用默认值。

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

## 操作

**鼠标**　按 Esc 进入「游戏」→「传送」，右侧是「全队回传」。房主点「保存当前位置」。点有米数的行会尝试自动关闭设置，关闭后执行回传。若设置仍然打开，手动关掉即可。空行置灰且不可回传。悬停和按下时优先使用游戏传送按钮的样式，无法读取时使用半透明高亮。

**键盘**　在游戏画面中直接操作。设置页内按回传键会选中存点，关闭设置后执行。

| 按键 | 功能 |
| --- | --- |
| F5 | 以房主当前位置存点。看到「存档成功」才算记录成功 |
| F6 | 回到最新存点 |
| F7 / F8 / F9 / F10 | 分别回到倒数第 2 / 3 / 4 / 5 个存点 |
| F1 | 展开或收起临时列表，约 6.5 秒后自动收起 |
| F2 | 循环切换临时列表和提示的大小 |
| F3 | 在设置页外切换 Mod 显示的鼠标指针 |

**例子**　先在 1500 米存点，再在 1600 米存点。此时 F6 返回 1600 米，F7 返回 1500 米。顺序按保存时间排列，和海拔无关。第六次保存会挤掉最早的一条。

## 落点与常见问题

全队共用房主的一个存点，初始回传目标上移 10 厘米。存点时无需队友站稳。回传时不检查坡度、间距或角色碰撞。原平台消失时使用保存的世界坐标，可能落空。游戏碰撞仍可能把队员挤开。建议房主在平台中央存点。

脚本调用游戏的救援流程，并尝试恢复每位玩家保存时的世界朝向和视角。在移动或旋转平台上，脚本按平台上的相对位置计算落点，回传后最多跟随约 8 秒。最初约 1.55 秒后，移动或跳跃可提前结束跟随。小平台、快速旋转和网络延迟仍可能影响落地。

| 提示或现象 | 处理方法 |
| --- | --- |
| 仅房主可用 | 让创建房间的人安装并操作 |
| 按键无反应 | 确认没有多套一层 `Win64`，检查 `mods.txt` 和 `ue4ss\UE4SS.log` 中的 `[TeamReturn] 3.10.0 ready`。笔记本可能要配合 Fn |

## 源码与致谢

- [TeamReturn Lua 源码](Win64/ue4ss/Mods/TeamReturn/Scripts/main.lua) 可直接运行。开发者可克隆仓库，在根目录执行 `npm ci` 和 `npm test`。测试模拟菜单点击、快捷键与回传触发，不覆盖真实多人联机物理。玩家无需安装 Node.js。
- 感谢 [xiaoxiao921](https://github.com/xiaoxiao921) 创作的 [UnchainedTogether](https://github.com/xiaoxiao921/UnchainedTogether)，其手动存点与传送功能启发了这个项目。TeamReturn 使用 UE4SS Lua 独立实现，无需安装原工具或其 `d3d12.dll`。
- 感谢 [UE4SS 团队及贡献者](https://github.com/UE4SS-RE/RE-UE4SS) 提供 Lua 运行环境和 UEHelpers。随附文件来自 [UE4SS v4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0)，保留了[原 MIT 许可和版权声明](Win64/ue4ss/LICENSE)。
- 感谢 Anegar Games 和 Lab42 开发[《Chained Together》](https://store.steampowered.com/app/2567870/Chained_Together/)。本项目为非官方社区 Mod。
