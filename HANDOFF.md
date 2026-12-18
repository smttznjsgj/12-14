# 《长冬》0.0.7 接手入口

当前开发与游玩入口为 [Godot 工程](game/project.godot) 的 F5 主场景。操作见 [README](README.md)，规则见 [SPEC](SPEC.md)，构建记录见 [交接](docs/HANDOFF.md)。下文只记录原独立试斧场。

---

# 《长冬》开发交接 · 2026-12-14

当前优先级是把双侧身角色的移动和三连斧手感调好。新版 Player 在独立试斧场中运行。剧情版 0.03 仍使用原有角色和战斗逻辑，关卡、敌人、路牌与整套场景美术等后续再讨论。

## 克隆后第一次运行

1. 使用 Windows Godot 4.6.3 stable 标准版打开 [game/project.godot](game/project.godot)，等纹理、字体和音频导入完成。早期 macOS 构建记录使用 4.7.2。
2. 打开 [arena.tscn](game/feel/arena.tscn) 按 F6。Windows 也可设置环境变量 `GODOT` 为引擎 exe 的完整路径，再双击 [Play-Player.cmd](Play-Player.cmd)。F5 进入原剧情主菜单，测试角色用 F6 即可。
3. 用 WASD 或方向键走，按住 Shift 跑，J 或左键点按三次接斧。H 模拟受击，F1 查看判定，R 重置。手柄对应左摇杆或十字键、RB、X。可对照 [实机无声录屏](docs/preview/player-side.mp4)。

## 当前设计与改动入口

- [player.gd](game/feel/player.gd) 用 CharacterBody2D 处理移动与碰撞。走速 90、跑速 152 px/s，走跑各 4 帧，4 FPS。八向等速移动和瞄准，画面只保留左右侧身。纯上下移动延续最近侧身，底栏分别显示面向和出斧方向。
- 按下即起手，按起手时的待机、走或跑选定整套连招。每段可以预存下一次输入，后摇结束读取新方向。COMBOS 各列为前摇步数、有效步数、总步数、距离、半角、伤害、前冲速度，按 60 Hz 物理步计算。命中停顿另计。攻击帧由物理步驱动，改 SpriteFrames 播放速度只影响移动节奏。
- [arena.gd](game/feel/arena.gd) 放置木靶、铁靶与石墙。[dummy.gd](game/feel/dummy.gd) 响应命中，[arena_fx.gd](game/feel/arena_fx.gd) 绘制挥击、伤害与调试扇形。当前受击由 H 触发。进剧情前要接入敌人伤害、遮挡、镜头、场景比例和存档流程。原版入口见 [SPEC](SPEC.md)。
- 最新 [角色原画](source/player_feel/side/) 为完整侧身帧，左右整帧镜像。此前分层拼腿方案已撤回。旧四向图仅供历史参考。换图先校正 [切片工具](tools/build_player_frames.gd) 中的逐帧支点。从仓库根运行 `godot --headless --path game --script ../tools/build_player_frames.gd`，再用编辑器重新导入。该工具会覆盖生成的图集和动画资源。
- 受击使用用户提供的 `snd_hurt1.wav`，环境声为 30 秒循环山风。音源和参数见 [角色说明](docs/PLAYER_FEEL.md)。旧版交接见 [docs/HANDOFF.md](docs/HANDOFF.md)。缓存、发行包、临时验证脚本均在仓库之外。

## 复查顺序

本机已用键鼠模拟输入检查左右完整走跑循环、上下移动保留侧身、急停、顶墙停步、三种起手、命中去重、隔墙拦截和受击打断。另用 Godot 放大画面检查握柄手、靴子与脚底基线。实体手柄与完整剧情通关待验证。

下一轮先收集玩家对步频、跑动重心和第三斧后摇的反馈。建议在左侧空地往返走跑，再绕木靶变向接三斧，最后贴墙试打铁靶。检查斜向与上下攻击时，留意侧身挥击图与实际扇形方向的差异。
