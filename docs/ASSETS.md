# 美术与声音

[逐文件清单](INVENTORY.tsv) 记录 184 个 PNG 和 22 个 WAV 的尺寸、格式或时长。[图像提示词](PROMPTS.md) 保存内置 image_gen 工具使用的 19 组生成提示词。未引入素材商店或外部图库。中文字体随双平台版本分发。Noto Sans SC 和 Noto Serif SC 采用 SIL Open Font License，英文字体优先匹配系统字体。 [Noto CJK](https://github.com/notofonts/noto-cjk) · [字体许可](../game/fonts/OFL-Noto-CJK.txt)

## 原画到游戏资源

六张透明精灵表位于 [source](../source/)。由 [Godot 切片工具](../tools/slice.gd) 以 4×4 等分，按透明度确定有效范围，依次编号 0–15，存入 [game/art](../game/art/)。女孩首格另作图标。角色和地物定位用有效图像底边中点，图像高度独立于受击范围。战斗以物理步为准。

| 图集 | 0–3 | 4–7 | 8–11 | 12–15 |
|---|---|---|---|---|
| girl | 正面步态 | 侧面步态 | 背面步态 | 斜后步态 |
| poses | 举起、满蓄、出手、收势 | 闪避、受伤、束缚、进食 | 倒地、坐起、拾取、推门 | 空手行走与站姿 |
| cast | 猎犬 | 旧衣猎犬 | 迷途者 | 肉、心脏、温度计、斧头 |
| forest | 单株白桦 | 松树、双桦、树眼、枯木 | 灌木、雪石、断木、雪堆 | 黄牌、火、断车、红布 |
| village | 木屋、暖屋、商店、废墟 | 木栅、井、院门、木柴 | 餐桌、钟、相片、电台 | 货架、炉子、母亲、木门 |
| interface | 牌面、菜单、纸张、木板 | 焦点、亮星、雪花与刺绣 | 脚印、根系、碎片、飞鸦 | 栖鸦、果枝、提灯、余烬 |

六张完整场景或纹理为 title、snow、trail、room、dawn、visions。visions 按从左到右、从上到下读取照片、倒悬世界、废墟和厨房四幕。道路用绘制顶点适应弯道，雾霜、光晕、飘雪、雪屑、脚印显隐、预警与调色为代码效果。界面框线、文字、按键和计量条由引擎排版。图集中留有少量备用格。

## 音轨

[tools/score.py](../tools/score.py) 以固定随机种子生成原创音乐及拟音。输出为 24 kHz、16 位单声道。birch、street、wrong、memory、hearth 分别对应各章，mirror 用于首领战，radio 为收音机短曲。风、脚步、挥动、接触、根系、吠声、呼吸、心跳、开门和 UI 音由游戏调度。终战循环阶段重回开场主题，现实保留自然声和操作反馈。对白通过字幕呈现。

普通打包使用已生成文件。修改素材后才需要重新切片或生成声音。以下命令从「长冬」目录运行，会更新相应派生资源，执行前确认没有手工修改未备份。

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script "$PWD/tools/slice.gd" -- "$PWD"
python3 tools/score.py
```

声音脚本需要 NumPy。游戏本身不需要 Python 环境。


## 1.1 版追加资产

- 重绘的标题把唯一一把斧头固定在背包外侧。旧版与新版原画均存入 source。
- brass 用于状态栏、交互提示、首领条及菜单。wintermarks 图集包括徽章、根环、斧光、爪痕、撞击和雪晶。
- wolves 图集包含普通和旧衣两套压肩、起跳、腾空及落地关键帧。Godot SpriteFrames 资源登记播放速度和帧顺序。
- [新版切片工具](../tools/slice_winter.gd) 依据原画的逐行格边切片。[图像提示词](PROMPTS.md) 记录原画和最终提示词。


## 0.03 版追加图集

- birchland 增补 8 种树冠、枯树与针叶轮廓，以及树桩、布包、雪橇等 8 件林间物品。
- settlement 增补不同屋顶、门廊和窗饰的建筑，还提供钟亭、磨坊、院门、水泵和杂货摊等。
- strays 提供两套猎犬外观及动作、四种树怪轮廓和一套戴木面具的迷途者姿态。
- 运行时用 Godot AtlasTexture 从现有脚印画中分别取左右鞋底，按路径采样位置与朝向。 [新版切片工具](../tools/slice_v003.gd) · [图像提示词](PROMPTS.md)
