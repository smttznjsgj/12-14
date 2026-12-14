# 《长冬》角色手感试斧场

双击项目根目录的 [Play-Player.cmd](../Play-Player.cmd)。启动器优先使用 `GODOT` 环境变量，其次找本机 Downloads 里的 Godot 4.6.3 或 PATH 中的 `godot.exe`。在 Godot 编辑器中打开 [arena.tscn](../game/feel/arena.tscn) 并按 F6，可单独运行测试场。

| 操作 | 键鼠 | 手柄 |
| --- | --- | --- |
| 移动 | WASD / 方向键 | 左摇杆 / 十字键 |
| 奔跑 | 移动时按住 Shift | 移动时按住 RB |
| 出斧 | J / 鼠标左键 | X |
| 试受击 | H | |
| 重置 | R | |
| 判定扇形 | F1 | |

角色使用左右两种侧身，默认面向右。水平和斜向移动按左右输入转身，纯上下移动和站定时保持最近的侧身。移动与出斧仍支持八个方向，试斧场底部单独显示面向和出斧方向。行走 90 px/s，奔跑 152 px/s，两套移动动画均为 4 FPS。停住或顶墙时停止迈步。可在 [Player 场景](../game/feel/player.tscn) 的 Inspector 调整速度、加速和刹车。

点按进入首斧约 133 ms 的前摇，斧从起手到收招期间锁向。第一斧后摇约 0.32–0.35 秒，第三斧约 0.50–0.53 秒。命中停顿单独计算。每段可以提前排队一斧，等完整后摇结束再起下一段并读取新方向。整套连招使用起手时的待机、行走或奔跑版本。斧刃判定延伸至 83–105 px，跑斧仍会带出短前冲。按 H 模拟一次受击，触发轻微后退并中断当前连招。

木靶和铁靶有不同的颜色和命中音。石墙挡住跨墙命中，斧刃接触石墙有碎屑和硬质碰撞声。

## 资产

[行走与奔跑](../game/art/player_feel/side_motion.png) 和 [挥斧](../game/art/player_feel/side_action.png) 均为 4 列 × 6 行，前三行向左，后三行向右。移动图按待机与受击、行走、奔跑排列，挥斧图按横挥、跑斧、重劈排列。[切片工具](../tools/build_player_frames.gd) 采用整帧镜像，每格 360 × 208，共用脚点 (180, 160)。[SpriteFrames](../game/art/player_feel/player_frames.tres) 含 6 个移动、18 个攻击和 2 个受击动画。

使用内置 ImageGen 生成。[原图与提示词](PROMPTS.md#试斧场双侧身)

## 音效

山风、脚步和打击音来自桌面快捷方式指向的 `D:\游戏音效包` 及其二级快捷方式指向的 `D:\游戏音效包，非常巨大`。受击声取自用户指定的 `UndertaleAssets/Sounds`。运行时加载 [项目音效目录](../game/audio/player_feel/)，30 秒山风转为立体声 Ogg 并循环。

| 用途 | 原样本 |
| --- | --- |
| 行走与奔跑脚步 | `FootstepsMovements_Snow_Walk_Crisp_Light_Volume_1_1_1/2`、`FootstepsMovements_Snow_Walk_Crisp_Heavy_Volume_1_3_1/2` |
| 山风 | `NaturalSoundscapes_LightWind_FaintBreeze_MountainPeak_Looping_Volume_1_6_2` |
| 斧头破空 | Fist & Fury 的 `Axe_Attack_Swing_w_Short_Resonance_Large_002/004` 与 `Long_Resonance_Large_003` |
| 木、铁、石 | `Impacts_MassiveWood_AxeOnTrunk_Volume_1_3_2`、`Impacts_LightMetal_Clinking_Volume_1_1_3`、`SWORD_Hit_Concrete_Single_Tap_004` |
| 主角受击 | `snd_hurt1.wav` |

## 验证

在 Windows Godot 4.6.3 检查左右走跑的完整循环、换向、上下移动的面向和瞄准、急停、顶墙、受击中断与三套三连。[侧身实机放大预览（无声）](preview/player-side.mp4)
