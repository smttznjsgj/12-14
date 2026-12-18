# 长冬 0.1.1  ·  The Endless Winter

0.1.1 本地交付产物为 `output/长冬-0.1.1-macOS.zip`（内含 `长冬-0.1.1.app`）与 `output/长冬-0.1.1-Windows-x64.zip`（内含 `长冬-0.1.1.exe` 与 `长冬-0.1.1.pck`）；同时在 `output/长冬-0.1.1.app` 保留本机已签名应用。在工程根目录运行 `zsh tools/build.command` 可重新导出、签名并生成两个压缩包。

![长冬 0.0.9 主菜单](docs/screenshots/main-menu.png)
![长冬 0.0.9 战斗](docs/screenshots/combat.png)

从醒点沿右边雪路走进雪橇场。清完全部波次后霜藤向道路两侧退开，用移动键沿通道进入下一房。有些支路通往奖励房或精英挑战，奖励房靠近宝箱按 **E** 领取一项升级。叙事房可以停下来调查。篝火首次使用回复生命并存档。

| 操作 | 键盘 / 鼠标 | 手柄 |
|---|---|---|
| 移动 | WASD 或方向键 | 左摇杆或十字键 |
| 瞄准 | 鼠标指向，纯键盘沿移动方向辅助瞄准 | 右摇杆 |
| 攻击 | J 或左键，逐段点按 | X |
| 投掷 | L 或右键 | RT |
| 闪避 | 空格 | B |
| 就地进食 | K | Y |
| 调查、领奖、保存 | E | A |
| 暂停与设置 | Esc | Start |

挥斧全程可按基础速度移动。闪避可以随时打断挥斧；闪避位移结束后没有僵直与独立冷却，同一物理更新即可移动或响应下一次闪避，收尾短窗内可预输入下一次闪避、攻击或投掷。设置里可开启「按住连续挥斧」、减弱动态、高对比预警、大号字幕和键盘重绑。飞斧在外时可走位和闪避，移动能改变回程路径。左下方以小斧与冲刺图标及细条显示投掷冷却与冲刺状态。真实倒下或体温耗尽会立即播放 12.45 秒《死亡画面》视频（4:3 完整居中，静帧铺底，约 8.30 秒起在右侧淡入暗红「死亡」与重试/存档/返回主菜单按钮，播完保持末帧与菜单，不可跳过）；在菜单出现后选「重试本房」可恢复入场状态。

局内右下角的「开发者模式」以开关形式提供无限血量和无限伤害两项设置；暂停菜单中同样可以进入。主菜单不显示开发者入口。无限血量保护生命值，体温照常结算。

应用使用本机临时签名。篝火记录在 `~/Library/Application Support/EndlessWinter/`。0.1.1 沿用 `rooms.sav` 和 `rooms.prev`（v4 快照）。

使用 Godot 4.7.2 打开 [工程](game/project.godot) 按 F5。F6 试斧场仅供旧动作参考。参见 [改进方案](docs/长冬玩法改进方案.md)、[实现规格](SPEC.md)、[交接记录](docs/HANDOFF.md)。每轮开发先备份当前版本到 `pack/<版本>/`，完成后运行 `zsh tools/build.command`，使用 Godot macOS 与 Windows 导出模板生成应用、可执行文件与两个压缩包。各版备份存放在 `pack/<版本>/`。

<details>
<summary>0.03 历史说明与原操作表</summary>

# 长冬 0.03  ·  The Endless Winter

**接手开发先读 [角色试斧场交接](HANDOFF.md)。** 当前迭代在 `game/feel/arena.tscn`，用 F6 试玩。F5 启动原版剧情。下方发行包链接对应本地构建目录，仓库提供源码。

一个女孩沿着白桦林里的车辙往东走。雪地上只有她一人的脚印，木屋的烟囱却还冒着烟。

历史发行包 `dist/长冬-0.03.app`、`dist/长冬-0.03-macOS.zip`、`dist/长冬-0.03-Windows-x64.zip`（本地历史构建，不入库）　[Godot 工程](game/project.godot)

![游戏主菜单](docs/preview/title.png)

## 开始

- macOS 版适用于 Apple Silicon 与 Intel，可在 Finder 双击应用。应用使用本机临时签名。
- Windows x64 版解压后运行 `长冬-0.03.exe`，同目录保留 `长冬-0.03.pck`。两版均可离线运行。

雪林、村庄和门前延续同一张地图。第一章路段缩短，过界后即可看见村口院门。靠近路牌、信箱、水泵等物件按交互键可查看内容，说明会以浮动标注固定显示在物件上方，查看时仍可继续移动；剧情字幕可边走边读。

| 操作 | 键盘 / 鼠标 | 手柄 |
|---|---|---|
| 移动、选择 | WASD、方向键 | 左摇杆、十字键 |
| 挥动 | J 或鼠标左键，按住蓄力，松开出手 | X |
| 闪避 | 空格 | B |
| 食用 | K | Y |
| 交互 | E | A |
| 确认、收起 | 回车、点击 | A |
| 暂停、返回 | Esc | Start、菜单中 B |

按靠近对象时显示的按键读牌、调查或在火边保存。击杀掉落的肉块留在原地，靠近后按进食键当场食用，不收入背包。设置可重绑键盘，调整音乐、音效和显示，开启两次按键蓄力、大号字幕、环境字幕、减弱动态或高对比预警。两次按键蓄力模式下第二次按键出手。战斗中用移动方向瞄准。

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

</details>
