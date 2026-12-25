# 《熄烬》开发流程日志

记录每次推进的时间、做了什么、改了哪些文件或模块，方便回溯和定位 Bug。

## 日志格式

### YYYY-MM-DD HH:mm | 阶段/任务
- **做了什么**：一句话说明本次操作
- **改动范围**：新增或修改的文件/模块
- **Git 备份**：对应 commit 简述

## 记录

### 2026-12-19 16:33 | 项目初始化
- **做了什么**：建立项目规则、问题记录与流程日志三个基础文档，并初始化本地 Git 仓库。
- **改动范围**：新增 `RULES.md`、`BUGS.md`、`WORKLOG.md`。
- **Git 备份**：`chore: init project rules, bug tracker and worklog`

### 2026-12-19 16:39 | 补充环境与分支工作流规则
- **做了什么**：确认本机 Godot 4.8-stable 路径，将“分支开发 + 验收合格后合并回主线”写入规则，并配置 `.gitignore` 忽略引擎目录与缓存。
- **改动范围**：更新 `RULES.md`、`WORKLOG.md`，新增 `.gitignore`。
- **Git 备份**：`chore: add branch workflow rule and gitignore`

### 2026-12-19 16:41 | 阶段 1.1 工程地基（分支 `feat/stage1-1-foundation`）
- **做了什么**：补充“禁止拼音命名”规则；搭建 Godot 4.8 工程 `last_ember`（1920×1080 `canvas_items`/`keep`、Nearest 过滤、60fps、6 键输入映射、物理层命名与标准目录），创建可运行的 1.1 灰盒验证场景（3.0x/5.4x 平滑推镜 + 1080p 原生 UI 调试条与右侧竖排地名预览），并通过 Godot 4.8 无头加载校验。
- **改动范围**：更新 `RULES.md`、`WORKLOG.md`；新增 `last_ember/project.godot`、`last_ember/scenes/main/greybox_sandbox.tscn`、`last_ember/scripts/main/greybox_sandbox.gd` 及工程标准目录结构。
- **Git 备份**：`feat(stage1.1): setup godot 4.8 foundation and greybox sandbox`

### 2026-12-19 16:48 | 阶段 1 完整灰盒战斗手感闭环（分支 `feat/stage1-combat-demo`）
- **做了什么**：按验收节奏调整规则（基本操作不做小 Demo，累计大 Demo 或关键美术/角色/场景再验收）；一次性完成阶段 1.2–1.4 战斗核心（通用状态机、Hitbox/Hurtbox、主角急停/跳跃/三段斩取消与微吸附、白金光进攻弹反+3秒炽焰刀、常规/完美虚影闪避+0.3s慢放派生回身突刺、独立局部顿帧、方向震屏、5.4x推镜黑边+2帧黑白反转处决、灰盒陪练木桩），并通过 Godot 4.8 无头 30 帧零报错校验。
- **改动范围**：更新 `RULES.md`、`WORKLOG.md`、`last_ember/project.godot`、`last_ember/scenes/main/greybox_sandbox.tscn`、`last_ember/scripts/main/greybox_sandbox.gd`；新增 `last_ember/shaders/hit_flash.gdshader`、`last_ember/shaders/impact_frame.gdshader`、`last_ember/scripts/state_machine/*`、`last_ember/scripts/combat/*`、`last_ember/scripts/player/player.gd`、`last_ember/scenes/player/player.tscn`、`last_ember/scripts/enemies/sparring_dummy.gd`、`last_ember/scenes/enemies/sparring_dummy.tscn`。
- **Git 备份**：`feat(stage1): complete greybox combat feel loop demo`

### 2026-12-19 16:53 | 阶段 1 闪避调优并合并回主线
- **做了什么**：按验收反馈将常规闪避改为正常多帧翻滚（去掉残影，阶段 3 对应替换为翻滚精灵帧），仅完美闪避在原地保留 1 个虚影停留 2.0 秒；验证无报错后将 `feat/stage1-combat-demo` 合并回 `master`。
- **改动范围**：更新 `last_ember/scripts/player/player.gd`、`last_ember/scripts/combat/vfx_spawner.gd`、`BUGS.md`、`WORKLOG.md`。
- **Git 备份**：`fix(stage1): roll dodge and 2s perfect-dodge shadow decoy` → 合并入 `master`

### 2026-12-19 18:45 | 归档项目计划总纲
- **做了什么**：将《熄烬》第一关完整开发蓝图写入 `PLAN.md`，并同步更新 `RULES.md` 文档索引。
- **改动范围**：新增 `PLAN.md`，更新 `RULES.md`、`WORKLOG.md`。
- **Git 备份**：`docs: add master development plan (PLAN.md)`

### 2026-12-19 18:52 | 拆分阶段分块与验收目标
- **做了什么**：按“美术前置 + 完整阶段 1–4 + 血条/处决回血/区段重试 + 外部素材分工”拆解分块计划与 Demo 验收标准，写入 `MILESTONES.md` 并更新索引。
- **改动范围**：新增 `MILESTONES.md`，更新 `RULES.md`、`WORKLOG.md`。
- **Git 备份**：`docs: add stage breakdown and acceptance milestones (MILESTONES.md)`

### 2026-12-19 18:21 | 阶段 3.1 / 3.2 第一关灰盒地图流、极简 UI 与波次（分支 `feat/stage3-level01-greybox`）
- **做了什么**：跳过待补美术，在独立分支完成 5200px 四区段灰盒主场景（外山门两波次不锁区、演武廊精英锁区、断柱长桥 1.4x 前景断柱与 2.65x 拉远镜头、熄烬剑炉锁门与 Boss 锚点占位）、极简正式游戏 UI（零冗长说明文字：左上血条/炽焰微条、顶部精英条、右侧竖排地名 Banner、底部旁白硬上限 5 句、`已熄 / 按 R 重试` 暗场覆层）、主角 100 HP / 处决 +25 HP / 动态竞技场边界与阵亡重置、`EnemyBase` 基类、贴地火浪及 3 种路途怪（残烬刀徒/断戟守卫/护炉大弟子），将 `run/main_scene` 切至 `level_01.tscn` 并保留 `greybox_sandbox.tscn` 兼容。通过 Godot 4.8 无头加载校验与 39 项玩法冒烟断言零报错。
- **改动范围**：更新 `last_ember/project.godot`、`last_ember/scripts/combat/combat_feel.gd`、`last_ember/scripts/player/player.gd`、`WORKLOG.md`；新增 `last_ember/scripts/combat/ground_fire_wave.gd`、`last_ember/scripts/enemies/{enemy_base,ashen_disciple,halberd_guard,furnace_warden}.gd`、`last_ember/scenes/enemies/{ashen_disciple,halberd_guard,furnace_warden}.tscn`、`last_ember/scripts/ui/{player_hud,area_banner,whisper_subtitle,death_overlay}.gd`、`last_ember/scripts/main/level_01.gd`、`last_ember/scenes/level_01/level_01.tscn`。
- **Git 备份**：`feat(stage3): implement greybox level 01 flow, minimal UI and wave enemies` → 已验收合并入 `master`（`99969a5`）

### 2026-12-19 18:39 | 阶段 2.1 主角像素精灵表处理与接入（分支 `feat/stage2-1-player-art`）
- **做了什么**：将 `feat/stage3-level01-greybox` 合并入 `master` 后切出新分支；对 `美术资产/主角/` 中选定的 12 组绿幕像素 JPG 执行抠图去溢色（`green_spill=0`、`semi_alpha=0`）、分帧（修复处决帧刀尖断裂合并为 5 帧）、跨表等比缩放及身体重心/脚底基准对齐（统一导出 `144×96` 单元格共 43 帧，零裁切）；接入 `AnimatedSprite2D` + `hit_flash.gdshader`（受击闪白、炽焰微光与火星、派生冷白光）、按状态帧精准同步动画帧与判定窗口，并将完美闪避 2.0s 虚影与派生突刺残影升级为真实斗笠剑客贴图。通过 Godot 4.8 无头导入、双场景运行与 12 组动画断言零报错。
- **改动范围**：更新 `last_ember/scenes/player/player.tscn`、`last_ember/scripts/player/player.gd`、`last_ember/scripts/combat/vfx_spawner.gd`、`WORKLOG.md`；新增 `last_ember/assets/sprites/player/*.png` 及 `.import`（12 张）。
- **Git 备份**：`feat(stage2.1): process and integrate protagonist pixel sprite sheets`（已验收合并入 `master`）

### 2026-12-20 15:32 | 素材库整理与完整性排查（分支 `feat/full-art-and-boss`）
- **做了什么**：盘点 `美术资产/`（65 个文件 / 45.5 MB）并与工程导出逐条核对；修正 `守炉老宗师」一阶段/` 目录名与 `废弃资产/` 中的双扩展名文件；同步《美术资产总说明》（补登 `母版参考/`、修正 `fg_eaves_left/right` 命名）与 `MILESTONES.md` 中失效的素材目录名；全量解码校验 63 张原图，无损坏、尺寸与文档一致；确认 4 类敌人的 25 张导出 PNG 尚未生成。
- **改动范围**：重命名 `美术资产/守炉老宗师」一阶段/` → `美术资产/守炉老宗师一阶段/`、`美术资产/废弃资产/Grandmaster_boss_sprite_pixel_art_88bd217a.jpg_7593202e.jpg` → `Grandmaster_boss_sprite_pixel_art_7593202e.jpg`；更新 `美术资产/美术资产总说明.md`、`美术资产/废弃资产/资产说明.md`、`MILESTONES.md`、`WORKLOG.md`。
- **Git 备份**：`chore(assets): tidy art asset library, sync docs and add environment/vfx exports`

### 2026-12-20 17:39 | 模块 02 主角精灵表按提示词重做（分支 `feat/full-art-and-boss`）
- **做了什么**：按 `美术资产/flow 提示词/02.md` 以 `REF_A_Protagonist_3View.jpg` 为垫图重做主角 P01–P10 共 10 张精灵表（8 帧 2×4 / 12 帧 3×4）。首轮 16:9 有 4 张不合格：P02 下排与上排重复、P05 刀身伸进邻帧 101–108px 切不开、P06 缺图、P07 两张候选都压线；改用 21:9 重抽后 4 张全部通过（压线最多 3px）。旧版 10 张移入 `废弃资产/主角旧版/`，并同步两份资产说明与 `02/03/04/06` 的画幅参数。
- **改动范围**：`美术资产/主角素材/`（10 张新原图）、`美术资产/废弃资产/主角旧版/`（10 张旧原图）、`美术资产/美术资产总说明.md`、`美术资产/废弃资产/资产说明.md`、`美术资产/flow 提示词/02.md`、`03.md`、`04_boss.md`、`06_add.md`、`WORKLOG.md`。
- **Git 备份**：随 Demo 1 一并提交。

### 2026-12-21 15:20 | 第一章 Demo 1：全美术归档导出、五层雨夜视差光影、三怪换皮与 U01–U06 UI 闭环（分支 `feat/full-art-and-boss`）
- **做了什么**：归并审核通过的 27 项缺漏/修复原图（去重 P05/P06/REF_A、停用旧乱码地标表）；完成 41 张角色精灵表（含守炉老宗师 13 张备供 Demo 2，全部去绿溢色 + 12 帧 `3×4` 站立身高归一化对齐）、补齐场景物件与 S02/S04/S05、4 组新战斗 VFX（V05/V07/V09/V11）与全套 U01–U06 水墨冷铁 UI 导出（区分泛洪抠白保高光与水墨 Color-to-Alpha，修复架势条内外轨与 U04 图标明度）；升级新版主角 8f/12f 动画（`jump/fall/land`、4f 瞬步无残影、2.0s 虚影+烟爆、回身突刺穿透气劲、处决回血 +30 HP）；全面替换 `vfx_spawner.gd` 与 `GroundFireWave` 为真实像素动画贴片；搭建 `level_01_visuals.gd` 五层视差雨夜场景（血云飘移、4 区段切换中远景、青石台阶/石栏/断刀冢/铸剑炉 8f 烈焰、双层 15° 暴雨粒子与水洼溅水、飘散余烬、`PointLight2D` 暖光与结界雾墙 Shader）；完成残烬刀徒/断戟守卫/护炉大弟子（启用 E11 疾步与 E14 火浪起手）像素换皮与 U04 猩红处决斩印；接入 U01–U06 完整 UI 闭环（实机雨夜标题页、刀镡燃火光环、双龙 Boss/精英条与白金架势碎裂闪、区段 1 渐隐键位提示、水墨地名/朱文印/字幕底条、ESC 暂停与按键一览、战败铁角框）。通过 Godot 4.8 无头导入、双场景启动与 51 项冒烟断言零报错。
- **改动范围**：`.gitignore`、`美术资产/`、`WORKLOG.md`、`last_ember/assets/{sprites,environment,ui}/`、`last_ember/shaders/ember_gate.gdshader`、`last_ember/scenes/{player/player.tscn,level_01/level_01.tscn}`、`last_ember/scripts/{player/player.gd,combat/vfx_spawner.gd,combat/ground_fire_wave.gd,enemies/*,main/level_01.gd,main/level_01_visuals.gd,ui/*}`。
- **Git 备份**：`feat(demo1): archive art assets, build full sprite/parallax/vfx/ui pipeline for level 01`（待实机验收后继续 Demo 2）

### 2026-12-21 15:46 | Demo 1 实机反馈调优：7 层空洞骑士式视差、去提示与宽容弹反（分支 `feat/full-art-and-boss`）
- **做了什么**：针对 Demo 1 实机截图与手感反馈完成修复与打磨：① 移除在 `zoom=3.0` 下飞出屏幕的 Godot 4.8 `Parallax2D`，重构为缩放安全的 7 层手动视差 + 远/近大气雾幕（区段 4 渐暖至炉火橙雾，`light_mask=0`）+ 远景细雨与飘雾粒子 + 主角冷月微光 `PlayerRimLight`，修正 `z_index` 相对叠加保证严格前后层次；② 删除悬空直边黑飞檐，重构规范锚定的深石青前景断柱/吊链，并延伸青石地砖填补两处台阶下方砌块缺口；③ 移除屏幕左下角常驻键位提示，同步更新暂停菜单键位说明为 `W/A/S/D` + `鼠标左键/右键` + `Shift`；④ 补全 `move_down`（`S`/下方向键快落）与 `Up` 跳跃别名，增加菜单退出/开局 0.14s 误触保护期；⑤ 大幅放宽手感容错：攻击任意帧可秒取消至弹反/闪避，弹反判定窗扩至 0f 起手 + 18f 主动（0.30s，范围 96px）+ 19–22f 擦伤免硬直 + 第 20 帧起可连弹；闪避扩至 0f 起手 + 12f 无敌（完美闪避检测 102px，派生回身突刺窗 0.60s）；同步放宽三类敌人预判弹反/闪避触发帧。通过 Godot 4.8 无头导入、双场景启动与 65 项断言（0 失败）验证。
- **改动范围**：`last_ember/project.godot`、`last_ember/scripts/main/{level_01_visuals.gd,level_01.gd}`、`last_ember/scripts/ui/{player_hud.gd,pause_menu.gd}`、`last_ember/scripts/player/player.gd`、`last_ember/scripts/enemies/{ashen_disciple.gd,halberd_guard.gd,furnace_warden.gd}`、`BUGS.md`、`WORKLOG.md`。
- **Git 备份**：`fix(demo1): rebuild 7-layer hollow-knight parallax, remove hints, and widen parry window`（待复核后推进 Demo 2）

### 2026-12-21 16:54 | 第一章 Demo 2：守炉老宗师双阶段 Boss、三段过场与真实 itch.io 音效闭环（分支 `feat/full-art-and-boss`）
- **做了什么**：一次性完成第一章 Demo 2 全部交付：① 从 `音频资产/` 两套免费商用包（Hove Audio + AHTu20）精选并规范化 43 个战斗音效（WAV 去首尾静音、96kHz→48kHz 抗混叠降采样、峰值归一化 `-1.5 dBFS`），新建 `CREDITS.md` 署名与可选槽位说明，搭建 `AudioManager` 自动加载（12 声道 `±8%` 随机音高池、21 个真实 SFX 槽位、`0.10s` 真空静音、距离衰减环境音与 3 轨同步交叉淡出 BGM 钩子，缺失槽位静默降级）；② 实装关底双阶段 Boss「守炉老宗师」（`furnace_master.tscn`/`furnace_master.gd`），接入全部 13 张 `208×136` 精灵表（一阶段 680/340 HP：赤烬三连斩、踏火贯刺、裂地余焰、防贪刀 3 连击架刀反斩、招架硬直；50% 血转场回退爆火环 + 2.5s 蒸干暴雨 + 炉火暴涨 + UI 橙晕 +「来！看谁先断！」；二阶段 170 架势：绝命五连乱舞、跃空焚寂斩、大招后 `0.60–0.67s` 喘息破绽、1 HP 锁血处决及永久跪地扶断刀定格不淡出）；③ 新增 `video_pixel.gdshader`（`640×360` 像素栅格化 + 暗角）与 `CutscenePlayer` 过场控制器，完整实装三段引擎内像素演出（开场「熄 烬」推镜、Boss 登场火浪横扫遮罩与「火还没灭。拔刀。」、悲剧断刃终结 `5.4x`→`0.10s` 真空静音→2f 黑白反转→斜劈白光闪→炉火熄灭→主角归鞘推镜→「赤烬阁，火绝。」+ 再战/标题），同时预留 `res://assets/cutscenes/{opening,boss_intro,boss_finale}.ogv` 热替换接口；④ 完成 `level_01.tscn`/`.gd`、主角、三类路途怪及 UI 的音效/过场/Boss 门前重试与全关重置串联，全章旁白严格控制在 4 句（≤ 5 句硬上限）。通过 Godot 4.8 无头导入、双场景启动及 51 项 Demo 2 冒烟断言（0 失败）验证。
- **改动范围**：`CREDITS.md`、`WORKLOG.md`、`MILESTONES.md`、`last_ember/project.godot`、`last_ember/assets/{audio,cutscenes}/`、`last_ember/shaders/video_pixel.gdshader`、`last_ember/scripts/audio/audio_manager.gd`、`last_ember/scenes/enemies/furnace_master.tscn`、`last_ember/scripts/enemies/{enemy_base,furnace_master,ashen_disciple,halberd_guard,furnace_warden}.gd`、`last_ember/scripts/ui/{cutscene_player,area_banner,title_screen,pause_menu}.gd`、`last_ember/scripts/player/player.gd`、`last_ember/scenes/level_01/level_01.tscn`、`last_ember/scripts/main/level_01.gd`。
- **Git 备份**：`feat(demo2): add two-phase FurnaceMaster boss, 3 cutscenes with ogv shader hooks, and itch.io AudioManager`（待一镜到底终验后合并 `master`）

### 2026-12-21 17:16 | 修复长桥悬空/前景黑柱/背景竖缝并合并第一章至 `master`
- **做了什么**：按终验截图修复 `BUG-007`：① 修正 `bridge_ancient_stone.png` `offset.y = -72`（对齐物理地面 `y = -16`，`z_index = -3`、`scale = (1.02, 1.12)` 覆盖 Z4 衔接处），移除 5 个重复悬空的 `prop_balustrade_*` 贴图；② 提亮 `fg_tint`/`chain_tint` 恢复前景龙纹断柱细节，并将所有前景断柱下沉锚定至屏幕底端之外（消除浮底）；③ 将 `ParallaxFarValley` 两张远谷图改为镜像无缝拼接，新增 `edge_fade.gdshader` 柔化 `mid_ruined_courtyard` 与 `mid_corridor_wall` 边缘消除竖直切线；关闭 `BUG-005`/`BUG-006`/`BUG-007`，经 Godot 4.8 无头导入、双场景启动与 17 项专项断言全过后，将 `feat/full-art-and-boss` 合并入 `master` 并打标签 `v0.1-chapter1-vertical-slice`。
- **改动范围**：`last_ember/shaders/edge_fade.gdshader`（及 `.uid`）、`last_ember/scripts/main/level_01_visuals.gd`、`BUGS.md`、`MILESTONES.md`、`WORKLOG.md`。
- **Git 备份**：`fix(demo2): align bridge roadway, anchor/brighten fg pillars, and remove backdrop vertical seams` → 合并入 `master`（tag `v0.1-chapter1-vertical-slice`）
