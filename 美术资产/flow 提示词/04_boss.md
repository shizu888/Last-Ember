# 《熄烬》美术资产提示词文档 · 子项目 04：关底 Boss「守炉老宗师」全套精灵表

> **定位**：关底 Boss「守炉老宗师」的完整一阶段、二阶段与结局定格动作精灵表（共 17 张，涵盖 14 张 8 帧常规/招式表 + 3 张 12 帧重头演出表）。
> **核心前提**：生成本子项目每一张图时，**必须垫入子项目 01 的老宗师三视图 `REF_B_Boss_3View.png`** 作为唯一角色锚点。

## Flow（Nano Banana 3）统一生成参数规范

| 参数项 | 锁定配置 | 说明 |
| :--- | :--- | :--- |
| **垫图参考** | **`REF_B_Boss_3View.png`** | 锁死灰白披散长发、焦黑暗红残袍、缠布伤疤小臂与宽大暗铁重刀 |
| **生成模型** | **`Nano Banana 3`** | 全程锁定同一模型，保证像素颗粒度与主角、小怪一致 |
| **分辨率** | **固定 `1K`** | 兼顾清晰度与每日生成额度 |
| **思考等级** | **推荐 `高`（深入透彻）** | 极大降低宽大长袍、披散白发与重刀在多帧宫格中的结构漂移 |
| **单次数量** | **最多 `x3`** | `x3` 代表单次点击重复生成 3 次（一次性抽 3 次卡）；常规待机/移动可先用 `x2` |
| **画幅比例** | **8 帧选 `21:9` / 12 帧选 `4:3`** | `2×4` 宫格用 `21:9` 电影宽屏（`16:9` 下长刀容易压到邻帧）；`3×4` 重头演出用 `4:3` 电视比例 |

## 全套动作统一红线

1. **纯右侧身视角**：全部动作严格 90° 纯正右侧身（面朝右），左向由 Godot 4 `flip_h` 镜像。
2. **一/二阶段刀身与特效分离**：除 `B17` 为**齐腰斩断的半截残刀**外，其余 16 张均画完整暗红烧铁重刀（仅保留刀身物理裂纹质感，**严禁生成外部熊熊烈火、刀光拖尾、火环或红白预警光**，特效统一由引擎 Shader + 子项目 06 纯黑底 `Add` 贴片叠加）。
3. **两阶段姿态大区分**：一阶段动作强调**沉稳、厚重、大开大合的宗师法度**；二阶段「绝命五连乱舞」彻底独立绘制，改为**压低身形、披头散发、孤注一掷的狂暴快斩**。
4. **纯绿底零阴影**：统一 `#00FF00` 纯亮绿幕背景，无地面投影、无网格黑线、无序号文字。

---

## 一、基础移动与战斗反馈（4 张）

### 资产 B01｜待机持刀（Idle）

* **规格**：8 帧无缝循环（`2×4`）｜`21:9` ｜ `1K` ｜ `高` ｜ `x2–x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a smooth seamless imposing breathing idle loop. Tall gaunt figure in fire-scorched charcoal-black wide robes with dried dark-crimson tattered hems, gripping his heavy oversized cracked dark-iron long sword in a low grounded master stance. Heavy chest breathing motion with his long wild gray-white hair and ragged robes rippling continuously in the rainstorm wind across all 8 frames. Consistent character scale and foot baseline. Crisp pixel edges, hard pixel shading, no glowing fire effects, no motion blur, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B02｜疾步压进（Dash Forward）

* **规格**：8 帧无缝循环（`2×4`）｜`21:9` ｜ `1K` ｜ `高` ｜ `x2–x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a smooth seamless heavy advancing dash stride. Leaning forward with oppressive martial arts momentum, trailing his heavy oversized dark-iron long sword diagonally behind him, long wild gray-white hair and scorched dark-crimson robes streaming fiercely backward. Consistent character scale across all 8 frames. Crisp pixel edges, no fire trails, no motion blur, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B03｜轻步后撤（Backstep）

* **规格**：8 帧（`2×4`）｜`21:9` ｜ `1K` ｜ `高` ｜ `x2` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a swift agile backward evade hop: frames 1-2 pushing off his front foot while holding his heavy dark-iron long sword horizontally across his chest defensively; frames 3-5 gliding swiftly backward just above the ground with white hair and tattered robes whipping forward; frames 6-8 landing firmly in a coiled counter-ready stance. Consistent character scale. Crisp pixel edges, no glowing effects, no motion blur, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B04｜被弹反大硬直（Parried Stagger）

* **规格**：8 帧（`2×4`）｜`21:9` ｜ `1K` ｜ `高` ｜ `x2–x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a dramatic heavy parry-deflected stagger animation: frames 1-3 his heavy dark-iron long sword violently knocked upward and wide open as his torso jolts backward off-balance, exposing his chest; frames 4-6 sliding backward on his heels with wild gray-white hair flung back; frames 7-8 forcefully planting his foot to regain his grim master stance. Consistent character scale and foot baseline. Crisp pixel edges, no sparks, no glowing effects, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

---

## 二、一阶段核心套路：沉稳宗师法度（6 张）

### 资产 B05｜赤烬三连斩 · 第 1 斩（白金光）

* **规格**：8 帧（`2×4`）｜`21:9` ｜ `1K` ｜ `高` ｜ `x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a disciplined, heavy first-hit diagonal sword cleave: frames 1-3 deliberate grandmaster wind-up twisting his waist and drawing his heavy oversized dark-iron sword far back over his shoulder; frames 4-5 stepping forward heavily into a commanding wide downward diagonal cleave; frames 6-8 powerful follow-through with tattered dark robes sweeping around. Physical solid dark-iron blade only, NO glowing slash arcs, NO fire effects, no motion blur. Consistent character scale and foot baseline. Crisp pixel edges, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B06｜赤烬三连斩 · 第 2 斩（白金光）

* **规格**：8 帧（`2×4`）｜`21:9` ｜ `1K` ｜ `高` ｜ `x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a seamless second-hit reverse upward-horizontal heavy sword sweep: frames 1-2 coiling low from the end of a downward cut; frames 3-5 surging forward and whipping his heavy dark-iron long sword upward and across in a fierce reverse slash; frames 6-8 wide follow-through with gray-white hair and wide sleeves flaring dynamically. Physical solid dark-iron blade only, NO glowing trails, NO fire effects, no motion blur. Consistent character scale and foot baseline. Crisp pixel edges, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B07｜赤烬三连斩 · 第 3 斩（白金光）

* **规格**：8 帧（`2×4`）｜`21:9` ｜ `1K` ｜ `高` ｜ `x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a delayed-rhythm third-hit overhead crushing cleave: frames 1-3 stepping in and lifting his heavy dark-iron long sword high overhead with both hands, holding a brief ominous pause; frames 4-5 slamming the massive blade straight down in a devastating vertical cleave; frames 6-8 heavy impact recoil near the ground and rising calmly back to stance. Physical solid dark-iron blade only, NO glowing trails, NO dust clouds, no motion blur. Consistent character scale and foot baseline. Crisp pixel edges, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B08｜踏火贯刺（猩红光）

* **规格**：8 帧（`2×4`）｜`21:9` ｜ `1K` ｜ `高` ｜ `x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a lethal straight piercing lunge thrust: frames 1-3 dropping into an ultra-low sprinter crouch, tucking the hilt of his heavy dark-iron sword tightly at his waist with the blade aimed straight ahead; frames 4-5 exploding horizontally forward in a full-extension piercing sword thrust; frames 6-8 sharp braking halt with tattered robes snapping forward and retracting the blade. Physical solid dark-iron blade only, NO red glow, NO fire trails, no motion blur. Consistent character scale and foot baseline. Crisp pixel edges, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B09｜裂地余焰（Ground Slam）

* **规格**：8 帧（`2×4`）｜`21:9` ｜ `1K` ｜ `高` ｜ `x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a ground-shattering vertical sword slam: frames 1-2 raising his heavy dark-iron long sword straight above his head with both scarred hands; frames 3-5 driving the blade vertically downward to smash deep into the ground directly in front of him; frames 6-8 bracing against the shockwave recoil, then wrenching the heavy blade back out of the stone. Physical solid dark-iron blade only, NO fire waves, NO cracks, NO glowing effects, no motion blur. Consistent character scale and foot baseline. Crisp pixel edges, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B10｜防贪刀 · 架刀反斩（Guard Counter）

* **规格**：8 帧（`2×4`）｜`21:9` ｜ `1K` ｜ `高` ｜ `x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a quick close-range defensive parry into instant counter-slash: frames 1-2 snapping his heavy dark-iron sword upright vertically in front of his body to block and deflect an incoming blow; frames 3-5 immediately pivoting his wrists from the block into a fast, ruthless close-range horizontal riposte slash; frames 6-8 crisp recovery into ready stance. Physical solid dark-iron blade only, NO sparks, NO glowing arcs, no motion blur. Consistent character scale and foot baseline. Crisp pixel edges, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

---

## 三、二阶段爆燃、独立狂暴连招与结局演出（7 张）

### 资产 B11｜50% 血转场 · 插地爆燃（Phase 2 Transition · 12 帧重头演出）

* **规格**：12 帧高流畅度（`3×4`）｜`4:3 电视` ｜ `1K` ｜ `高` ｜ `x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 3 rows by 4 columns grid (12 frames total, reading left to right, top to bottom) showing a dramatic phase-two power-up transition: frames 1-3 gripping his heavy dark-iron sword with both hands and plunging it vertically deep into the ground before him; frames 4-7 crouching over the planted hilt then throwing his head back in a silent tragic roar as an unseen updraft violently blasts his long wild gray-white hair and tattered dark-crimson robes straight upward; frames 8-12 fiercely yanking the heavy blade out of the ground and dropping into a berserk, desperate low combat posture. Physical body and solid sword only, NO fire rings, NO flames, NO glowing aura, no motion blur. Consistent character scale across all 12 frames. Crisp pixel edges, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B12｜绝命五连乱舞 · 第 1 & 2 斩（二阶段独立狂暴双连平削 · 白金光）

* **规格**：8 帧（`2×4`：第 1 行 4 帧低身狂躁正手平削，第 2 行 4 帧无缝反手疾掠）｜`21:9` ｜ `1K` ｜ `高` ｜ `x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a frantic, berserk phase-two double horizontal flurry completely distinct from heavy vertical chops: top row (frames 1-4) hunched ultra-low, surging forward wildly with a blistering fast forehand horizontal slash across chest height; bottom row (frames 5-8) without pausing, snapping his torso back the other way in a ferocious backhand horizontal cross-slash, long gray-white hair whipping frantically across his face. Physical solid dark-iron blade only, NO glowing trails, NO fire effects, no motion blur. Consistent character scale and foot baseline. Crisp pixel edges, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B13｜绝命五连乱舞 · 第 3 & 4 斩（二阶段独立旋身逆撩 + 360° 回旋扫 · 白金光）

* **规格**：8 帧（`2×4`：第 1 行 4 帧低身逆向斜上撩斩，第 2 行 4 帧借惯性 360° 狂乱旋身横扫）｜`21:9` ｜ `1K` ｜ `高` ｜ `x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing the relentless 3rd and 4th hits of a desperate berserk sword flurry: top row (frames 1-4) lunging low and ripping his heavy dark-iron sword sharply upward in a savage rising diagonal uppercut slash; bottom row (frames 5-8) spinning his entire body in a full 360-degree whirling cyclone slash using the upward momentum, tattered dark-crimson robes and long gray-white hair flaring out in a wild horizontal arc. Physical solid dark-iron blade only, NO glowing arcs, NO fire effects, no motion blur. Consistent character scale and foot baseline. Crisp pixel edges, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B14｜绝命五连乱舞 · 第 5 斩（二阶段独立舍身腾身重劈终结 · 白金光）

* **规格**：8 帧（`2×4`）｜`21:9` ｜ `1K` ｜ `高` ｜ `x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing the desperate 5th-hit all-or-nothing finishing cleave: frames 1-3 throwing his entire body forward in a reckless short-hop lunge while heaving his heavy dark-iron sword high overhead with both trembling hands; frames 4-5 crashing down with every ounce of remaining strength in a crushing downward slam cleave; frames 6-8 deeply overextended forward, blade resting low near the ground, shoulders slumping slightly from exhaustion. Physical solid dark-iron blade only, NO glowing trails, NO dust, no motion blur. Consistent character scale and foot baseline. Crisp pixel edges, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B15｜跃空焚寂斩（猩红光 · 12 帧重头演出）

* **规格**：12 帧高流畅度（`3×4`）｜`4:3 电视` ｜ `1K` ｜ `高` ｜ `x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 3 rows by 4 columns grid (12 frames total, reading left to right, top to bottom) showing a cinematic airborne plunging execution slash: frames 1-2 deep coiled crouch; frames 3-5 explosive high leap upward into the air with his scorched wide dark robes spreading out like tattered wings; frames 6-7 mid-air apex freeze holding his heavy dark-iron sword raised high overhead with both hands; frames 8-10 plummeting diagonally downward at a steep angle into a thunderous ground-cleaving slam; frames 11-12 deep landing impact recoil with long white hair cascading forward. Physical solid dark-iron blade only, NO red glow, NO fire trails, NO shockwaves, no motion blur. Consistent character scale across all 12 frames. Crisp pixel edges, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B16｜大招后 · 握刀颤抖喘息（Exhausted Tremble · 0.6s 破绽细节）

* **规格**：8 帧循环（`2×4`）｜`21:9` ｜ `1K` ｜ `高` ｜ `x2–x3` ｜ **垫图**：`REF_B`

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 2 rows by 4 columns grid (8 frames total, reading left to right, top to bottom) showing a tragic, vulnerable exhausted recovery loop: hunched forward in fatigue, resting the tip of his heavy dark-iron long sword lightly against the ground for support, both scarred hands visibly trembling on the hilt, shoulders heaving heavily with ragged breathing, long gray-white hair hanging down over his shadowed face. Consistent character scale and foot baseline across all 8 frames. Crisp pixel edges, no glowing effects, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

### 资产 B17｜终结 · 跪地扶断刀不倒（Ending Defeat · 12 帧结局定格）

* **规格**：12 帧高流畅度（`3×4`）｜`4:3 电视` ｜ `1K` ｜ `高` ｜ `x3` ｜ **垫图**：`REF_B`
* **关键细节**：此表中的重刀**必须是被斩断的半截残刀**，与 Flow 过场 3 的断刃特写无缝衔接；最后 2 帧作为结局实机永久定格，至死不倒。

```text
High-bit 2D pixel art game sprite sheet of the elderly dark wuxia grandmaster boss from the reference image, strictly right-facing side profile view. Arranged in an evenly spaced 3 rows by 4 columns grid (12 frames total, reading left to right, top to bottom) showing a solemn tragic final defeat animation where his sword has been snapped cleanly in half: frames 1-3 staggering backward holding only the jagged broken half-blade of his dark-iron sword; frames 4-6 collapsing heavily onto one knee while jamming the jagged broken half-blade upright into the ground to prop himself up; frames 7-9 refusing to fall flat, gripping the broken hilt tightly with both scarred hands as his strength fades; frames 10-12 slowly bowing his head completely, long gray-white hair draping downward, remaining frozen kneeling upright in dignified death. Consistent character scale and foot baseline across all 12 frames. Crisp pixel edges, no blood, no glowing fire, no grid lines. Isolated on a completely flat solid bright green background (#00FF00), zero ground shadows.
```

---

## 批量导入 Godot 4 验收清单

- [ ] **阶段区分度**：`B05–B07`（一阶段沉稳重劈）与 `B12–B14`（二阶段低身狂乱平削/旋身扫）动作剪影截然不同，玩家进二阶段能瞬间感受到节奏突变。
- [ ] **12 帧重头戏连贯性**：检查 `B11`、`B15`、`B17` 三张 `3×4` 宫格，确保第 3 行人物没有缩水或变形。
- [ ] **断刀闭环**：`B17` 中老宗师手中的武器确认为**半截断裂残刀**，且最后定格帧为**单膝跪地扶刀不倒**。
