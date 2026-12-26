# TeamReturn · 链在一起全队回传

**简体中文** · [English](README.en.md)　|　[GitHub](https://github.com/tuaa-zho/chained-together-save) · [Gitee](https://gitee.com/tuaa/chained-together-save)

房主按 **F5** 记录全队当前位置，掉落时按 **F6** 回到最近一次存点。也可以打开游戏的「传送」页，按高度从最近五个存点里选一个。仅房主需要安装，支持单人和 2–4 人房间。

**v3.6.1** · Windows x64 · 目标游戏版本 **1.12.15** · 内含 UE4SS **4.0.0**

[下载 ZIP（GitHub）](https://github.com/tuaa-zho/chained-together-save/archive/refs/heads/main.zip) · [下载 ZIP（Gitee）](https://gitee.com/tuaa/chained-together-save/repository/archive/master.zip)

> **存点只在本局有效。** 进入新关卡会话或退出游戏后清空。需要下次接着玩时，请使用游戏自带的「保存并退出游戏」。建议在队友同意的私人房间使用。

## 房主安装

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

## 操作

**鼠标**　按 Esc 进入「游戏」→「传送」，右侧是「全队回传」。等所有人站稳后点「保存当前位置」。点有米数的行会尝试自动关闭设置，关闭后执行回传。若设置仍然打开，手动关掉即可。空行不可回传。

**键盘**　在游戏画面中直接操作。设置页内按回传键会选中存点，关闭设置后执行。

| 按键 | 功能 |
| --- | --- |
| F5 | 全员站稳后存点。看到「存档成功」才算记录成功 |
| F6 | 回到最新存点 |
| F7 / F8 / F9 / F10 | 分别回到倒数第 2 / 3 / 4 / 5 个存点 |
| F1 | 展开或收起临时列表，约 6.5 秒后自动收起 |
| F2 | 循环切换临时列表和提示的大小 |
| F3 | 在设置页外切换 Mod 显示的鼠标指针 |

**例子**　先在 1500 米存点，再在 1600 米存点。此时 F6 返回 1600 米，F7 返回 1500 米。顺序按保存时间排列，和海拔无关。第六次保存会挤掉最早的一条。

## 落点与常见问题

脚本调用游戏的救援流程，并尝试恢复每位玩家保存时的世界朝向和视角。在移动或旋转平台上，脚本按平台上的相对位置计算落点，回传后最多跟随约 8 秒。最初约 1.55 秒后，移动或跳跃可提前结束跟随。小平台、快速旋转和网络延迟仍可能影响落地。

| 提示或现象 | 处理方法 |
| --- | --- |
| 仅房主可用 | 让创建房间的人安装并操作 |
| 未保存，请全员站稳 | 等所有人落地，远离边缘后再按 F5。失败不会新增存点 |
| 队伍变化 | 人数或玩家身份变化后，等新队伍站稳再保存 |
| 平台不稳 / 落点不安全 | 原平台无法确认、坡度过大、落点过近或间距变化过大时会取消本次回传。**原存点仍在**，等平台转过来再试或选择较早的存点 |
| 按键无反应 | 确认没有多套一层 `Win64`，检查 `mods.txt` 和 `ue4ss\UE4SS.log` 中的 `[TeamReturn] 3.6.1 ready`。笔记本可能要配合 Fn |

## 源码与致谢

- [TeamReturn Lua 源码](Win64/ue4ss/Mods/TeamReturn/Scripts/main.lua) 可直接运行。开发者可克隆仓库，在根目录执行 `npm ci` 和 `npm test`。测试模拟菜单点击、快捷键与回传触发，不覆盖真实多人联机物理。玩家无需安装 Node.js。
- 感谢 [xiaoxiao921](https://github.com/xiaoxiao921) 创作的 [UnchainedTogether](https://github.com/xiaoxiao921/UnchainedTogether)，其手动存点与传送功能启发了这个项目。TeamReturn 使用 UE4SS Lua 独立实现，无需安装原工具或其 `d3d12.dll`。
- 感谢 [UE4SS 团队及贡献者](https://github.com/UE4SS-RE/RE-UE4SS) 提供 Lua 运行环境和 UEHelpers。随附文件来自 [UE4SS v4.0.0](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0)，保留了[原 MIT 许可和版权声明](Win64/ue4ss/LICENSE)。
- 感谢 Anegar Games 和 Lab42 开发[《Chained Together》](https://store.steampowered.com/app/2567870/Chained_Together/)。本项目为非官方社区 Mod。
