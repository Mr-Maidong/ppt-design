> **DSH 适配说明**：本文件沿用 SenseNova 演示套件的设计/质量规范。工具名以 `references/dsh-tool-contract.md` 为准：`inspect_images` 即 DSH 的 `read_image`，`sub_agent` 即 `subagent`，`get_skill` 即 `skill`；图片生成能力按 `references/image-generation.md` 检查当前工具与配置，可用时按生图流程处理，不可用时按“用户附件 / 真实检索 / 非位图表达”处理。文中“Box-Agent 静态新建”即本技能默认的连续制作流程（主 Agent 制作与验收、可按需委派）；“其他环境”分支不适用于本技能。命令中的 `python` 一律替换为 `<SKILL_ROOT>/scripts/py`。

# 版式范例库(.slide-body 内的可复用骨架)

本文件是页型索引，不是模板全集。**先读 §0 判断信息关系**，再从目录定位页型，只读命中的一个骨架；复杂概念图再补读 §9.1–9.18。给**难版式 / 高频版式**各一段最小骨架,统一对齐与防溢出。规则:

- 这些都嵌在 **`.slide-body`** 里,**框架(`.slide-title` / `.slide-footer` / 页码 / 边距)不动**;
- **只引 `base.css` 的 token**(颜色 / 间距 / 字号),不写裸 hex;
- Story 先在 `outline.md` 的「页面表达」里按**主导信息关系**选定版式家族与图形语法；Standard 再在 `plan/slide_NN.md` 的「版式」行点名具体骨架并说明改造理由。可以换同类骨架、调整比例和密度，不能换掉关系语法；相邻两页不要无理由复用同一骨架。
- 有对应骨架的页型优先借用其对齐 / 等距 / 防溢出原则,但按本 case 的内容密度、视觉媒介、图片比例、图表复杂度改造,别原样照抄(尤其时间轴)。

> 这些是结构起点,不是死板模板。若原骨架导致图片/Canvas/图表过小、大片死白、标签撞、底部溢出,必须调整比例 / 分栏 / 画布 / 图例位置,但保持对齐 / 等距 / 不溢出的底线。

## 0. 版式选择：先判断关系，再选版式（Story 大纲阶段执行）

> 版式是信息关系的图形化，不是装饰模板。先问“这一页要让观众看懂哪种关系”，再选版式；不要先挑一个好看的版式，再把内容塞进去。参考 Tosea《PPT 排版布局怎么选：14 种版式覆盖 90% 的幻灯片》（https://tosea.ai/zh/blog/powerpoint-layout-patterns-complete-guide ，2026-12-22 读取）；以下按本技能的中文画布、真实证据和无界面复刻约束改写。该来源只用于版式方法，不作为内容或事实依据；事实仍以用户材料和 Research 为准。

**先回答五个问题：**

1. 顺序重要吗？
2. 各项内容是平级、有层级，还是有因果关系？
3. 观众是在比较几个备选方案吗？
4. 有没有一个结论值得占据大半个页面？
5. 观众需要仔细核对精确数据吗？

**一个内容页只能有一个主导关系。** 如果一页同时要讲趋势、原因和措施，那是三页：趋势用图表，原因用因果图，措施用并列卡片或流程。不要用一张更复杂的图把三件事硬压在一起。选不出合适版式，通常不是版式库不够，而是这页承担了多个任务。封面 / 章节 / 结尾等特殊页按 `design-rules.md` 的特殊页系统确定识别、氛围和章节动作，不强行套关系图，但仍只保留一个视觉焦点。

| 主导信息关系 | 首选版式 | 图形 / 媒介 | 适用场景 | 边界与常见误用 |
| --- | --- | --- | --- | --- |
| 一个核心结论 | 主结论页 / 大数字页 | 结论标题 + 一个支撑视觉（大数字、图表、机制图或实物图）；数字带定义与比较基线 | 建议、结果、关键指标 | 不要用“营收分析”这类主题标签当标题；不要三个结论都抢主位 |
| 两个备选 / 现状 vs 目标 | 双栏对比 / 前后对比 | 两栏平行维度表，或前后状态并置 | 产品、方案、情景、目标状态 | 两栏维度、顺序和深度必须平行；超过 5–6 个维度改用表格 |
| 3–6 个平级观点 | 卡片网格 / 多栏 | 每卡标题 + 说明 + 一个视觉提示；用间距分组 | 支柱、发现、功能、风险 | 超过 6 项不要堆成卡片墙；少于 3 项优先主结论页或双栏 |
| 按日历时间发生的事件 | 时间轴 | 真实日期刻度；节点按时间比例或明确标为阶段序列 | 里程碑、阶段、事件 | 间距与实际时长不成比例却装成时间轴会误导；等距阶段序列可改用流程图 |
| 有先后顺序但不依赖日历时间 | 流程图 / 步骤箭头 / 逻辑树 | 步骤 + 方向箭头；关键分支只强调一处 | 方法、审批、实施步骤、流程 | 轴代表顺序而非时间；不要用时间轴伪装流程 |
| 周期、闭环、反馈 | 循环图 / U 形回路 | 3–6 个节点沿环排列，最后一环回到起点 | 复盘闭环、周期运营、反馈机制 | 有终点的流程不能用循环；循环箭头没有回到起点就是装饰 |
| 持续时长、并行与依赖 | 甘特图 | 横轴为时间，条形长度表示时长，多行叠放表示并行 | 项目计划、并行工作、依赖 | 只有日期点、没有时长或并行关系时不要用；时间轴表达不了并行 |
| 一个明确问题、多种成因 | 鱼骨图 | 问题在鱼头，4–6 类成因，具体可核查因素，标出 2–3 个待验证假设 | 质量故障、客户流失、运营延误、异常分析 | 问题不可衡量、分支只是重复问题、没有落到假设，就不是分析 |
| 相互牵动的目标 / 能力链 | 战略地图 | 能力 → 行动 → 成效 → 目标的有向链路，每条箭头可解释 | 战略解码、能力建设、目标体系 | 箭头没有因果关系就是假图；彼此独立的举措改用支柱页或卡片网格 |
| 与核心目标的距离 / 优先级 | 靶心图 | 中心语义明确，环层表示优先级、匹配度、成熟度或风险敞口 | 优先级、方案匹配、成熟度、风险 | 距离不表示时间；没有定义中心或环层含义就不要画靶心 |
| 层级、包含、累积或支撑 | 层级图 / 阶梯图 / 金字塔 | 组织汇报、分类包含、逐级累加、底层支撑上层 | 组织架构、分类体系、价值桥、成熟度 | 金字塔不是数量漏斗；不要把“逐级缩小”画成金字塔 |
| 逐级缩小的数量 | 漏斗 | 每层宽度与数量大致成比例，标层名、数值和转化率 | 转化、筛选、流失 | 各阶段不递减就改用流程图；宽度与数据无关就只是装饰 |
| 两个变量 / 象限分析 | 2×2 矩阵 / 四象限 | 两条有名称、连续且独立的轴；按同一种定位单位如实摆放 | 组合分析、方案归类、优先级 | 两轴相关或都衡量同一件事，所有点会挤在对角线；不要为了填满而硬放 |
| 一个中心想法向外发散 | 放射图 / 中心辐射图 | 中心 1 个，一级分支 3–6 个；分支之间平级且独立 | 平台、生态、主题地图 | 分支会互相影响时用战略地图；普通步骤用流程图 |
| 定量证据 | 图表 / 表格 / 仪表盘 | 趋势、差距、分布用图表；精确可核对值用表格；必须并读的指标才用仪表盘 | 数值、趋势、比率、差异 | 仪表盘不能因为“有几个指标”就上；图表标题写结论，不写数据名 |
| 空间位置 / 点位关系 | 地图 / 坐标图 | 真实或明确示意的底图 + 点位、坐标、图例；地理重要时用真实地图 | 基地、场地、区域、路线 | 不要用假地图冒充真实地理位置；不要虚构精度；非地理坐标要说明坐标含义 |
| 场景、实物或人物证据 | 满幅图 / 左文右图 / 去背主体 | 真实素材优先；生成图只作概念/氛围并标“画面示意” | 现场、设备、产品、人物、案例 | 不能把生成图冒充现场证据；人物身份要紧时必须用真实照片 |
| 产品功能 / 机制 | 功能叙事：2–4 条功能论点 + 一个代表性局部 | 一个局部界面/成品件/机制图或实物图，不铺整屏 UI | 产品特色、能力介绍、方案说明 | 不把 tab、筛选、表头、分页或整屏 dashboard 搬上屏；不用无关运行 KPI 填充 |

> 版式名称是判断语言，不是必须照抄的模板。具体骨架见本文件 §1–§9；主结论页可借 §2 数字行或 §8 hero，对比见 §3，卡片网格见 §3.5，流程见 §4，时间轴见 §1，概念图见 §9。

**选择纪律：**

- 先判关系，再看审美。版式再好看，只要它暗示了内容不存在的关系，就是错版式。
- 一个内容页只允许一种主导语法。第二种关系只能作为从属证据或注脚；两种以上就拆页、删支线，或在用户页数约束内合并低价值内容。特殊页按特殊页系统单独判断。
- 拿不准时默认“主结论页 + 一个支撑视觉”。它最难用错，也会逼出这页唯一的要点；鱼骨图的问题陈述一弱，整页就会失效。
- 框架（SWOT、PEST、SMART、5W1H）不是版式本身，只是容器。每格必须有具体论断和证据，最后要有跨格结论；空格、套话和“为了完整”凑出的象限不算分析。
- 可读性优先于图形复杂度：标题写结论、阅读路径清楚、同类信息同款式、正文不缩到看不清。放不下时先删内容、拆页或换更简单的关系，不缩字号。

**错配信号（出现就回退重选）：**

- 图里每个箭头都要靠口头解释才能成立，或连线没有方向、端点。
- 矩阵两条轴可以互换、其实衡量同一件事，或条目不敢放进“不好看”的象限。
- 漏斗不递减；循环没有回到起点；甘特图没有时长或并行；鱼骨图的问题不是可衡量现象。
- 靶心的中心没有定义，或把时间顺序画成离中心的远近。
- 同一页同时出现流程箭头、矩阵、时间轴和卡片墙，观众不知道该读哪种语法。
- 选复杂图只是因为“看起来高级”，而不是因为内容确实有这种关系。

## 目录

- 1. 时间轴 / 里程碑
- 2. 数字指标行
- 3. 左右对比
- 3.5 卡片网格（3–6 个平级项）
- 4. 流程 / 逻辑树
- 5. 左文右图 / 左图右文
- 5.5 多人 / 主创介绍
- 6. 引文 / 金句
- 7. 满图封面 / 章节页
- 8. 破格 hero / 焦点页
- 9. 概念图：媒介选择、Canvas 骨架、架构、关系网络、路线图、雷达、对比、漏斗、循环、金字塔、图片式概念图、小型 SVG 与序号 / 功能点装饰、2×2 矩阵、鱼骨图、战略地图、靶心图、甘特图、分析框架页

---

## 1. 时间轴 / 里程碑(timeline)

护栏:**统一轴线**(横或竖,全页一致);节点按真实日历时间比例分布，或明确标为“阶段序列”才用等距；每节点「阶段名 + 时间/里程碑 + 产出」三件套对齐，节点 **3–6 个**(更多就拆页或改阶段)。步骤间距与实际时长不成比例却装成时间轴会误导，改用流程图或甘特图。

> 下面的等距栅格骨架只适合“阶段序列”或时间间隔相等的里程碑；真实日期不等距时，按时间比例布置节点，或改用流程图 / 甘特图。

```html
<div class="tl">
  <div class="tl-node">
    <div class="tl-when accent">2021</div>
    <div class="tl-dot"></div>
    <div class="tl-name">阶段名</div>
    <div class="tl-desc muted">这一阶段的产出 / 一句话</div>
  </div>
  <!-- 再重复 2–5 个 tl-node(连首个共 3–6 个) -->
</div>
<style>
.tl{ display:grid; grid-auto-flow:column; grid-auto-columns:1fr; align-items:start; gap:var(--gutter);
     position:relative; }
.tl::before{ content:""; position:absolute; left:0; right:0; top:64px; height:2px; background:var(--line); } /* 统一轴线 */
.tl-node{ display:grid; grid-template-rows:auto 24px auto auto; gap:8px; text-align:center; }
.tl-when{ font-size:var(--fs-h2); font-weight:700; }
.tl-dot{ width:14px; height:14px; border-radius:50%; background:var(--accent); justify-self:center; }
.tl-name{ font-weight:600; }
</style>
```

---

## 2. 数字指标行(KPI row)—— 一排关键数字,**不是卡片堆叠**

```html
<div class="kpi-row">
  <div><div class="kpi-num accent"><span class="num">68<span class="unit">%</span></span></div><div class="muted">指标说明</div></div>
  <div><div class="kpi-num"><span class="num">3.2<span class="unit">×</span></span></div><div class="muted">指标说明</div></div>
  <div><div class="kpi-num"><span class="num">4.1<span class="unit">亿元</span></span></div><div class="muted">指标说明</div></div>
</div>
<style>
.kpi-num{ font-size:var(--fs-display); line-height:1; }
</style>
```
（`.kpi-row`/`.num`/`.unit` 都已在 base.css。**数字 + 单位用 `<span class="num">数字<span class="unit">单位</span></span>`——单位自动降到 0.5× 数字、不抢戏**;数字用 `--fs-display`/`--fs-title`,说明用 `--fs-caption`,别都一样大。**一排里只一个数字染 `accent` 当头条**,其余中性色。）

---

## 3. 左右对比(two-col compare)—— 统一维度并列

```html
<div class="grid-2">
  <div class="panel"><h3 class="accent">方案 A</h3><ul>…</ul></div>
  <div class="panel"><h3 class="muted">方案 B</h3><ul>…</ul></div>
</div>
```
对比项**逐行对齐**(两栏同结构、同顺序);差异处用 `--accent` 点出,别两栏都铺满弱化重点。

---

## 3.5 卡片网格(3–6 个平级项)

只用于**逻辑权重相当**的 3–6 项；每卡保持同一结构：短标题 + 一段说明 + 一个视觉提示，卡片之间留出清楚间距，靠邻近性分组，不靠厚边框。默认使用无边框、极浅同色系渐变和轻软阴影（见 `base.css` 的 `.panel` 与 `design-rules.md §1`）。

```html
<div class="grid-3">
  <div class="panel"><h3>规则配置</h3><p class="muted">一句话说明这项能力解决什么。</p></div>
  <div class="panel"><h3>场景编辑</h3><p class="muted">一句话说明这项能力解决什么。</p></div>
  <div class="panel"><h3>过程记录</h3><p class="muted">一句话说明这项能力解决什么。</p></div>
</div>
```

护栏：超过 6 项不要堆成墙，提炼最重要的 3 项或拆页；少于 3 项优先主结论页或双栏；卡片不是容器越多越好，标题 / 说明 / 视觉提示必须同层级对齐。

---

## 4. 流程 / 逻辑树(process / logic)

流程的轴代表**先后顺序**，不是日历时间。第三步跟在第二步之后，可能隔一天，也可能隔一个季度；有持续时长或并行关系时改用甘特图。

```html
<div class="flow">
  <div class="step"><span class="idx accent">01</span><div>步骤一</div></div>
  <div class="arrow" aria-hidden="true"><svg viewBox="0 0 16 14" fill="none" aria-hidden="true"><path d="M5 3L10 7L5 11" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg></div>
  <div class="step"><span class="idx accent">02</span><div>步骤二</div></div>
  <div class="arrow" aria-hidden="true"><svg viewBox="0 0 16 14" fill="none" aria-hidden="true"><path d="M5 3L10 7L5 11" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg></div>
  <div class="step"><span class="idx accent">03</span><div>步骤三</div></div>
</div>
<style>
.flow{ display:flex; align-items:stretch; gap:var(--gutter); }
.step{ flex:1; background:linear-gradient(180deg,var(--panel-hi),var(--panel)); border:0; border-radius:var(--radius); padding:24px; box-shadow:var(--shadow-card); }
.idx{ font-size:var(--fs-h2); font-weight:800; display:block; margin-bottom:8px; }
/* 箭头用实际 DOM 里的小型 SVG，不用裸 `→` 字符；居中到卡片整体高度中线 */
.arrow{ flex:0 0 28px; align-self:center; display:flex; align-items:center; justify-content:center; color:var(--accent); }
.arrow svg{ display:block; width:16px; height:14px; }
.arrow svg path{ stroke:currentColor; }
</style>
```

**轴式阶段流程（阶段挂在一条顺序轴上）**：轴在节点上方时，轴线、节点圆心和箭头中心必须共用一条中心线；箭头用实际 DOM 里的小型 SVG chevron（12–16px、2px stroke），放在相邻节点连线的中点，离节点至少留 12px；轴只连接首末节点，不穿到最后一个阶段的内容区。阶段用等分 grid + `column-gap` 定位，箭头由独立实际节点绝对定位在节点区间中点；不要给箭头单独塞一个文本列，也不要用裸 `→` 字符代替，否则字体度量会让箭头浮高 / 浮低。

**PPTX 导出注意**：箭头要用实际 DOM 节点里的小型内联 SVG，不要只靠无背景的 `::before` / `::after` 边框（无背景的伪元素会被导出器跳过，箭头会在 PPTX 里消失）；SVG 路径的 `stroke` 用 CSS 设置（`stroke: currentColor`），不要在 `<path>` 元素上写死 `stroke="currentColor"`，否则 `inlineSvgStyles` 会跳过显式属性，导出后可能变成黑色。导出后仍要复看 PPTX 转图。 

---

## 5. 左文右图 / 左图右文(split-media)

```html
<div class="split-media">
  <div><h2>论点标题</h2><p class="muted">论据 / 说明,短句。</p></div>
  <img class="img-cover" src="../assets/img_03.png" style="height:520px; border-radius:12px; --img-focus-x:62%; --img-focus-y:42%;"><!-- 焦点值来自 crop_contract；src 用规划回填的真实路径 -->
</div>
```
（`.split-media` 已在 base.css。只有 `crop_contract` 允许裁背景时才用 `.img-cover`，并通过 `--img-focus-x/y` 对准主体；关键主体必须完整或比例差距大时用 `.img-contain` / 调整槽位，别拉伸或硬裁。）

### 5.5 多人 / 主创介绍（portrait ensemble）

人物身份本身是页面内容时，让真实照片承担识别，不把页面退化成 3×2 的纯姓名卡墙：

- 人数较少时，可用 2–4 张足够大的肖像与姓名、职责组成编辑式人物带；照片裁切、视线方向和色温保持亲缘，文字不压在人脸上。
- 人数较多时，可采用一张团队/机构场景图作为主视觉，再突出少量关键人物；或使用紧凑的 2×3 肖像网格，但头像必须仍可辨认，姓名和角色只出现一次。
- 只有部分人物有可靠图片时，按真实素材重新组织层级，不用无关照片、AI 相似脸或空头像占位补齐。
- 人物图不应缩成角落里的装饰邮票；若照片面积不足以建立识别，就减少同屏人物、拆分叙事或改用团队场景图。
- 纯排印是经过真实检索仍不可得后的降级，不是为了避免假真人而预先选择的默认版式。

---

## 6. 引文 / 金句(quote)

```html
<blockquote class="quote">
  <p>“一句有分量的话。”</p>
  <footer class="muted">— 出处 / 人物（已核实）</footer>
</blockquote>
<style>
.quote p{ font-family:var(--font-serif); font-size:var(--fs-title); line-height:1.3; }
.quote footer{ margin-top:16px; font-size:var(--fs-caption); }
</style>
```

---

## 7. 满图封面 / 章节页(full-bleed)—— 见 base.css `.slide--bleed`

```html
<section class="slide slide--cover slide--bleed">
  <div class="bleed"><img class="bleed-cover" src="../assets/img_cover.png"></div><!-- src 用规划回填的真实路径;img_cover.png 只是占位示意 -->
  <header class="slide-title"><span class="kicker">章节 / 场合</span>大标题</header>
  <div class="slide-body"></div>
</section>
<style>
/* 图上叠字要保证对比:给标题区加一层渐变压暗 */
.slide--bleed .slide-title{ text-shadow:0 2px 16px rgba(0,0,0,.5); }
</style>
```
满铺背景**不算"出血"硬伤**;但图上文字对比不足要修(压暗层 / 色罩)。封面与结尾页默认没有页脚/页码；章节页只显示真实章节信息，不补 `SCENE / COVER / END` 或假档案编号。普通满图内容页若规划明确需要，才使用标准页脚家具。

满幅 `cover` 只代表画布铺满，不代表裁切正确。按 `crop_contract` 设置焦点，并在最终 PNG 中确认必须保留的人脸/头顶/手势、产品轮廓、作品主体或证据标签仍完整；若无法同时铺满与保主体，优先改构图或改用 `contain`，不要继续放大图片。

---

## 8. 破格 hero / 焦点页(每套 ≥1 页,打破栅格)——治"每页都一个样的模板味"

放在叙事高点(关键数字 / 核心论点),**刻意和其它页不一样**:一个意象占满画布,极少元素。两种常用骨架:

> 主结论页是内容页的默认安全选择:一条完整、可验证的结论占主导,只配一个支撑视觉或一条证据。它不必做成“hero”;常规版式里把结论放大、支撑层收小,同样成立。大数字必须带定义、比较基线和口径,不能让观众只记住一个没有上下文的数。

**(a) 巨数字 / 巨词**——一个数字或一句话顶天立地,其余只留一行注解:
```html
<div class="hero-figure">
  <div class="hero-num"><span class="num">68<span class="unit">%</span></span></div>
  <p class="hero-cap muted">一句话说清这个数字意味着什么(谁、相比什么、为何重要)</p>
</div>
<style>
.hero-figure{ height:100%; display:flex; flex-direction:column; justify-content:center; }
/* 巨数字复用 base.css 的 .num/.unit(单位对齐已在 .num 里锁死,别再私写 .hero-unit 裸 baseline);这里只放大字号 */
.hero-num .num{ font-size:clamp(180px, 34vw, 360px); font-weight:900; letter-spacing:-.02em; color:var(--accent); }
.hero-cap{ font-size:var(--fs-h2); max-width:60%; margin-top:8px; }
</style>
```

**(b) 满幅金句**——一句话独占画面,衬线大字,别的什么都没有:
```html
<blockquote class="hero-quote">
  <p>“一句有分量、能被记住的话。”</p>
  <footer class="muted">— 出处(已核实)</footer>
</blockquote>
<style>
.hero-quote{ height:100%; display:flex; flex-direction:column; justify-content:center; max-width:80%; }
.hero-quote p{ font-family:var(--font-serif); font-size:clamp(48px, 6.5vw, 92px); line-height:1.12; }
.hero-quote footer{ font-size:var(--fs-h2); margin-top:24px; }
</style>
```
hero 页**不套常规标题区也行**（数字/金句本身就是标题）；它的作用是和普通内容页拉开反差。只在真正的叙事高点使用，重复到失去对比时就收回安静版式，不按固定页数判断。

---

## 8.5 编辑设计动作库(治「封面 / hero 太素、太模板、重心平」——高设计感的具体杠杆)

模板感的根源是"每页都居中标题 + 一排卡片"。**封面 / 章节页 / hero / 重点页**主动选 **1 个**大胆版式动作(别叠 3 个,乱),就能从"PPT 模板"跳到"品牌 / 展览 / 杂志"质感。按气质挑一个:

- **巨型裁切标题跑出血**:超大中文标题被画布边裁掉一部分(`font-size` 极大 + 定位让首/末字压边),读着有张力。⚠️ 是**有意裁切**、不是 `⚠ OVERFLOW` 失控——裁的是装饰性大字的边缘笔画,不是正文信息。
- **竖排标题贯穿左/右缘**:中文主标题竖排(`writing-mode:vertical-rl`)顶天立地贴一侧安全线,主视觉占另一侧(见 culture 示例的「礦物顏料壁畫研究」)。
- **斜体衬线英文横切构图**:一行斜体衬线英文(`--font-display-serif` italic)斜穿或横贯画面当装饰层,中文信息压在其上/下。
- **技术注 / 标本框**:只有页面确有真实图号、作品编号、采集时间、材料标签或用户提供的档案信息时，才把它们用 monospace 小字 + 细测量刻度线框组织成“标本 / 档案 / 研究系统”。不得为了显得高级而编造 `CATALOGUE NO.`、坐标、日期、`SCENE / COVER / END`、页数/时长或内部制作状态；没有真实技术信息时，用裁切、构图、色场、线条和材质建立系统感。
- **图字二分**:画面左右或上下**硬分两栏**——一栏是满幅图/材质，另一栏是标题 + 必要副题/真实身份信息组成的排版墙；不能用伪元数据和重复标签凑密度。
- **大留白 + 单点强碰撞**:大片安静留白(或纯色/纯黑),只放**一个**强烈的图或字,重心偏置但明确。
- **图窗 / 嵌套**:主图里再开一个小图窗(画中画 / 框景),或多个不同形状(`.ph-*`)的图按网格错落。

**纪律**:① 一页 **≤1 个**大动作 + 其余安静;② **全套成系列**(封面定的动作 + 母题,章节页/内页复现变体,不是每页各玩各的);③ 动作服务气质(党政/学术庄重题材克制用「技术注/图字二分」,别上斜切/裁血);④ **信息不被牺牲**——裁的是装饰、不是正文,标题别被图吞没(压图时走 §T3 scrim/托板)；⑤ 每条辅助文字都能回答“听众为什么需要知道”，同一语义不在 kicker、角标、meta、页脚重复出现。这条直接治"封面素 / 重心平 / 模板味",配合 base.css 的 `.ph-*` 形状库和 `.slide--cover` 用。

---

## 9. 概念图 archetypes（Canvas / 图片优先）

> 大型机制、结构、关系和流程图默认使用 **Canvas 几何 + HTML 标签**，或“无文字图片 + HTML 标注”。SVG 用于 icon、logo、箭头、标记，也鼓励做序号 / 功能点的局部装饰，不作为半屏/全屏主视觉。
>
> 这里的 Canvas 只画有明确信息关系的结构图。不得将 Canvas 用作背景装饰：光晕、粒子、纹理、波浪、渐变或抽象几何应改用生图模型生成的位图（按 `references/image-generation.md` 和用户确认的 `image_scale`）；生图不可用或用户禁用时才用简单色场或排版降级。

### 9.1 大型示意图的媒介选择

| 表达对象 | 默认媒介 |
| --- | --- |
| 精确节点、连线、阶段、层级 | Canvas + HTML 标签 |
| 场景化机制、空间隐喻、视觉冲击 | 真实/生成图片 + HTML 标注 |
| 定量比较、趋势、分布 | ECharts |
| icon、logo、箭头、小标记、序号 / 功能点局部装饰 | 小型 SVG（装饰性大编号可更大，见 §9.12） |
| 普通要点 | HTML/CSS 排版，不强行图解 |

大型图统一要求：一图一个关系，节点通常 ≤7，主方向明确，关键路径只点一个 accent，图占正文区主要面积。

### 9.2 Canvas diagram 通用骨架

Canvas 只画几何；准确文字、数字和来源用 HTML 覆盖层。这样既保留清晰结构，也避免 Canvas 文本模糊和 AI 图片乱码。

~~~html
<div class="diagram-canvas canvas-diagram">
  <canvas width="1200" height="560" aria-label="流程结构示意图"></canvas>
  <div class="diagram-label label-a">输入</div>
  <div class="diagram-label label-b">处理</div>
  <div class="diagram-label label-c">输出</div>
</div>
<script>
document.fonts.ready.then(() => {
  const root = document.querySelector('.canvas-diagram');
  const canvas = root.querySelector('canvas');
  const ctx = canvas.getContext('2d');
  const css = getComputedStyle(document.documentElement);
  const dpr = Math.max(1, window.devicePixelRatio || 1);
  const w = root.clientWidth, h = root.clientHeight;
  canvas.width = Math.round(w * dpr);
  canvas.height = Math.round(h * dpr);
  canvas.style.width = w + 'px';
  canvas.style.height = h + 'px';
  ctx.scale(dpr, dpr);
  ctx.strokeStyle = css.getPropertyValue('--line').trim();
  ctx.fillStyle = css.getPropertyValue('--panel').trim();
  ctx.lineWidth = 2;
  // 按规划绘制节点、连线和强调路径；文字留给 HTML 标签。
});
</script>
~~~

护栏：

- Canvas 容器显式给尺寸，不能依赖默认 300×150；
- 从 CSS token 读取颜色，不写裸 hex；
- 每次绘制前按 DPR 调整内部像素；
- 先画背景/连线，再画节点；HTML 标签在最上层；
- 标签位置由同一坐标系统换算，避免“图在一处、字漂到另一处”；
- 不做动画，页面加载后直接呈现最终态。

### 9.3 三层架构 / 层级图

- 3–5 层，沿单一轴排列；
- 同级节点同尺寸、同间距；
- Canvas 画容器、分隔和连接；HTML 标签写层名、职责和关键接口；
- 需要真实系统界面或空间隐喻时，改用图片底图 + HTML 标注。

### 9.4 思维导图 / 关系网络

- 中心概念 1 个，一级分支 3–6 个；
- 只有关系真实且主题确为网络/图谱时才使用网络形态；
- Canvas 画主干和节点，不画发光粒子星座；
- 标签放在节点附近的 HTML 层，不把长段文字塞进圆形节点。

### 9.5 路线图 NOW / NEXT / LATER

- 三段水平或垂直推进，每段只留 1–3 项；
- Canvas 负责主轴、节点和当前阶段强调；
- HTML 负责阶段标题、日期与行动；
- 若内容主要是任务清单，直接用 flow / CSS，不必启用 Canvas。

### 9.6 雷达 / 多维比较

使用 ECharts radar，不手画 Canvas/SVG。维度通常 4–7 个，量纲一致或已归一化；突出一个主系列，其余退为中性色。

### ECharts 字体初始化

所有 ECharts 类型都从当前 CSS 字体角色取值，不复制字体包的内部 `Deck-*` 名称。图表容器需已有确定尺寸；以下初始化放在 DOM、数据与本地 ECharts 加载之后：

```javascript
document.fonts.ready.then(() => {
  const host = document.getElementById('chart');
  const css = getComputedStyle(host);
  const fontFamily = css.getPropertyValue('--font-sans').trim();
  if (!fontFamily) throw new Error('Missing --font-sans for chart');
  const chart = echarts.init(host);
  chart.setOption({
    ...option, // 来自已冻结计划的完整数据与编码
    animation: false,
    textStyle: {...option.textStyle, fontFamily},
  });
});
```

轴、图例或 series label 若单独设置 `fontFamily`，同样使用这个运行时值；数字的独立字体角色按 Style Lock 读取。不要仅更新顶层 textStyle 却留下局部旧别名。最后仍从最终 PNG 核验字形、标签完整性与可读性。

### 9.7 优劣 / 方案对比

优先使用 arch-compare 的 HTML/CSS 双栏；只有需要连续权衡轴或关系连线时才用 Canvas。所有方案使用同一比较维度。

### 9.8 漏斗

- 3–5 层，从宽到窄；
- 精确比例有数据依据时用 ECharts；无定量含义时用 Canvas 几何；
- HTML 标签写层名、值和转化率；
- 不用彩虹分层，只用同色系明度阶梯。

### 9.9 循环 / 反馈回路

- 3–6 个节点沿环或圆角路径排列；
- Canvas 画环线、箭头和节点；HTML 标签放在节点外侧；
- 关键反馈路径只强调一处；
- 如果循环只是四个普通步骤，优先用 CSS flow，避免过度图解。

### 9.10 金字塔 / 优先级

- 3–5 层，底宽顶窄；
- Canvas 画层级面，HTML 负责层名和解释；
- 层色用同色系明度阶梯；
- 若每层解释较长，改用分层图片/色带 + 右侧 HTML 说明，不把文字挤进三角形。

### 9.11 图片式概念图

适用于场景、隐喻、空间关系和抽象机制：

1. Image brief 写清主体、构图、色调和留白位置；
2. prompt 明确 no text / no watermark；
3. 图片只承载视觉场，准确标签和数值放 HTML；
4. 用局部 scrim、text plate 或 leader line 建立图文关系；
5. 真实身份重要时必须取真图，不用生成图伪造。

### 9.12 小型 SVG 与序号 / 功能点装饰

允许使用 SVG 的范围：

- ≤96px 的 icon、logo、箭头、标记；
- **鼓励主动设计**：序号、步骤号、功能点旁的主题线稿、断环、刻度、括号、裁角、短连接线和装饰性大编号（装饰性大编号 / 局部图形可到 120–280px，只承担装饰，不冒充结构图）；
- 页码、品牌母题和小型装饰；
- 用户提供且必须保持准确的矢量资产；
- 用户明确要求矢量交付。

SVG 使用 currentColor/token、保持单一图形语言，不在一个页面混合多套 icon 风格。旧页面已有大型 SVG 时可以维护，但复杂改造优先迁移到 Canvas 或图片 + HTML 标签。

做序号 / 功能点时，优先让每个序号或功能点配一个与主题有关的简明图形（叶脉、齿轮、波形、书页、山脊线等），统一 stroke 粗细、端点和圆角；可越出卡片边、贴标题基线或用负空间，但不遮挡文字、不与正文争抢。别每页都是圆角方块加数字，也别把无主题的星芒和圆点满天撒。详尽规则见 `design-rules.md` §2.1。

### 9.13 2×2 矩阵 / 四象限

- 两条轴都必须有名称、连续、相互独立，并且用同一定位单位；不能用“重要性 × 影响”这类实际同义的轴。
- 条目按真实判断摆放，允许某个象限为空或不好看；不要为了填满四格硬塞。
- 每象限通常 1–3 个条目，整页一般不超过 8 个；更多时改用表格或按象限拆页。
- 轴标、象限名和条目用 HTML 层；矩阵框可借 `.arch-matrix`，不加多余装饰边框。
- 如果两条轴不能独立解释，改用分层列表或对比表，不要保留“假矩阵”。

### 9.14 鱼骨图

- 只在“一个明确结果、多个可能成因”的诊断页使用；问题必须是可衡量、可核查的现象，不能是“销售下滑”这类宽泛主题。
- 鱼头写问题；4–6 条大骨是相互独立的成因类别（人、方法、机器、材料、测量、环境等，可按领域改写）；小分支写具体因素，不重复问题措辞。
- 标出 2–3 条准备验证的假设；没有落到假设的鱼骨图只是头脑风暴，不能当分析结论。
- 用 Canvas 画骨线和箭头，HTML 覆盖层写标签；不要用生成图片代替分析结构，也不要把鱼骨图画成装饰性鱼形。

### 9.15 战略地图

- 画“能力 → 行动 → 成效 → 目标”的因果链，通常 3–4 层；每层节点控制在 6 个以内，整图不超过 18 个节点。
- 每条箭头都要能说清“因为 A，所以 B”；箭头不能只是连接线。没有因果依据时改用支柱页或卡片网格。
- 目标 / 成效放在上方，能力 / 行动放在下方，方向从下往上或从左到右统一；不要在同一页混用两种方向。
- Canvas 画节点和连线，HTML 写层名、对象和结果；不要画成泛化的“节点星座”或发光网络。

### 9.16 靶心图

- 中心先定义：它代表核心目标、理想匹配、最高优先级还是最低风险；环层含义写清楚，不能靠观众猜。
- 一般 3–4 层；条目放在哪一圈由同一把尺子决定（优先级、匹配度、成熟度、风险敞口），不能凭视觉平衡摆放。
- 靶心不表示时间顺序；有时间先后时用时间轴或流程图，有优先级但没有“离核心距离”时用排序表或矩阵。
- 中心、环层和条目都用 HTML 标签；Canvas 只画同心圆与引导线。

### 9.17 甘特图

- 横轴是时间，纵轴是任务 / 工作流；条形长度表示持续时长，条形的重叠表示并行，不要用长度只表达“重要性”。
- 只有日期点、没有持续时长或并行关系时，用时间轴；只有先后顺序、没有日历时间时，用流程图。
- 任务行和日期刻度对齐，标清起止或关键里程碑；依赖线最多保留 2–3 条关键依赖，避免蜘蛛网。
- 少量任务可用 HTML/CSS 条形，复杂时间数据用 ECharts；颜色用同色系明度区分状态，不用彩虹分类。

### 9.18 分析框架页（SWOT / PEST / SMART / 5W1H）

- 这些是分析框架，不是自动成立的版式。先判断框架内部的实际关系：SWOT 是内部/外部与有利/不利的两轴分组，PEST 是四类环境因素，SMART 是目标校验清单，5W1H 是问题展开清单。
- 每格必须是具体、可核对的论断或证据，不能只写“优势明显”“环境良好”这类空话；没有内容的格子宁可合并或删掉，不靠四个框撑满页面。
- 框架下方要有一句跨格结论，回答“所以这意味着什么”；只有框架没有结论，等于把原始材料重新排版。
- 选择版式时按关系走：SWOT / PEST 可用 2×2 或四栏，SMART / 5W1H 可用清单 + 关键项强调，不要把所有框架都画成同一种四格卡。
