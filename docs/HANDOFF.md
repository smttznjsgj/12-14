# 《长冬》0.1.1 交接

## 本轮改动与依据

按用户明确要求进入 **0.1.1** 系列开发。开发前已将 0.0.10 工程与签名应用（`output/长冬-0.0.10.app`）完整归档至 `pack/0.0.10/`，再一次性将工程版本设为 `0.1.1`；旧 0.0.10 备份与历史 pack 目录均保留。本轮只做代码、静态检查、导出签名与压缩包核对，未启动游戏、未做冒烟/截图回归/测试脚本，未提交/推送。

- **开始页**（`game/src/main.gd`）：删除英文副标题 `THE ENDLESS WINTER`，只保留 `ui_calligraphy` 中文书法「长冬」；`draw_title_sign()` 改为在路牌内框用 `HORIZONTAL_ALIGNMENT_CENTER` 按整框宽度水平居中，并用 `ascent/descent` 公式垂直居中，四个按钮文字上下左右均居中；保留原倾斜、按压和命中逻辑。
- **设置页**（`game/src/menus.gd`）：`menu_panel_rect()` 为 `settings` 单独设置窄纸面：宽度 `clamp(maxw+170, 520, 680)`（实际 520），行高 38、行距 9，`item_rect()` 按钮宽 420 居中并留出间距；11 行内容与底部留白居中排布。`keys` 键盘设置页仍用原宽布局分支。
- **开发者模式开关**（`game/src/menus.gd`、`game/src/main.gd`）：`MENU_TITLES`、`rebuild_menu()`、`choose()`、`menu_panel_rect()`、`item_rect()`、`menu_art()` 移除全部 `mapping`/键位映射入口与 `mapping_table()`；开发者菜单仅保留 `dev_health`、`dev_damage` 两项加返回导航。新 `draw_developer_switch()` 以纸面槽轨 + 滑块开关绘制，开/关滑块位置与暖色状态文字区分；整行即绘制/点击矩形，支持点击、确认键、左右方向键与手柄切换。
- **倒置房间修正**（`game/src/world.gd`、`game/src/main.gd`、`game/src/hud.gd`）：`C3.01`/`C3.X` 的 `world_invert` 仅用于地景、建筑、怪物、物品、飞斧、掉落、特效、通道栅栏/藤蔓等世界元素；`draw_hero()`、`draw_action()` 恢复正向，使主角及所有人物类角色正立；`draw_world_bar()` 与 `ui_marker("ui_search")` 恢复/保持正向；`main.gd` 的文字、图片、九宫格、进度条、读牌插图/文字、对白、菜单全部恢复正常正向（`draw_ui_region` 不再翻转）。仅 `hud.gd` 左上状态卡片与 `main.gd` 的 `room_hud()` 右上房间名牌卡片各自整卡垂直翻倒（含卡内图标与文字），click/hit 矩形不变；邻房预览仍按目标房状态应用倒置。
- **版本与双端打包**（`game/project.godot`、`game/export_presets.cfg`、`tools/build.command`）：版本 `0.1.1`；新增 Windows Desktop x86_64 导出预设（`binary_format/embed_pck=false`，生成同名 exe+pck）。`build.command` 接受 0.0.x/0.1.x 系列，保留 0.0.10 发布校验与 pack 归档流程；默认构建完成 `--import`/`--check-only`/macOS 导出/签名校验/Windows 导出后，使用内嵌 Python `zipfile`（UTF-8 文件名标志、保留权限与符号链接、不写 `__MACOSX`/`.DS_Store`）生成 `output/长冬-0.1.1-macOS.zip`（根为 `长冬-0.1.1.app`）与 `output/长冬-0.1.1-Windows-x64.zip`（根为 `长冬-0.1.1-Windows-x64/`，含 exe 与 pck）。

## 静态验收与构建

- `zsh tools/build.command` 成功：`docs/static.log`、`docs/import.log`、`docs/export-macOS.log`、`docs/export-Windows.log` 无 `SCRIPT ERROR`/`ERROR`。
- `output/长冬-0.1.1.app` 的 `CFBundleShortVersionString=0.1.1`，`codesign --verify --deep --strict` 通过；Mac 与 Windows 压缩包均通过 `unzip -tq` 校验；解压 Windows 包确认 `.exe` 为 PE32+ x86-64 GUI 程序及同名 `.pck`（约 77 MB）。
- `pack/0.0.10/` 保留 0.0.10 源码快照与签名应用，版本仍为 0.0.10。
- 未执行：游戏启动（含 headless 游戏进程）、冒烟、截图回归、测试脚本、提交/标签/推送。

## 剩余风险

- 按用户要求未实机运行，1.1 开始页居中文案、窄设置页、开发者开关外观与倒置房间的观感需用户实机确认；Windows 包由同版本 Godot 4.7.2 Windows x64 模板导出，未在 Windows 实机启动。
- 倒置房间仅左上状态卡与右上房间名牌翻倒，其余文字/人物正向；如后续新增倒置房间，需在 `base.gd` 的 `INVERTED_LEVELS` 中登记。
- `hud_card.gd`/`hud_card.gd.uid` 为 0.0.10 起新增源码文件，未纳入任何提交；本轮未执行 Git 提交、标签或推送。

---

# 《长冬》0.0.10 交接

## 本轮改动与依据

本轮按用户 0.0.10 迭代指令完成全部实现与本地 macOS 打包；先行执行 `zsh tools/build.command --next` 将 0.0.9 工程与签名应用归档至 `pack/0.0.9/`，版本仅升一次至 `0.0.10`。按要求本轮未启动游戏、未做冒烟/截图回归/测试脚本，仅做编辑器资源导入、纯语法检查、静态核对与导出签名检查。

- **暂停界面**（`game/src/menus.gd`、`game/src/main.gd`）：暂停纸面由 780 收至 592×380，水平垂直居中；五个原选项按钮改为 320×50、行距 6，沿用 `ui_panel`/`ui_btn_*` 贴图与标题牌；`item_rect()` 同时驱动绘制与点击命中，`menu_item_hit` 与鼠标悬停一致。设置与键盘设置页仍走原自适应宽度分支（820–980/940 等）未改。
- **提示清理**（`game/src/main.gd`、`game/src/journey.gd`、`game/src/menus.gd`）：删除暂停底部、雪橇场入场与井院入场（`C2.01`「横移躲开冰刺，投斧截击雪鸦」）战斗操作提示；左下常驻动作名删除，仅保留 30×30 小斧图标与 96×16 细冷却条，闪避不再有冷却条；键位页与键位映射功能名改为「攻击」「投掷」「闪避」。主菜单选择/确认提示删除，`developer_button_visible()` 不再包含 title，`DEV_BUTTON` 热区仅在局内/开发者页生效；局内按钮与暂停菜单开发者入口保留。
- **闪避与奖励**（`game/src/combat.gd`、`game/src/base.gd`、`game/src/journey.gd`、`game/src/atlas.gd`）：`DUR.roll=12` 与位移同界，去掉僵直与 `dodge_cd`/`roll_cooldown()`；同一步恢复移动或响应新闪避；收尾 3 步（`ROLL_BUFFER_STEPS`）内新按下可缓存新闪避、攻击或投掷（新闪避优先，攻击/投掷仍遵守 `axe.is_empty()` 与 `cast_cd` 就绪条件），按住不连发，转场/死亡/受击经 `reset_action()` 清缓冲。`roll_speed()` 保留 4.0/5.5；基础无敌步龄 [2,10]，`roll_immune_start()`/`roll_immune_end()` 让轻履把起点提前到 1、C4.X 把终点延长到 11，同时拥有为 [1,11]，age 0 仍可受击。`UPGRADES` 与 C4.X 文案分别为「闪避起手更早进入无敌」「闪避收尾阶段无敌更久」（质性描述，无像素/数值）。
- **接回冷却**（`game/src/combat.gd`）：`throw_cooldown()` 基础 72→60 步（1.0 秒），快手仍 48 步；飞行与回程逻辑未改。
- **左上 HUD**（`game/src/hud.gd`、`game/src/hud_card.gd`）：左上生命/寒冷/肉卡片改在透明 `SubViewport`（2× 超采样）中先由 `hud_card.gd` 内部合成完整不透明卡片，再由 `hud.gd` 用 `STATUS_SCALE=0.90`、`STATUS_ALPHA=0.90` 一次性缩放叠加，作为独立透明整体避免纸面/图标/文字/进度条重叠处逐层 0.9 叠加后接近不透明；首领条仍在 `hud.gd` 单独以原尺寸原 alpha 绘制，敌人血条与右上房间牌不受影响。
- **逐房外围布景**（`game/src/world.gd`、`game/src/atlas.gd`）：重写 `ROOM_SCENERY`，移除旧 `scenery` 点，20 房各自配置主题外围布景与专用绘制：醒点疏桦+逆行脚印、雪沟侧坡积雪、雪橇场低雪橇+局部滑痕、林缘四周簇生林带、无人车站站台沿/轨道+带钟站房、井院水井+低围栏、钟亭独立亭钟、雪橇工坊工棚+雪橇、旧巷错落屋檐、倒屋倒置剪影、拾遗小屋蓝窗檐廊、镜院对称门亭+呼应小景、倒悬庭院悬挂亭檐、柴棚+成组木垛、冷炉烟囱+冷霜晕、炉边藏室暖暗炉墙+炉子、熄灯后的家暗窗+门廊、记忆回廊断续窗影、暖窗唯一暖光、永眠者仅上沿淡林影。醒点/雪橇场/林缘树木重新按四边错落簇生排布，取消底部规则树列；`draw_passage` 为每条连接通道两侧用 `arch_fence` 拼出围栏路缘；竖直通道藤蔓保持正放。旧切片仅复用 `birchland12`、`settlement4/6`、`village5`；未改碰撞数值、未加载玻璃砖、未引入假宝箱/假斧头；邻房预览共用同一 `courtyard_scenery` 与奖励箱状态绘制。
- **补充战斗与界面调整（同轮 0.0.10）**：`combat.gd` 的白桦寄生者 `tree_ai()` 在非预警/非休息阶段以 36 px/s 缓慢 `approach()` 接近玩家；`world.gd` 的 `warning_band()` 改为 `halo`+`fx_arrow`+`fx_glow`+`fx_claw`+`fx_warn` 特效组合，移除矩形多边形与描边线；`base.gd` 体温消耗 `HEAT_DRAIN/HEAT_DRAIN_HUNGRY` 8/11→9/12（32.4/43.2 每分钟）；`main.gd` 左下恢复冲刺指示（`fx_arrow` 图标+96×16 细条，冲刺中按剩余位移进度显示）。`C3.01` 与 `C3.X` 通过 `level_inverted()`/`ui_inverted()`/`world_invert` 整房垂直翻倒：`sprite_texture`、`draw_hero`、`draw_action`、`draw_centered`、`draw_world_bar`、`draw_sole`、栅栏/藤蔓/通道与 `hud.gd`、`main.gd` 的 UI 绘制（文字、图片、九宫格、进度条、读牌插图、过场立绘）均在原位翻转，点击/碰撞几何不变；邻房预览与入口通道按各自房间状态切换。
- **两箱选一**（`game/src/journey.gd`、`game/src/world.gd`）：新增 `reward_state()` 返回 available/chosen/gone；选中后仅选中箱保留打开图，未选箱 `draw_spot` 直接返回，不绘制图/光/星标/搜索，焦点、点击、说明卡、重进/旧存档与邻房预览一致隐藏；旧存档以 `state.facts["reward:"+room]` 与 `state.gifts` 兼容判断，存档结构未改。
- **篝火保存**（`game/src/journey.gd`、`game/src/world.gd`）：`draw_spot` 篝火分支原先 `state.fires.has(k)` 后持续绘制的 `draw_arc(...)` 硬圈已删除；保存成功不使用 `phase` 类环形火花，`phase` 环形分支仅保留给 `combat.gd` 首领阶段切换。`checkpoint()` 仅在 `Archive.write_file(snap)` 真正成功后按真实篝火点触发 `effect(fire_pos,"save_glow",48)`；`surroundings()` 的 `save_glow` 分支只画柔暖扩散淡出的 `halo`/`fx_glow`（不调用 `draw_fx_ring`），`prefs.calm` 时扩散范围 ×0.58；其他战斗/预警环、存档流程与 `rooms.sav`/`rooms.prev` v4 保留。

## 静态验收与构建

- 脚本解析：`zsh tools/build.command` 内逐脚本 `--check-only` 通过，`docs/static.log`、`docs/import.log`、`docs/export-macOS.log` 无 `SCRIPT ERROR`/`ERROR`。
- 布景静态核对：按房间表/通道/出生点/交互点/HUD 区域核对所有 `ROOM_SCENERY` 条目，未发现会被 `near_opening`/`scenery_near_spawn` 过滤的条目，未发现与出生、HUD、交互点、通道明显重叠；邻房预览与当前房共用绘制。
- 导出与签名：`output/长冬-0.0.10.app`，`CFBundleShortVersionString=0.0.10`，`codesign --verify --deep --strict` 通过；`pack/0.0.9/` 保留 0.0.9 源码与签名应用。
- 未执行：游戏启动（含 headless 游戏进程）、冒烟、截图回归、测试脚本、提交/标签/推送，均按本轮指令跳过。

## 剩余风险

- 按用户要求未运行游戏，暂停面板视觉比例、各房布景实际观感与文字溢出需由用户实机确认；旧分片与新建筑画风混用已在主题上区分，若需统一可后续替换为同风格重绘。
- 轻履与 C4.X 分别调整闪避无敌起点与终点：单独轻履为 [1,10]、单独 C4.X 为 [2,11]、同时拥有为 [1,11]，age 0 始终可受击，两项均有效且不封顶抵消。
- 布景代码中使用代码绘制的站台/轨道、檐廊、炉墙与窗影为静态几何与现有贴图组合，未做运行时抗锯齿/遮挡实测。

---

# 《长冬》0.0.9 交接

## 第六批 · 死亡画面与新主菜单（同轮 0.0.9）

- **死亡视频**：`journey.gd` 在 `state.hp==0 or state.heat==0` 的真实死亡分支直接调用 `begin_death()`（不再走旧的 50 帧黑屏过场）；`mode="dead"`、清空阅读/动作/目标并冻结玩法，立即 `VideoStreamPlayer.play()` 播放 `game/art/death.ogv`。视频控制区固定 960×720 居中（16:9 完整 4:3，无拉伸/无黑边/不裁脸），底下 `render_world` 绘制 `ui_death_backdrop.png`（原静帧完整居中+模糊侧边铺底），`overlay` 绘制暗红 `ui_death_ink.png` 与纸风按钮。`menus.gd` 每物理步 `update_death_video` 读取 `get_stream_position()`，达到 12.45s 的 2/3（8.30s）才建立 `dead` 菜单并 0.45s 淡入；此前 `_input` 对所有输入直接拦截、HUD/菜单/开发者入口全部不绘制，不可跳过、无穿透；视频播完由 `finished` 信号/`death_max_pos` 识别并保持 `ui_death_end.png` 末帧与菜单。切走（重试/存档/回主菜单）在 `enter()`/`back_to_title()`/`close_game()` 调 `stop_death_video()` 停止隐藏并从 0 清理，重死重置重播。无流或异常停播时 `death_fallback` 使用静帧铺底与同长计时（8.30s 菜单、12.45s 结束）。剧情 `good`、零杀 C1.S 的 `fall`→R1 `wake` 不触发。源 MP4 12.45s、1030×772、17.43fps、AAC 2kb/s 近静音（-91dB），经临时 PyPI `imageio-ffmpeg` 转 OGV/Theora q7 + Vorbis q5（保留原时长/帧率与音轨）。
- **主菜单**：`source/winter09/接入说明.md` 中原首版 `title` 方案（`title.png` 暗林背景、左侧菜单文字与纸框标题）已由第二批 `birch_title.png` 新主菜单替代（`title.png`/`ui_title.png` 仅保留给结局画面）；`ui_birch_title.png` 采用 `birch_title.png` 1672×941 16:9 底板；`ui_calligraphy.png`（由透明字标 `title_ink.png` 裁外透明留白并等比缩放，核对为「长冬」）与 `ui_death_ink.png`（由 `death_ink.png` 同法接入，核对为「死亡」）均保留笔锋、按纹理宽高比等比绘制，已无临时字体图；主标题居右上方，细小深棕英文副标题；四按钮改用 `sign_buttons.png` 切出的三行路牌（常态/血色选中/浓血按下），右侧纵向错落并轻倾（`TITLE_RECTS`/`TITLE_TILTS`），使用旋转命中函数 `menu_item_hit()` 与绘制严格同步；版本号、提示与 `DEV_BUTTON` 位置/命中不变。标题点击/键盘确认/手柄 A 均先进入 0.15s 按下态（`press_active/press_time/press_item`），期间忽略所有输入并阻止连点，结束经 `execute_title_choice()` 只执行一次。二级菜单继续使用第四批纸板/金色选中/灰褐禁用样式。样例 `主页面.png`、`主页面选中.png` 未贴入。
- **拾肉提示**：`main.gd` 的 `prompt_geometry` 为 `mode=="meat"` 加入 `face_box` 避让，优先移到头顶上方，不足则侧移，并保持屏幕与 HUD 内；点击重排后的提示仍只触发进食。
- **截图与日志证据（游戏/.review/second/）**：最终主菜单/战斗截图 `final-main-menu.png`、`final-combat.png`（README 顶部同步引用 `docs/screenshots/main-menu.png`、`docs/screenshots/combat.png`）；`title-01-initial.png`、`title-02-hover-settings.png`、`title-03-pressed-settings.png`、`title-04-settings-opened.png`、`title-05-with-save.png`、`prompt-01-meat-face-clear.png`、`combat-01-locked.png`；死亡视频链路 `death-01-start-0s.png`、`death-02-before-2of3.png`、`death-03-85s-menu-fade.png`、`death-04-menu-full.png`、`death-05-end-lastframe.png`、`death-06-retry.png`、`death-07-second-death-start.png`、`death-08-second-menu.png`、`death-09-title-return.png`、`death-10-fallback-still.png`；逐点进度与实测见 `summary.md`、`death-playback.log`、`title-and-input.log`、`press-timing.log`（实测约 139ms 执行，0.15s/9 物理步）、`video-info.txt`、`test-results.txt`、`build-check.txt`。
- **验证**：隔离 HOME 下 `b6_verify` 44 PASS、更新后 UI/菜单/输入 45 PASS、锁交互/布景回归 78 PASS、第五批资产/存档/时序回归 21 PASS，全部 0 FAIL；20 房与邻房冒烟渲染 62 张 0 脚本错误；实测 GUI 视频进度：0.21s 播放中、7.71s 菜单隐藏（7.87s 注入 Enter/Esc/点击仍被拦截）、8.50s 进度 0.682 开始淡入（alpha 0.44）、12.77s 播完保持末帧菜单（最高播放位置 12.40s，完成后流位置归 0）、重试恢复 73 血/63856 体温返回 C1.01、再死从 0 重播、返回主菜单后停止并隐藏；静帧容错独立通过。
- **构建与发布状态**：收到用户最终发布指令后，保持同轮 0.0.9 再次通过 `zsh tools/build.command` 重建与检查 `output/长冬-0.0.9.app`（未升版、未重新 --next；`output/`、`pack/`、缓存与临时文件按 `.gitignore` 不入库）；`docs/static.log`/`import.log`/`export-macOS.log` 0 错误，版本 plist 0.0.9，`codesign --verify --deep --strict` 通过；导出 PCK 76.9 MB，逐字节包含原始 `death.ogv`（OggS/Theora/Vorbis、4,348,608 字节）与最新字标/主菜单资源；导出 App 隔离 HOME 无头与真实窗口启动均正常、用户目录隔离生效（详见 `游戏/.review/second/build-check.txt`）。已提交本轮工程、文档、实际运行资源与 `source/winter09/` 相关美术及提示词并推送 `origin main`，未创建 Release；原始 4:3 草稿 `birch_study.png`、重复备份 `birch_wide.png`、无对应出图的 `calligraphy.md` 不纳入提交推送；原稿未改。

## 改动与依据

- **第三批 · 交互封锁与布景**：新增统一 `interaction_locked()`（首波/波间/精英/首领/过场；无战斗房与现实正常），锁定清空目标/阅读浮层并隐藏星标/提示/奖励标签，阻止键鼠手柄所有场景交互但保留攻击/闪避/投斧/暂停/设置/开发者；清场立即恢复。新增清场后点击物件/星标/提示条等价 E、点击肉块/提示等价进食键，仅当前焦点且通过距离/遮挡校验，远处或被遮挡点击只消费不触发攻击。停用 ice1/ice2 加载与绘制；按房间 ID 重排布景并删除满圈/下沿排，每关 ≤3 类小地物，C1.00 按坐标盒留白，C5.B 留空，C5.03 孤屋，通道/出入口/出生点清空。
- **第四批 · UI 与按钮**：`panel/controls/note/title/visions` 及图标全部换新；主菜单左暗林标题牌 + 四按钮保留右侧新主角；所有二级页居中纸板 + 上沿小标题牌、金色选中、灰褐禁用，按项数与文字量自适应并统一 `item_rect()` 绘制/命中；重写 HUD 为贴图绘制（取消深绿面板与旧 hud.tscn 节点），心/温度/肉与空框动态裁切，敌人/精英/首领血条和冷却条同风格；文字避开弹窗右侧角标与便签胶带，E 键帽只在实际绑定 E 时出现，其余显示键名/手柄；移除旧 brass/wintermarks/interface 的 UI 引用；修正 C2.G 奖励说明、C5.03 出口标签、C1.S 醒点下沿留白。
- **第五批 · 全量美术替换**：`enemies/effects/actions/items/architecture/room/dawn/logs` 按 `接入说明.md` 切片接入；`draw_foe` 以 AI 阶段映射四行动作，攻击/受击/预警/危险圈替换为新 effects（保留精确范围与高对比）；玩家与首领使用 actions 的九态（原画继续负责各向行走/待机），首领与双影异色；全图使用新物品/建筑/室内/雪原/荆棘/木堆/脚迹；旧图集不再加载，旧文件与历史备份保留。战斗时序、伤害、波次、存档 v4 结构未改。

## 动作截图证据（游戏/.review/final/）

- 玩家：`42-act-windup.png`（前摇）、`43-act-slash.png`（劈斩）、`44-act-slam.png`（砸地）、`45-act-recovery.png`（收势）、`46-act-release.png`（投斧脱手）、`47-act-dash.png`（冲刺）、`48-act-hurt.png`（受击）、`49-act-eat.png`（进食）、`50-act-kneel.png`（跪倒）、`51-act-sleep-spot.png`（蜷睡）。
- 首领/双影：`38-boss-heavy-warn.png`、`39-boss-cast-release.png`、`40-boss-heavy-active.png`、`41-boss-dash-shadows.png`。
- 敌人：`34-hound-attack.png`、`35-alpha-hound-attack.png`、`36-crow-ice-attack.png`、`37-tree-roots-attack.png`；战斗锁定与新霜棘：`33-combat-locked.png`。
- 界面/流程：`01-title.png`、`02-pause.png`、`03-settings.png`、`04-keys.png`、`06-mapping.png`、`hud-0-50-100.png`、`12-c100-wake.png`、`16-c2m-station.png`、`18-c202-clocktower.png`、`20-c2g-reward-claimed.png`、`22-c301-inverted.png`、`26-c401-logs.png`、`31-c503-warmhome.png`、`32-c5b-boss-room.png`、`52-r1-before-axe.png`、`54-r1-door-open.png`、`55-r2-dawn.png`、`56-note-sign.png`、`57-note-photo.png`、`58-cutscene-vision.png`、`59-ending.png`。

## 验证证据

- 隔离 HOME（`/tmp/cd_iso_uiv`、`/tmp/cd_iso_verify3`、`/tmp/cd_iso_finalv`）：UI/菜单/鼠标/键盘/手柄 44 项 PASS，锁交互/布景/奖励回归 78 项 PASS，第五批资产加载/映射/时序不变/R1→R2/存档 21 项 PASS；汇总见 `游戏/.review/final/test-results.txt`。
- 全房间隔离截图覆盖 20 个房间、邻房预览、战斗锁定、首领、奖励领取前后、九态动作、每类敌人攻击、R1/R2、便签/过场/结局，生成无脚本错误。
- 本地构建：`zsh tools/build.command` 生成 `output/长冬-0.0.9.app`；`docs/static.log`、`docs/import.log`、`docs/export-macOS.log` 无错误，签名校验通过；隔离用户目录启动通过。未推送、未提交，`source/winter09`、`美术资源`、`pack/0.0.7`、`pack/0.0.8`、`.review` 历史均保留。

## 剩余风险

- 切片由母版按格与可见轮廓自动裁切；个别动作帧脚点在极端特写下可能与画师手绘中心有 1–2 逻辑像素偏差，游戏速度下不可辨。
- 敌方 AI 仍沿用原时序与数值；新动作帧以阶段切换为主，未新增独立过渡动画。
- 新建筑与道具按房间主题选用，未新增房间或改动关卡碰撞；后续若调整房型布局只需更新 `ROOM_SCENERY/OBJECTS` 映射。
- `game/art/` 仍保留旧版资源文件作为历史备份，但运行时只加载新图集与画师/UI 运行资源。

---

# 《长冬》0.0.8 交接

## 改动与依据

- **第一批 · 伪交互装饰清理**：全局清查 `atlas.gd` 房间表与 `world.gd` 绘制入口。移除 `C3.01/C3.02` 固定点上的假宝箱（`chest` 与旧旅行箱描述）、`C4.01/C4.02` 柴堆上的斧头叠加与含斧旧贴图；所有旧可交互感掩体（箱、柴堆、井、钟、长椅、雪橇、推车、牛奶罐、坏水泵、树桩、冷炉）统一换成区域自然掩体 `snow_logs / snow_rock / rock / stump1 / stump2`，**碰撞圆心与半径原样保留**；随机装饰池（`edges`）、通道边堆（`berms`）、C5.B 布景细节中的旧可调查物件全部替换为自然新地物；删除 `draw_spot` 的 `logs` 斧头叠加分支、烟雾组合分支与 `smoke/chest` 旧入口。保留：奖励宝箱（`reward`/`settlement14`、领取去重、已开启后变暗且不可再交互、音效/暖光/提示反馈）、路牌与篝火、全部调查/剧情点、R1 斧头/门/炉/窗及开门状态画面、战斗飞斧 `crow3` 与判定。
- **第二批 · 角色与场景**：按用户提供的画师原稿（`美术资源/`，原图未动）生成 16 张角色运行图与 23 张场景/UI 运行图；3 张示例不进入游戏。全游戏角色绘制（行走、站立、挥斧、投斧、闪避、进食、受击、死亡、剧情、R1/R2 现实、镜院倒影、睡眠身影、路口人、暖窗门前身影、首领与双影）改为只用新原画正/背/侧帧，按双脚中心锚定防抖。投斧离手、首领投斧离手、R1 未拿斧时使用局部去斧蒙版；R1 拿斧后与普通状态保留原画斧头，不重复绘制。场景新树混入旧树池，雪堆/雪树堆/石/雪石/双树桩/双草按章节区域融入边界与通道；地图背景改用新雪地纹理按章节调色；双冰面按章节铺边；奇怪牌子只用于真实路牌，篝火只用于真实火点。UI 素材已提取备用，排版未改。
- **设计差异**：`sleep` 没有专用睡姿原画，使用新正面帧旋转并缩小表现；去斧背面帧在 12 倍放大下可见局部补全痕迹，游戏内比例不可辨；旧 `girl/poses/player_feel` 资源仍留在磁盘，但主流程绘制与加载表不再引用；F6 试斧场仍保留旧动作参考。`C2.G/C3.G/C4.G` 与 `C4.M` 的建筑/炉子布景保留为房间地标，待下一批房间布景设计替换。
- **影响范围**：涉及 `game/src/atlas.gd`、`game/src/world.gd`、`game/project.godot`（0.0.8）、新增 39 张 `game/art/*.png` 及导入文件、文档。存档仍为 v4，房间/波次/敌人槽位/输入未改。已提交并推送至 GitHub（`main` 与标签 `0.0.8`）。

## 验证证据

- 静态检查：`docs/static.log` 与导出日志无脚本错误；`--import` 无错误。
- 隔离用户目录（`HOME=/tmp/...`）运行定向检查：26 项全部通过，覆盖 20 个房间掩体/碰撞块一一对应且无空气碰撞、无假宝箱/斧头/旧伪交互点、奖励宝箱领取与已开启状态、R1 拿斧/开门状态、S2 路牌与 F1 篝火真实交互、v4 存档写入/校验/恢复、全部房间进入与绘制无报错。
- 验收截图位于 [../../.review/](../../.review/)：`01-level1-initial.png`（隔离新档真实过完序章后的第一关初始画面）、`02-bottom-status.png`（下方状态/提示条）、`03`–`13` 覆盖 C3.01 假箱移除、C4.01 柴堆去斧、R1 未拿斧/拿斧开门、投斧离手不重复、镜院倒影、睡眠身影、暖窗身影、首领、路牌与篝火、区域地物；所有截图使用临时用户目录，未读写真实存档。
- 原图保护：`美术资源/`、`长冬/参考/`、`pack/0.0.7/` 与 `.review/before` 未改动。

## 剩余风险

- 本批冰面与区域地物位置为按章节的过渡排版，各房间最终布局、UI 排版等待下一批设计稿。
- 角色横向/纵向斜向移动使用主轴选帧（正/背或侧）；睡眠借旋转正面帧表现，若后续补充专用睡姿原画可直接替换。
- 未做完整通关或实机长时间试玩；仅验证了定向流程、全部房间绘制与隔离存档。

---

# 《长冬》0.0.7 交接

- 雪道使用俯视霜藤封路，清场后向两侧退开。阻挡时长和通道碰撞沿用原有逻辑。
- 角色使用同一套行走和站立帧。闪避、投斧、进食、受击与剧情演出共用这套立绘，保留独立的操作反馈。
- [0.0.7 应用](../output/长冬-0.0.7.app)使用带版本号的文件名。[0.0.6 备份](../pack/0.0.6)含源码与签名应用。
- 本机签名与图形启动检查通过，27 项定向检查通过。检查了霜藤封路、退开及闪避和进食的画面。在隔离副本验证了 0.0.7 备份后输出 0.0.8。

---

# 《长冬》0.0.6 交接

- 地图新增三向步行通道，战斗房清场后升闸。通道沿用同一片雪地，通过脚印、灯光和不规则积雪导向。房间边界以自然地物组成。
- 新增三处奖励房和两处叙事房。奖励每房二选一，叙事房可调查物件，也可沿路直接离开。右下角开放开发者菜单，支持无限血量、无限伤害和查看当前键位。
- 27 项定向检查通过，覆盖闸门阻挡、三向步行、零杀路线、奖励去重、叙事交互和开发者开关；另检查了图形界面。沿用 v4 篝火记录。
- [0.0.5 备份](../pack/0.0.5)含源码与应用。[0.0.6 应用](../pack/0.0.6/长冬-0.0.6.app)已归档。

---

# 《长冬》0.0.5 交接

- 本轮采用 0.0.x 版本号。以后每轮开发使用 `tools/build.command --next`，先备份当前版本，再递增末位。完成后构建本地 Mac 应用。版本系列由用户指定。
- 当前应用位于 [output/长冬.app](../output/长冬.app)。前一版位于 [pack/0.04.1](../pack/0.04.1)，含修改前的工程副本和从同一套源码重建并签名的 0.04.1 Mac 应用。
- 本轮修改了构建与交付流程，沿用上一版玩法和 v4 存档。0.0.5 已在本机图形模式启动并正常退出。隔离副本已验证从 0.0.5 备份、升到 0.0.6、用新应用替换 output 中的旧应用。

---

# 《长冬》0.04.1 交接

- 基础移速升到每秒 132 逻辑像素。挥斧各阶段保持全速移动，命中反馈由音效和特效提供。调整了连斩输入缓存及闪避取消窗口。
- 修复了同帧死亡与过门顺序、增援撞位和选点失败、冲锋和冰刺的碰撞与预警偏差、跳过演出时的结算等待，以及坏档内未知强化数据导致的界面错误。沿用 0.04 的 v4 存档格式。
- 33 项 Godot 定向检查通过，覆盖八向移动中的攻击、命中去重、普通与挑战房波次、重试、零杀出口、首领阶段和 v4 读取。本地记录位于 docs/regression-0.04.1.log。
- [macOS 应用](../dist/长冬-0.04.1.app)已导出并校验签名。[Windows 压缩包](../dist/长冬-0.04.1-Windows-x64.zip)已导出。本次验证以启动和具体回归项为范围。Windows 实机、平衡和完整通关留给试玩。

---

# 《长冬》0.04 交接 · 单屏战斗房

从 [macOS 应用](../dist/长冬-0.04.app) 或 [Windows 压缩包](../dist/长冬-0.04-Windows-x64.zip) 启动。Godot 4.7.2 按 F5 运行主游戏。F6 仍为旧试斧场。

- 根据 [改进方案](长冬玩法改进方案.md) 替换长地图和蓄力输入。房间、清场、可选精英门、三连斩、投斧、雪鸦、头犬、首领模仿、零杀入口与 v4 存档规则见 [规格](../SPEC.md)。新增按住连续挥斧选项，默认关闭。原始文档和参考目录未改动。
- 两个平台已导出。Windows 中文文件名用 UTF-8 ZIP，macOS 本地签名通过校验。构建摘要见 [0.04 SHA-256](release-0.04.sha256)。旧版程序、fire 存档与原版校验表独立保留。
- 按要求只检查能否启动。主工程脚本解析通过。macOS 应用以图形模式和静音驱动启动，通过系统正常退出，返回码 0，无脚本错误。直接按固定帧数终止引擎时，标题音乐及风声会报未释放，正常关闭未复现。Windows PCK 由本机同版 Godot 无窗口加载。日志保存在本地 docs/launch-0.04.log 和 docs/pack-0.04.log。
- 未进入关卡，未做冒烟、平衡、手柄、存读档、通关或 Windows 实机测试。战斗时长与难度是设计目标，等待试玩反馈。历史截图和以下记录仅适用于 0.03。

---

# 《长冬》0.03 交接

2026-12-14，Godot 4.7.2 stable。

## 运行包

- [macOS 应用](../dist/长冬-0.03.app) · [macOS ZIP](../dist/长冬-0.03-macOS.zip)。Apple Silicon 与 Intel，使用本机临时签名。
- [Windows x64 ZIP](../dist/长冬-0.03-Windows-x64.zip)。解压后启动长冬-0.03.exe，资源包与应用留在同一目录。
- [双平台构建脚本](../tools/build.command) 从项目配置读取游戏名与版本号。

## 2026-12-16 调整

- 体温每步消耗由 5/7 调到 8/11（约每分钟 28.8 / 39.6 个百分点），饥饿阶段与火点规则不变。
- 肉块留在击杀地点，不再自动拾取；靠近 46 像素按进食键原地食用，第 24 步提交并整堆入口，每块 +25000，按原击杀槽位写入 `picked`。存档结构保持 v3，旧存档背包中的肉仍可食用。首次进食提示改在开始原地进食时出现。
- 所有按 E 的路牌、调查与剧情物件说明改为锚定在物件上方的浮动标注，随镜头跟随，再次按 E、离开该物件或进入剧情收起；查看期间不再冻结模拟、音乐和剧情计时。
- 角色攻击前摇与恢复缩短：满蓄 36→24 步，轻击前摇 8→4、有效 5 步、总 22 步；重击前摇 12→7、有效 7 步、总 38 步；恢复期可闪避时点随总时长前移。命中新增击退、闪白 12 步、镜头轻震、外扩冲击环；怪物预警新增收缩计时圈与预警带脉冲前缘，猎犬与首领冲刺附带起落雪尘，树根加入冲击波与碎屑，斩击叠加柔光层；减弱动态时不启用镜头震动。
- 脚印由整块靴底贴图改为按亮度抠出的镂空靴底剪影，不再带方形雪块底衬。
- 验证：`docs/static.log` 全部脚本解析通过；[规则检查](road.log) 的路线、存档与脚印项通过；补充逻辑检查覆盖寒冷扣减、肉块不可拾取与原地进食、浮动标注开关与走离、轻/重击前摇和脚印蒙版；实机截图复核新标注、肉块提示、斩击与预警。Windows x64 版本已用构建脚本重新导出。Windows 实机试玩与完整通关未在本机验证。

## 0.03 改动

- 第一章由 394 格缩到 318 格。按移动速度换算，直走距离约 45 秒。村口院门在章界后约 51 逻辑像素。长线全分支检查中，最长的可查看节点水平间隔为 440 像素。
- 路牌有 15 个基础编号，另有随地点、侵蚀程度和剧情变化的文案。最长路线检查到 124 个可交互点，其中包含原有剧情与篝火。新调查内容覆盖路灯、布包、篱笆、院门、信箱、水泵、钟亭、旅行箱和小屋里外等。
- 脚印随碰撞处理后的实际位移旋转，左右交替。角色原地停留时地面痕迹自然淡出。查看 [脚印转向](preview/footprints.png)、[村口](preview/village.png)、[路牌](preview/sign.png) 与 [调查窗口](preview/inspection.png) 的 Godot 实机画面。
- 内置图像模型新增 3 张透明图集并切出 48 个精灵，包含不同树冠、建筑和怪物外观。各章背景采用不同树木和地物素材，敌人按遭遇切换外观。 [原图和提示词](PROMPTS.md)
- 地图继续使用全局坐标。新存档为 v3，读取 v1 与 v2 时按对应路段迁移掉落与重复路牌位置。

## 验证

| 项目 | 记录 |
|---|---|
| 原方案与参考副本 | 各 68 个文件的 SHA-256 与初始记录匹配。 [原件](originals.log) · [副本](copies.log) |
| 路段、存档与输入 | 预置击杀历史检查分支、连续边界、进场与折返。验证脚印转向和 v1、v2、v3 的快照恢复。 [检查日志](road.log) |
| 两版导出 | GDScript 解析通过。两份 ZIP 可完整解压，macOS 本机签名核验通过。 [构建日志](build.log) · [发布校验](release.sha256) |
| 平台验证 | macOS 执行文件完成无窗口启动。Windows x64 EXE 已核验，实际导出的 PCK 已载入同版引擎复查。Windows 实机与完整通关留待试玩。 [Mac 日志](mac-launch.log) · [Windows 资源检查](windows-pack.log) |
