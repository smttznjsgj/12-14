# 长冬 0.03  ·  The Endless Winter

**接手开发先读 [角色试斧场交接](HANDOFF.md)。** 当前迭代在 `game/feel/arena.tscn`，用 F6 试玩。F5 启动原版剧情。下方发行包链接对应本地构建目录，仓库提供源码。

一个女孩沿着白桦林里的车辙往东走。雪地上只有她一人的脚印，木屋的烟囱却还冒着烟。

[macOS 应用](dist/长冬-0.03.app)　[macOS ZIP](dist/长冬-0.03-macOS.zip)　[Windows x64 ZIP](dist/长冬-0.03-Windows-x64.zip)　[Godot 工程](game/project.godot)

![游戏主菜单](docs/preview/title.png)

## 开始

- macOS 版适用于 Apple Silicon 与 Intel，可在 Finder 双击应用。应用使用本机临时签名。
- Windows x64 版解压后运行 `长冬-0.03.exe`，同目录保留 `长冬-0.03.pck`。两版均可离线运行。

雪林、村庄和门前延续同一张地图。第一章路段缩短，过界后即可看见村口院门。靠近路牌、信箱、水泵等物件可查看内容，剧情字幕可边走边读。

| 操作 | 键盘 / 鼠标 | 手柄 |
|---|---|---|
| 移动、选择 | WASD、方向键 | 左摇杆、十字键 |
| 挥动 | J 或鼠标左键，按住蓄力，松开出手 | X |
| 闪避 | 空格 | B |
| 食用 | K | Y |
| 交互 | E | A |
| 确认、收起 | 回车、点击 | A |
| 暂停、返回 | Esc | Start、菜单中 B |

按靠近对象时显示的按键读牌、调查或在火边保存。设置可重绑键盘，调整音乐、音效和显示，开启两次按键蓄力、大号字幕、环境字幕、减弱动态或高对比预警。两次按键蓄力模式下第二次按键出手。战斗中用移动方向瞄准。

![白桦林中的黄牌](docs/preview/forest.png)

## 存档

macOS 路径为 `~/Library/Application Support/EndlessWinter/`，Windows 路径为 `%APPDATA%\EndlessWinter\`。最近的篝火记录与上一处不同篝火分别保存在 `fire.sav` 和 `fire.prev`。保存后才能从主菜单继续。新游戏确认替换之前的旅程。设置独立存放在 `settings.cfg`。备份进度时请一起复制两份记录。

## 开发入口

Windows 角色试斧场可双击 [Play-Player.cmd](Play-Player.cmd) 启动。在 Godot 编辑器中打开 [arena.tscn](game/feel/arena.tscn) 后按 F6 也可试玩。这个场景在本机 Godot 4.6.3 上开发，操作、资产和验证见 [角色测试交接](docs/PLAYER_FEEL.md)。

工程和发行包统一使用《长冬》。在已安装的 Godot 4.7.2 中导入 `game/project.godot`，按 F5 运行。在 macOS 双击 [tools/build.command](tools/build.command) 可重新生成两个版本。脚本需要 Godot 4.7.2 的 macOS 和 Windows x64 导出模板，支持 `macOS` 或 `Windows` 参数单独构建。可用环境变量 GODOT 指定引擎。

以下内容包含剧情和路线规则，建议初次游玩后再看。

- [AGENTS.md](AGENTS.md) 规定后续 AI 的修改边界和交付要求。
- [SPEC.md](SPEC.md) 记录游戏规则、实现对应关系、与提案的差异。
- [资源清单](docs/ASSETS.md) 和 [生成提示词](docs/PROMPTS.md) 追踪素材来源。
- [构建与交接](docs/HANDOFF.md) 记录当前检查范围、风险和验证入口。
- [参考资料副本](参考/) 收录两份 Word 原稿和整套分卷方案。原件与副本均不属于 Godot 资源目录。
