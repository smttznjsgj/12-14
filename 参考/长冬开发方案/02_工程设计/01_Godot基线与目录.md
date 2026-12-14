# Godot 版本、项目设置与目录

**设计基线为 Godot 4.8-stable 标准版。** 2026-12-13 核对的 [官方版本归档](https://godotengine.org/download/archive/) 列出 2026-12-10 发布的 4.8 稳定版。[macOS 下载页](https://godotengine.org/download/macos/) 区分芯片架构和标准版、.NET 版。本机应用版本记录为 4.7.2。此次只读取版本，没有安装、升级、启动或创建项目。

## 将来第一次建工程时

先核对官网稳定版与本页，记录编辑器完整版本、架构和匹配的导出模板。若已有新版，先检查物理、暂停、输入、资源和存档兼容性，再统一更新团队基线。避免不同编辑器交替保存同一场景。以下路径全部是规划。

| 设置 | 首轮选择 | 验证方法 |
|---|---|---|
| 脚本与渲染 | 带类型 GDScript，Compatibility，2D 单视口 | 先测雪、透明遮挡、冷雾和遮罩。预留关闭屏幕效果的路径 |
| 画面 | 640×360 设计尺寸，16∶9，viewport 缩放，保持比例，优先整数放大。最小窗口 640×360 | 1280×720、1920×1080 分别 2 倍、3 倍，非整倍数窗口允许留边。文字不裁切 |
| 采样 | 像素素材最近邻。物理位置保留小数，最终绘制阶段统一对齐 | 走斜线时角色与镜头不互相抖动 |
| 物理 | 60 步/秒。地面角色采用 CharacterBody2D 的 Floating 模式 | 没有重力、跳跃或楼梯判定。30/60/120 渲染帧率下等步结果相同 |
| 栅格 | 16×16 逻辑像素，分层 TileMapLayer，脚底排序 | 树冠可遮头，树干挡脚，预警和交互仍读得清 |
| 配置与存档 | 只读定义用 Resource，写入用户目录，菜单与存档分开 | 修改一局数据不污染资源或下局 |

## 目录边界

| 规划根路径 | 归属 |
|---|---|
| res://app、res://core | 启动壳、流程、结算、存档、配置装载与校验 |
| res://actors/player、enemies、sleeper | 玩家、三小怪和永眠者各自的场景、动作与表现 |
| res://world/chapters、modules、props | 章节清单、可拼段、黄牌、篝火、道具与地标 |
| res://data、res://narrative | 只读数值、变体、文本键、剧情节拍 |
| res://ui、res://art、res://audio | 界面、通用素材、总线与音频。原始制作工程另存 |
| res://tests | 将来的验证场景、输入轨迹、固定开局。正式版排除开发入口 |
| user:// | 设置、两处火点快照、恢复用临时文件，详见 [存档读档与迁移](07_存档读档与迁移.md) |

## 官方接口核查入口

- [分辨率处理](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html)、[CharacterBody2D](https://docs.godotengine.org/en/stable/classes/class_characterbody2d.html)、[TileMapLayer](https://docs.godotengine.org/en/stable/classes/class_tilemaplayer.html) 供画面与地图查阅。
- [输入传播](https://docs.godotengine.org/en/stable/tutorials/inputs/inputevent.html)、[暂停处理](https://docs.godotengine.org/en/stable/tutorials/scripting/pausing_games.html)、[资源共享](https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html) 供状态边界查阅。stable 链接会更新，后续实现要核对目标版内置类参考。

---

[总目录](../README.md) · [原稿对照](../01_总览/03_原稿追溯矩阵.md) · [任务顺序](../09_AI执行/01_任务依赖与里程碑.md)
