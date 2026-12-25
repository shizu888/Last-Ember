# 《熄烬》Last Ember

> 暴雨、残阁、断刀与未熄的炉火 —— 一款基于 **Godot 4.8** 的横版像素动作游戏（第一关垂直切片）。

《熄烬》是一款强调「读招 - 弹反 - 闪避 - 处决」节奏的 2D 像素动作游戏。玩家扮演提刀的「斩火人」，穿过暴雨中的赤烬阁外山门、演武廊与断柱长桥，最终在熄烬剑炉前迎战守炉老宗师，完成第一关完整流程。

> **下载 Windows 版**：前往 [Releases](https://github.com/shizu888/Last-Ember/releases) 下载 `LastEmber-v1.0.0-win-x64.zip`，解压后双击 `Last Ember.exe` 即可游玩，无需安装 Godot。
>
> 源码下载：仓库页面点击 **Code → Download ZIP**，或 `git clone https://github.com/shizu888/Last-Ember.git`。

---

## 游戏内容

- **分辨率与像素表现**：1920×1080 基准画布 + 相机 3.0x 常态缩放 / 5.4x 处决推镜 + Nearest 像素过滤。
- **战斗手感闭环**：
  - 移动 / 跳跃 / 三段长刀斩击，带取消窗口、微吸附与局部顿帧。
  - **J 进攻弹反**：迎击白金光攻击，触发拼刀火花、硬直与 3 秒炽焰刀。
  - **L 虚影闪避**：常规闪避带多帧翻滚；命中前 7 帧触发完美闪避，原地留下 2 秒虚影并派生回身突刺。
  - **处决演出**：2 帧黑白反转 + 5.4x 推镜电影黑边。
- **完整第一关**：4 个无缝区段（外山门前庭 → 崩塌演武廊 → 断柱长桥 → 熄烬剑炉），约 5200 逻辑像素横向流程。
- **敌人与 Boss**：残烬刀徒、断戟守卫、护炉大弟子（精英）以及两阶段 Boss「守炉老宗师」，含 50% 血量转场、二阶段招式与终结定格。
- **视差雨夜场景**：多层视差背景 + 动态暴雨 / 水洼 / 余烬粒子与剑炉暖光。
- **过场与音频**：内置实机像素过场演出与 `.ogv` 视频热替换钩子；21 槽真实战斗音效、环境音钩子与三轨动态 BGM 控制。
- **极简 UI**：血条 / Boss 架势条 / 右侧竖排地名 Banner / 底部旁白（全关 ≤ 5 句）/ 暂停与重试。

## 操作方式

| 动作 | 键盘 | 鼠标 |
|---|---|---|
| 移动 | `A` / `D` 或 `←` / `→` | — |
| 跳跃 | `Space` 或 `W` | — |
| 长刀斩击 | `J` | 鼠标左键 |
| 进攻弹反 | `K` | 鼠标右键 |
| 虚影闪避 | `L` 或 `Shift` | — |

> 过关提示：白金光攻击用弹反处理，猩红光攻击用闪避 / 完美虚影处理；Boss 在一阶段使用赤烬三连斩、踏火贯刺等招式，血量降至 50% 后进入二阶段。

---

## 运行游戏

仓库不包含 Godot 引擎可执行文件（体积较大），需要自行安装 **Godot 4.8-stable**：

1. 从 [Godot 官网](https://godotengine.org/download) 下载 Godot 4.8-stable（标准版即可）。
2. 启动 Godot，导入本项目 `last_ember/project.godot`。
3. 在编辑器中按 `F5` 运行，主场景为 `res://scenes/level_01/level_01.tscn`。

也可以使用命令行运行：

```powershell
godot --path last_ember
```

> 首次打开时 Godot 会自动导入贴图与音频资源，生成 `.godot/` 缓存目录（该目录已在 `.gitignore` 中忽略）。

---

## 项目结构

```text
Last-Ember/
├─ last_ember/                  # Godot 4.8 工程
│  ├─ project.godot
│  ├─ scenes/                   # 主关卡、主角、敌人与 UI 场景
│  ├─ scripts/                  # 状态机、玩家、敌人、战斗、音频与 UI 脚本
│  ├─ shaders/                  # 受击闪白、黑白反转、视频像素化、边缘淡出等 Shader
│  └─ assets/
│     ├─ sprites/               # 主角 / 敌人 / 特效精灵表
│     ├─ environment/           # 多层视差场景贴图
│     ├─ ui/                    # HUD、水墨与菜单装饰
│     ├─ audio/sfx/             # 已接入的战斗音效
│     └─ cutscenes/             # 可选 Flow 过场视频热替换目录
├─ 美术资产/                    # 美术原始生成稿、提示词、母版参考与废弃资产说明
├─ CREDITS.md                   # 音频与素材致谢 / 授权说明
├─ PLAN.md                      # 第一关设计蓝图
├─ MILESTONES.md                # 阶段拆分与验收目标
├─ RULES.md                     # 开发规则
├─ BUGS.md                      # 问题与修复记录
└─ WORKLOG.md                   # 开发流程日志
```

---

## 许可与素材声明

- 本项目 **源代码** 以 [MIT License](LICENSE) 发布。
- **第三方音频素材**：`last_ember/assets/audio/sfx/` 中的部分音效来自免费商用的第三方音效包，原始许可见 [`CREDITS.md`](CREDITS.md)。这些音频**不适用 MIT 许可**，仅作为本游戏内容的一部分使用，请勿将其作为独立音效包转售或再分发。原始完整音频包未随仓库分发。
- **美术资产**：`last_ember/assets/` 与 `美术资产/` 中为项目原创 / 生成并整理的游戏美术资源，供本项目运行、展示与学习使用。
- **Godot Engine**：MIT License，本项目未内置其可执行文件。

---

## 致谢

感谢所有为本项目提供灵感、开源工具与免费素材的创作者。

- Godot Engine
- Hove Audio（Sword Combat Sound Effects Pack FREE VERSION）
- AHTu20（Melee Combat SFX — FREE 205 OGG）

完整署名与素材处理说明见 [`CREDITS.md`](CREDITS.md)。
