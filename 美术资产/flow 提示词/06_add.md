# 《熄烬》美术资产提示词文档 · 子项目 06：通用高光特效与刀光贴片包

> **定位**：第一关全部战斗读招预警、冷白/炽焰刀光、拼刀火星、贴地火浪、爆燃火环、虚影烟爆与雨夜水花（共 11 张，全 8 帧高流畅规格）。
> **核心优势**：全套严格采用 **`#000000` 纯黑背景**，导入 Godot 4 后直接给 `AnimatedSprite2D` / `Sprite2D` 挂 `CanvasItemMaterial` 并设为 **`Blend Mode: Add（叠加混合）`**，纯黑自动全透明且发光边缘自带自然辉光，**100% 零抠图成本、零绿边污染**。

## Flow（Nano Banana 3）统一生成参数规范

| 参数项 | 锁定配置 | 说明 |
| :--- | :--- | :--- |
| **生成模型** | **`Nano Banana 3`** | 全程与子项目 01–05 保持一致 |
| **分辨率** | **固定 `1K`** | 兼顾像素清晰度与每日生成额度 |
| **思考等级** | **推荐 `高`（深入透彻）** | 保证 8 帧特效的爆发、舒展与消散节奏完全连贯 |
| **单次数量** | **最多 `x3`** | `x3` 代表单次点击重复生成 3 次（一次性抽 3 次卡）；常规火花/水花可先试 `x2` |
| **画幅比例** | **统一 `21:9` 电影宽屏** | 全套均为 `2 行 × 4 列`（8 帧）宫格，`21:9` 每格更宽，特效不易压到邻帧 |
| **垫图建议** | **可选垫 `REF_C_Scene_Palette.png`** | 仅用于对齐冷青白/炽橙红色域与像素颗粒度（不垫人物图，避免混入人形） |

## 特效资产三大硬性红线

1. **硬边像素发光质感**：严禁出现现代柔光笔刷、高斯模糊或半透明灰边，必须呈现锐利的阶梯状像素色阶（Hard pixel art VFX, limited color ramps, crisp pixel edges）。
2. **纯黑无杂物背景**：背景必须是 100% 纯黑 `#000000`，严禁出现地板、武器实体、人物剪影、网格黑线或序号文字。
3. **居中对齐留白**：每一帧特效在各自格子内居中且四周留有少量纯黑安全边距，避免边缘被裁切导致进引擎出现硬直方框边。

---

## 一、核心读招预警（2 张｜颜色 + 形态双重区分）

### 资产 V01｜白金光预警星芒（可弹反信号 · 正十字）

* **规格**：8 帧（`2×4`）｜`21:9 电影宽屏` ｜ `1K` ｜ `高` ｜ `x2–x3`
* **用途**：绑定敌人武器尖端，提示玩家按 `K` 触发进攻弹反。

```text
High-bit 2D pixel art combat VFX sprite sheet of a sharp platinum-white parry warning glint flash. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a crisp geometric cross-shaped star glint animation: frames 1-2 tiny bright pinpoint gathering inward; frames 3-5 explosive razor-sharp 4-point upright cross star flare with long horizontal and vertical needle rays in pure blinding white core, icy cyan-white rim, and faint pale champagne-gold outer tips; frames 6-8 rapid crisp shrinkage and dissipation into tiny pixel glints. Hard pixel art edges, limited color ramp, zero soft airbrush blur, no weapons, no grid lines. Isolated on a completely flat solid pure black background (#000000) for additive blending.
```

### 资产 V02｜猩红光预警焰芒（不可防 / 完闪信号 · X 形狂躁焰）

* **规格**：8 帧（`2×4`）｜`21:9 电影宽屏` ｜ `1K` ｜ `高` ｜ `x2–x3`
* **用途**：绑定敌人危险招式起手，提示玩家按 `L` 触发虚影完美闪避。

```text
High-bit 2D pixel art combat VFX sprite sheet of a menacing crimson-red unblockable attack warning flash. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a fierce jagged diagonal X-shaped flame flare completely distinct from an upright cross: frames 1-2 dark crimson energy snapping inward; frames 3-5 violent erratic X-shaped burst with jagged flame spikes and crackling bright orange-red sparks flying outward from a blinding white-red core; frames 6-8 burning out into scattered crimson pixel embers. Hard pixel art edges, limited color ramp, zero soft blur, no weapons, no grid lines. Isolated on a completely flat solid pure black background (#000000) for additive blending.
```

---

## 二、刀光与突刺轨迹（3 张｜引擎旋转缩放通配全角色）

### 资产 V03｜冷白新月大弧度刀光（常规斩击）

* **规格**：8 帧（`2×4`）｜`21:9 电影宽屏` ｜ `1K` ｜ `高` ｜ `x3`
* **用途**：引擎微调旋转角度与 `flip_h`/`flip_v`，通配主角轻斩 1/2/3 段与残烬刀徒横斩。

```text
High-bit 2D pixel art combat VFX sprite sheet of a wide, razor-sharp cold-white crescent sword slash arc swinging from top-left to bottom-right. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom): frames 1-2 thin nascent steel-white edge forming; frames 3-5 full sweeping crescent moon slash wave at peak intensity with pure white razor leading edge, icy pale cyan-blue inner body, and sharp wind-cutting pixel streaks trailing behind; frames 6-8 breaking apart into crisp fading icy pixel shards and thin air-cut lines. Hard pixel art edges, zero soft blur, no sword, no character, no grid lines. Isolated on a completely flat solid pure black background (#000000) for additive blending.
```

### 资产 V04｜炽焰附魔狂暴刀光（附魔 / 精英 / Boss 专用）

* **规格**：8 帧（`2×4`）｜`21:9 电影宽屏` ｜ `1K` ｜ `高` ｜ `x3`
* **用途**：主角弹反/完闪后 3 秒炽焰附魔斩、护炉大弟子重劈、守炉老宗师一/二阶段全套炎刃斩击。

```text
High-bit 2D pixel art combat VFX sprite sheet of a ferocious blazing fire-enchanted sword slash arc swinging from top-left to bottom-right. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom): frames 1-2 igniting bright ember trail; frames 3-5 massive sweeping crescent flame slash at peak fury with blinding white-yellow cutting core, vivid fiery ember-orange body, jagged curling dark-crimson flame tongues along the outer edge, and dense flying pixel sparks; frames 6-8 flames tearing apart into swirling dark-red embers and fading sparks. Crisp hard pixel art fire shapes, zero soft airbrush blur, no sword, no character, no grid lines. Isolated on a completely flat solid pure black background (#000000) for additive blending.
```

### 资产 V05｜极速突刺穿透气劲 / 居合拔刀闪

* **规格**：8 帧（`2×4`）｜`21:9 电影宽屏` ｜ `1K` ｜ `高` ｜ `x2–x3`
* **用途**：主角完闪派生回身拔刀突刺、居合处决横贯一闪、断戟守卫平刺、Boss 踏火贯刺（引擎可叠橙红偏色）。

```text
High-bit 2D pixel art combat VFX sprite sheet of a high-speed horizontal piercing sword thrust shockwave pointing strictly to the right. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom): frames 1-2 sharp compressed white-cyan energy needle forming on the left; frames 3-5 explosive elongated conical piercing lance beam shooting straight right with a blinding white tip, icy cyan-white speed lines, and tiny trailing sonic rings; frames 6-8 snapping into thin razor-sharp horizontal light streaks and vanishing. Crisp hard pixel art edges, zero soft blur, no weapon, no grid lines. Isolated on a completely flat solid pure black background (#000000) for additive blending.
```

---

## 三、拼刀打击反馈、地形火焰与虚影（6 张）

### 资产 V06｜进攻弹反 · 拼刀火星大爆发（Parry Clash）

* **规格**：8 帧（`2×4`）｜`21:9 电影宽屏` ｜ `1K` ｜ `高` ｜ `x3`
* **用途**：弹反成功瞬间叠在交锋点，配合 7 帧局部顿帧与 8px 强脉冲震屏。

```text
High-bit 2D pixel art combat VFX sprite sheet of an explosive metallic sword parry clash burst centered in each cell. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom): frame 1 blinding pure white impact star flash; frames 2-4 crisp expanding razor-thin pure white shockwave ring combined with a violent radial shower of sharp fiery orange-red and cold-white pixel sparks shooting outward in all directions; frames 5-8 shockwave ring breaking into dotted pixel segments as elongated fiery orange sparks arc outward and fade away. Crisp hard pixel art edges, zero soft blur, no weapons, no grid lines. Isolated on a completely flat solid pure black background (#000000) for additive blending.
```

### 资产 V07｜普攻受击 · 锐利斩击火花（Hit Spark）

* **规格**：8 帧（`2×4`）｜`21:9 电影宽屏` ｜ `1K` ｜ `高` ｜ `x2`
* **用途**：普通斩击命中敌人时叠加在受击点，方向利落不遮挡动作。

```text
High-bit 2D pixel art combat VFX sprite sheet of a crisp directional sword hit impact slash spark. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom): frames 1-2 sharp diagonal pure-white cutting flash line slicing across the center; frames 3-5 tight directional spray of fine bright white and pale ember-orange pixel sparks bursting outward along the cut angle; frames 6-8 crisp tiny sparks scattering and winking out. Hard pixel art edges, compact and clean, zero soft blur, no blood, no grid lines. Isolated on a completely flat solid pure black background (#000000) for additive blending.
```

### 资产 V08｜贴地火浪循环动画（Ground Fire Wave）

* **规格**：8 帧无缝循环（`2×4`）｜`21:9 电影宽屏` ｜ `1K` ｜ `高` ｜ `x3`
* **用途**：护炉大弟子与守炉老宗师的贴地火浪投射物（向右奔袭，左向由引擎 `flip_h` 镜像），逼迫玩家起跳躲避。

```text
High-bit 2D pixel art combat VFX sprite sheet of a low-hugging ground fire wave surging rapidly to the right. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a smooth seamless looping projectile animation: a fierce curling crest of pixel flames leaning forward on the right front edge with a low trailing tail of burning embers stretching left along a flat horizontal bottom baseline. Vivid white-yellow hot base, blazing ember-orange body, and jagged dark-crimson flame tips with tiny rising pixel sparks. Crisp hard pixel art fire shapes, zero soft blur, no ground stones, no grid lines. Isolated on a completely flat solid pure black background (#000000) for additive blending.
```

### 资产 V09｜爆燃冲击火柱 / 火环爆发（Eruption Blast）

* **规格**：8 帧（`2×4`）｜`21:9 电影宽屏` ｜ `1K` ｜ `高` ｜ `x3`
* **用途**：Boss 50% 血转场插地爆燃、二阶段跃空焚寂斩落地爆炎、以及过场 2 切入实机的全屏火浪遮罩。

```text
High-bit 2D pixel art combat VFX sprite sheet of a massive volcanic ground fire eruption burst rising from a flat bottom baseline. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom): frames 1-2 blinding white-orange core flash erupting from the bottom center; frames 3-5 towering violent pillar and wide sweeping lateral waves of raging pixel flames exploding upward and outward in layered white-yellow, vivid ember-orange, and deep dark-crimson jagged tongues with flying sparks; frames 6-8 billowing flame mass breaking apart upward into curling dark-red embers and fading sparks. Crisp hard pixel art fire shapes, zero soft blur, no smoke, no grid lines. Isolated on a completely flat solid pure black background (#000000) for additive blending.
```

### 资产 V10｜完美闪避 · 虚影烟雾炸散（Phantom Decoy Burst）

* **规格**：8 帧（`2×4`）｜`21:9 电影宽屏` ｜ `1K` ｜ `高` ｜ `x2–x3`
* **用途**：完美闪避触发时，原地发光虚影承受敌人挥砍瞬间炸开的灵烟溃散特效。

```text
High-bit 2D pixel art combat VFX sprite sheet of a ghostly phantom decoy dissipating into luminous mist upon being struck. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom): frames 1-2 bright cold cyan-white spectral burst flashing at the center; frames 3-5 stylized curling pixel art wisps of glowing icy cyan-blue and pale steel-white spirit smoke expanding rapidly outward with tiny shattering light motes; frames 6-8 swirling thin pixel mist ribbons breaking apart into fine floating cyan-white dots and vanishing. Crisp hard pixel art smoke shapes, zero soft airbrush blur, no solid character, no grid lines. Isolated on a completely flat solid pure black background (#000000) for additive blending.
```

### 资产 V11｜重斩 / 急停 · 雨夜溅水浪与水花（Rain Puddle Splash）

* **规格**：8 帧（`2×4`）｜`21:9 电影宽屏` ｜ `1K` ｜ `高` ｜ `x2`
* **用途**：贴地触发，供主角重斩 3 段、高速急停刹步及 Boss 砸地时溅起冷白雨夜水花（免抠绿幕）。

```text
High-bit 2D pixel art combat VFX sprite sheet of a sharp directional rain puddle water splash bursting upward and slightly backward from a flat horizontal ground baseline. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom): frames 1-2 crisp white-cyan water impact crest erupting from the bottom; frames 3-5 dynamic spraying arc of sharp icy cold-white and pale slate-cyan pixel water droplets and splashing foam blades; frames 6-8 fine pixel droplets scattering outward and falling away cleanly. Crisp hard pixel art edges, zero soft blur, no ground floor, no grid lines. Isolated on a completely flat solid pure black background (#000000) for additive blending.
```

---

## 批量导入 Godot 4 验收清单

- [ ] **纯黑底检测**：用取色器检查所有 11 张图的角落背景，确保为纯黑 `#000000`（若轻微发灰导致 `Add` 叠加出现微弱暗框，可在 Godot 4 简单 Shader 中加一句 `col.rgb = max(col.rgb - 0.05, 0.0);` 一键滤除）。
- [ ] **预警区分度**：`V01`（正十字冷白）与 `V02`（X 形猩红焰）在余光中能 0.1 秒分辨，绝不混淆。
- [ ] **无穿帮杂物**：所有刀光和火星图里均未混入多余的刀柄、地面或人物轮廓。
