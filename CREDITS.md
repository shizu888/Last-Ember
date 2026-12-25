# 《熄烬 (Last Ember)》音频与素材致谢

## 已接入战斗音效（`last_ember/assets/audio/sfx/`）

1. **Sword Combat Sound Effects Pack FREE VERSION** — **Hove Audio**
   - 来源：https://hoveaudio.gumroad.com/l/rrhyj（由开发者下载放置于 `音频资产/`）
   - 使用方式：选取挥刀、刺击、重击、金属碰撞/弹反、共鸣环音及处决斩切等 17 个核心 WAV，去首尾静音、96kHz→48kHz 抗混叠降采样并峰值归一化至 `-1.5 dBFS`。
   - 用途槽位：`slash_light_01`, `slash_heavy_01`, `hit_flesh_01..03`, `hit_heavy_01..03`, `parry_clash_01..03`, `parry_ring_01..02`, `guard_chip_01`, `perfect_dodge_01`, `execute_cut_01..02`。

2. **Melee Combat SFX — FREE (205 OGG)** — **AHTu20**
   - 授权说明：基于 Freesound.org CC0（公有领域）素材二次分层设计；README 明确允许无限个人及商业游戏、视频与应用使用（禁止作为音效包转售/再分发）。
   - 使用方式：选取 26 个 48kHz OGG 音效覆盖预警、闪避、砸地、拔刀、归鞘、断刃、倒地、受击与 UI 反馈。
   - 用途槽位：`slash_light_02..03`, `slash_heavy_02`, `guard_chip_02`, `telegraph_platinum_01..02`, `telegraph_crimson_01..02`, `dodge_whoosh_01..02`, `perfect_dodge_02`, `boss_slam_01..03`, `blade_draw_01..02`, `blade_sheathe_01..02`, `blade_break_01..02`, `body_fall_01..02`, `player_hurt_01..02`, `ui_select_01`, `ui_confirm_01`。

---

## 可选无缝替换槽位（放入即自动生效，缺失时静默降级）

| 类别 | 放置路径 | 说明 |
| --- | --- | --- |
| 环境音（暴雨） | `last_ember/assets/audio/ambience/amb_rain.ogg`（或 `.wav`） | 全程循环雨声，Boss 二阶段蒸干暴雨时自动压低 |
| 环境音（剑炉） | `last_ember/assets/audio/ambience/amb_furnace.ogg`（或 `.wav`） | 随主角靠近区段 4 剑炉自动渐强 |
| BGM（常态/一阶段） | `last_ember/assets/audio/bgm/bgm_normal.ogg`（或 `.wav`） | 与下方两轨同步循环交叉淡入淡出 |
| BGM（断柱长桥） | `last_ember/assets/audio/bgm/bgm_bridge.ogg`（或 `.wav`） | 稀疏低音古琴/氛围长桥段 |
| BGM（Boss 二阶段） | `last_ember/assets/audio/bgm/bgm_boss_p2.ogg`（或 `.wav`） | 二胡悲凉/爆燃高潮段 |
| Flow 过场视频 | `last_ember/assets/cutscenes/opening.ogv` | 自动替代开场实机演出版并挂载像素化 Shader |
| Flow 过场视频 | `last_ember/assets/cutscenes/boss_intro.ogv` | 自动替代 Boss 登场实机演出版并挂载像素化 Shader |
| Flow 过场视频 | `last_ember/assets/cutscenes/boss_finale.ogv` | 自动替代断刃终结实机演出版并挂载像素化 Shader |
