# Standard · 设计、逐页制作、验收与导出

本文件是 Standard 阶段的路线图；不要一次背完所有规范。只读取本阶段需要的 reference 和职责卡。`<SKILL_ROOT>` 为 skill 绝对路径，`<DECK_DIR>` 为 Entry 交接的绝对目录。

## 0. 输入契约（最高优先级）

标准输入是绝对 `DECK_DIR`，且必须存在：

- `<DECK_DIR>/task_pack.json`
- `<DECK_DIR>/info_pack.json`
- `<DECK_DIR>/outline.md`

`choices.output` 必须为 `static_html`，`ppt_mode` 必须为 `standard`。开始和恢复时重新读取磁盘上的 `outline.md`；Standard **不得**自行检索、重复解析材料、改写 outline、增删页面、重排页序或新增事实。输入不满足时返回 Entry。

工作区真相源：

```text
task_pack.json / info_pack.json / outline.md
plan/design-brief.md        视觉真相源（Style Lock）
plan/deck.md                页面地图与 Production groups
plan/slide_NN.md            逐页内容与实现合同
plan/image-strategy.json    图片机会扫描结果
base.css                    全局设计系统
assets/                     正式素材 + catalog.json + vendor/ + fonts/
slides/slide_NN.html        逐页正式 HTML
renders/slide_NN.png        渲染像素（最终判断依据）
speech.md                   讲稿
present.html                必交付产物（整册播放器）
<DECK_ID>.pptx              必交付产物（static_postprocess 含 pptx 时）
```

## 1. 角色与执行方式

默认由**主 Agent 连续完成**全部规划、制作、渲染、`read_image` 验收、修复和导出；本技能没有独立的 Image Worker。只有多个输入已就绪、互不依赖且工作量很大的页组才用 `subagent` 委派页面制作，委派时给出完整输入或精确路径、页面写域和返回要求；父级负责渲染、验收、修复和交付。Review 是必须完成的验收工作，可由主 Agent 直接执行，无需为流程形式另起子任务。

每次开始和恢复时完整读取本文件，并读取 `references/dsh-tool-contract.md`。所有脚本命令用 `"$SKILL_ROOT/scripts/py"` 调起，node 脚本用 `"$SKILL_ROOT/scripts/node"`。

## 2. Reference 路由

| 场景 | 读取 |
| --- | --- |
| 场景定调 | `references/design-rules.md` §T1–T3、§1–3 + 命中主题节；`references/design-styles.md` 目录 + 一个风格家族 |
| 全局与逐页规划 | `references/planning-contract.md`；先读 `references/layout-patterns.md §0` 复核大纲的版式选择，每页只读对应页型 |
| 编辑现有 deck | `references/editing-contract.md` |
| 页面制作 / 修页 | `subagents/slide.md`；当前页逐页计划、`base.css`、`references/quality-checklist.md`“一、单页检查”与本页命中章节 |
| 正式 Review | `subagents/review.md`；完整读取 `references/quality-checklist.md`（一、单页检查 → 二、整套检查 → 三、机核 lint 项） |
| 字体 | 默认字体角色足够时不读；需要选型或场合敏感时读 `references/fonts.md` |
| 图片获取与生图 | `subagents/image.md`、`references/image-generation.md` |

不要开工前扫描全部 design/style/layout/font 文档。

## 3. 阶段 0：校验任务与语言

1. 读取 `task_pack.json`、`info_pack.json` 和当前磁盘 `outline.md`；页数、页序、标题、结论、事实与内容关系全部以 `outline.md` 为准；每页的主导关系、版式家族与图形语法以「页面表达」为准，可在同一语法内换骨架、调比例，需换关系 / 图形或增删页时返回 Story。场景/受众/材料/Research 路径以 task/info pack 为准。
2. 锁定 `response_language`（过程与回复）和 `deliverable_language`（屏显、规划、讲稿），默认跟用户主要语言；用户指定时单独覆盖。
3. 检查能力：`read_image` 可用、检索可用、运行时可用（`check.sh`）；按 `references/image-generation.md` 检查当前会话是否真的可用生图工具与配置，并把结论写入 `task_pack.state.capabilities.image_generation`。不向上游追问非阻塞偏好，在计划里记录合理假设。
4. 若必需 Research 报告缺失，返回 Entry；事实不足不编造数字、不改写 Story。

## 4. 阶段 1–2：接地、场景定调与 Style Lock

### 接地

复用 Entry/Story 已交接的事实与证据，不强制创建 `plan/grounded-knowledge.md`。只有上游未说明的跨来源冲突、口径、假设或未确认项需要补充时，才在该文件简记 claim、准确数值/单位/时间、事实或示意属性、出处定位及处理结论。需要改变已确认事实或叙事的冲突先交回 Entry/Story。

附件提供的是事实与可复用素材边界，不是默认设计上限。合并时同时整理材料里的可复用页图、内嵌图片、图表结构和品牌线索；在 `design-brief.md` 明确 `material_visual_mode`（`facts-only` / `visual-reuse` / `style-reference` / `faithful-restyle`）和 `attachment_visual_map`（must-show / reuse / reference-only / omit、上屏页、处理方式）。论文整页视觉与页内 Figure 必须区分为 `page-facsimile` 和 `figure-crop`。

### 场景定调与 Style Lock

1. 按 Reference 路由读取视觉规则，不扫描全库。
2. 锁定 `scene_register`（庄重汇报 / 编辑叙事 / 产品发布 / 教学解释 / 文化体验等）和一个明确主风格；必须说明“为什么适合这个受众、场合与内容”，不把多个风格拼成折中套餐。
3. 在 `plan/design-brief.md#Style Lock` 写清：
   - scene / scene_register 与选择理由；primary_style；supporting_craft（最多一种）；visual_thesis / signature_visual；
   - palette（写清色彩故事与主色 / 中性色 / 强调色；若用拼色或撞色，再写色对、各自语义角色、面积比例和适用页）/ typography / numeric_voice；
   - image_language / image_opportunity_map / composition_grammar；
   - background_system：先确定克制秩序还是氛围表达，再定义贯穿内容页的 `base_canvas_family` 与 `visual_state_range`（明度、色场、环境光、肌理、图片占比、信息密度、构图方向、章节状态），每种状态写清叙事用途、适用页面与 `enter_from / exit_to`；
   - motif_role：主题母题在哪些页是主视觉、哪些页次要线索、哪些页缺席；同一装饰母题不得承担封面、章节页和多数内容页的主要视觉；
   - special_pages；avoid；spatial_rhythm；special_page_system（封面/章节/结尾共享的设计 DNA 与各自构图动作）；
   - 有附件时写 material_visual_mode 与 attachment_visual_map；
   - image_language 说明哪些颜色承担识别/证据/教学信息，再决定统一处理；真实主体默认保留颜色，统一感来自选图、裁切、色温、局部色罩、边框和背景。为位图定义轻量 `crop_contract`（焦点、必须保留的主体部位/图内信息、允许裁掉的背景、推荐 fit/object-position）。
4. Style Lock 锁定视觉语言与判断边界，不是固定模板：稳定语言（字体角色、颜色语义、间距节奏、背景语法、图片处理、图形语法、特殊页亲缘）、受控变化（每页主焦点、构图方向、媒介比例、信息密度、留白位置、章节状态）、禁止项（临时引入新字体/配色/无主题装饰/复制上一页几何只换文案）。
5. `image_opportunity_map` 先做与实现无关的可见主体扫描：每页有没有值得被看见的人物、场地、产品、作品、活动、体验、真实案例或情绪主画面；先说明图片能增加的证据、识别、临场感或情绪价值，再决定来源。

**DSH 图片规则：**

- 先按 `references/image-generation.md` 确认生图工具（当前 DSH 为 `image2_generate` / `image2_edit`）与当前 profile 的接口、模型、密钥确实可用；工具未暴露、未配置或模型不可用都按不可用处理，并写入能力状态。同时读取 `task_pack.choices.image_scale`：生图可用且用户未禁用 AI 图时应已在 Story 前问清并记录；没有记录的，先回到 Story 按 `references/image-generation.md` §2 补问。
- 位图机会的 `image_opportunity` 可用 `real_required` / `generated_ok` / `none` / `chart_only` / `canvas_only` / `typography_only`。只有具备生图能力、用户未禁用 AI 图、`task_pack.choices.image_scale` 覆盖且 `outline.md` 已写生图位时，才可为 `generated_ok`；真实主体/证据必须规划为 `real_required`，否则用 `none` / `chart_only` 等真正成立的非位图表达。
- 具名真实人物、地点、产品、软件界面、案例有官方或可信实拍时优先真实检索；不得用假图或占位图冒充。检索不到时改用可信的排印/Canvas/图表重构，并在计划中写清原因。
- 封面、章节页与结尾页应有主视觉或主题氛围背景。需要氛围、纹理、装饰性背景时，在用户确认的 `image_scale` 内优先生成；实在无位图时用强排印、简单色场或几何构图完成，不用 Canvas 手绘装饰母题，也不退回无职责空白或空卡片墙。
- 生成/氛围类图片可用时按 `references/image-generation.md` 生成、核对并登记 `origin=generated`；不可用时用用户素材、真实图片、排印或简单 CSS 色场承担，不再用 Canvas/JS 手绘环境光、等高线、网格、纸纹等装饰背景；不要继续照着“必须有生成图”的旧判据去调用不存在的工具。
- `plan/image-strategy.json` 必须实际落盘：有位图机会写 `status: images_required`、`visible_subject_scan_complete: true`、`image_opportunity_pages`（页、asset_id、机会、presentation、subject、value、crop_contract）；整册无位图写 `status: bitmap_exception`、`visible_subject_scan_complete: true`、覆盖全部页的 `reviewed_pages`、不少于 20 字的 `exception_reason` 和 `exception_basis`（`user_explicit` / `pure_typography` / `pure_chart` / `wireframe` / `accuracy_critical` 之一）。

## 5. 阶段 3：全局规划与字体前置

先完整读取 `references/planning-contract.md`，然后按顺序：

1. 如存在 `materials/font-config.json`，先读取一次，把其中 title/body/number/annotation 角色作为 Style Lock 的字体输入；用户上传字体优先于自动选型。
2. 写 `plan/deck.md`：按 `planning-contract.md` 包含响应/交付语言、任务与叙事、逐页表、Style Lock 定位、`signature_visual` 兑现地图、Production groups（含 `boundary_handoff`）、`Repetition & rhythm preflight`、假设与待核项。
3. 运行 init（只复制缺失的 `base.css`、准备 echarts 运行资源；返回绝对路径）：

   ```bash
   "$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" init "$DECK_DIR" --width 1600 --height 900
   ```

   用户指定其他像素尺寸时改 `--width/--height`；已有 CSS 不被改写。`base.css` 中 `--canvas-w/--canvas-h` 是全册唯一尺寸来源。init 后只改 Style Lock 对应的设计 token，不重新输出整份骨架。
4. 按 `planning-contract.md` 的标准结构一次写完全部 `plan/slide_NN.md`：`## 页面导演`、`## 最终屏显文案`、`## 视觉实现`、`## Reference route`、`## 来源`、`## 口语讲稿`。每页同时定稿屏显文案、视觉实现、来源和讲稿，不先留空讲稿再补。

   - `## 最终屏显文案` 只放观众必须看到的内容；不含内部标签、路径、来源脚注、制作状态、emoji。
   - `## 视觉实现` 中机器字段按枚举单行写：`image_opportunity`、`image_opportunity_reason`；有位图时写 `presentation: subject-only|framed-scene|full-bleed|evidence-crop`、`asset_id`、`crop_contract`、`image`（素材路径与 origin）；无位图页省略 `presentation` 行。`subject-only` 必须另有 `subject_only: true` 独立单行。
   - `## Reference route` 写清文件名与完整章节标题（例如 `layout-patterns.md：7. 满图封面 / 章节页（full-bleed）`、`design-rules.md：§6 配图 + 背景氛围`）。
   - `## 来源` 是内部溯源，不上屏；`## 口语讲稿` 是可直接朗读的完整串词。
5. 在 `plan/deck.md` 定义 Production groups：全部过渡页为 `dividers`，封面与结尾为 `bookends`；内容页先按制作方式与构图亲缘性分组，再考虑叙事连续与章节归属；每组写 `boundary_handoff`。分组完成后复核每页恰好属于一个组。
6. 写 `## Repetition & rhythm preflight`：逐页比较画布状态、标题锚点、构图方向、媒介、图片占比、信息密度与母题角色；纵向比较各章页面脚本，避免机械复制。
7. 做一次内容充分性与屏显语义去重：每页写清不可替代的听众所得与支撑层；标题、kicker、副题、角标、badge、callout、图例、页脚不无增量重复同一短语；没有新支撑层的薄页面返回 Story 决定合并或改职责。
8. 做一次 screen-copy firewall：Speaker/Audience/Occasion/Objective、页面职责、production group、视觉验收、素材路线、证据编号、假设、文件名、Research 来源只留在计划或讲稿，不进屏显文案。屏显文案和 HTML 不使用 emoji / Unicode 图标。
9. 用一个确定性命令同步讲稿并准备字体（`prepare` 会校验图片展示合同、同步 `speech.md`、打包字体、准备 `assets/vendor/echarts.min.js`）：

   ```bash
   "$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" prepare "$DECK_DIR" --expected <总页数>
   ```

   `prepare` 报规划缺项时，按错误一次补齐原计划后重跑；缺少上游事实返回 Entry/Story，不编造。成功回执不要求重跑。

规划冻结条件：事实、页序、屏显文案、视觉媒介、逐页配图机会、素材 brief、背景处理、来源、讲稿、页型和字体全部确定；`plan/image-strategy.json` 已写入；`prepare` 成功。

## 6. 阶段 4：素材与页面制作

### 素材获取与验收（主 Agent 执行）

1. **制造图片机会清单**：汇总所有 `image_opportunity: real_required` / `generated_ok` 页的图片 brief，先确认来源：
   - 用户附件 / 文档内图片：复制到 `<DECK_DIR>/assets/` 并登记 `origin=attachment`、`--source-path <原绝对路径>`；
   - 外部真实图片：用 `web_search` / `web_fetch` 找可信来源与图片直链，再用下载脚本落到 `assets/`，`origin=downloaded`、`--source-url <URL>`；不要 hotlink。
   - 生成图：确认大纲有生图位、本页为 `generated_ok`，当前工具与配置仍可用时，调用 `image2_generate`（必要时用 `image2_edit` 修订）写到 `assets/`；生成后用 `read_image` 查看，再按 `origin=generated`、模型与最终 prompt 登记。详细流程与降级见 `references/image-generation.md`。
   - 找不到合格图时，把该页重新规划为 `canvas_only` / `typography_only` / `none` 等非位图表达并同步逐页计划与 `image-strategy.json`，不留空框、占位图或破图。
2. 图片下载/生成与登记命令（每次下载或生成后登记；下载脚本只校验并保存，不自动写 catalog）：

   ```bash
   "$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/fetch_image.py" \
     --deck-dir "$DECK_DIR" --output assets/<name>.png --url '<图片直链>'
   "$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-register "$DECK_DIR" \
     --path assets/<name>.png --origin downloaded --source-url '<图片直链>'
   "$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-assign "$DECK_DIR" \
     --path assets/<name>.png --asset-id <asset_id> --group-id <group_id>
   ```

   用户附件用 `--origin attachment --source-path <绝对路径>`；文档内整页图或 Figure 可用 `material-figure` 裁切并登记 `origin=attachment`。资产状态在 `assets/catalog.json` 中维护，`ready` 才算正式素材：
   - 生成图用 `--origin generated --generator-model "<模型名>" --prompt "<最终提示词>"`；调用 `image2_generate` 时把 `outputDir` 指向 `assets/`，不要留“待生成”文件；
   - 查看候选并看原图/联系表（`asset-contact` 生成带 ID 的联系表，`asset-review --group-id <g> --ready <id>` 写回状态）；
   - 正式素材的路径、origin、crop contract 回填到 `plan/slide_NN.md` 的 `image` 行；Slide 只引用 `ready` 且已在页面计划中回填的路径。
   - 同一批命令可以串联执行，但保留失败退出码。看图和状态回写是验收，不是登记。

3. 位图展示合同：`subject-only` 需要透明主体（`image_cutout.py` 检查/抠图并看最终 alpha 图）；`framed-scene` / `full-bleed` / `evidence-crop` 保留有意背景，不把白底矩形偶然贴到异色画布。裁切按 `crop_contract` 的焦点与保护部位落实为槽位比例、fit 与 object-position。

### 页面制作

1. 开始写页前完整读取 `subagents/slide.md`，并读取当前页计划、`base.css`、本页命中 references 和 `quality-checklist.md`“一、单页检查”。
2. 主 Agent 连续制作页面（可多页成批读取输入后连续写出）。每页以自己的职责、第一眼焦点、阅读路径、逐字文案、主要视觉载体、实际素材路径和“视觉验收”为准，按 `spatial_budget` 求解实际布局。
3. 只使用 `## 最终屏显文案` 的文字；可省略语义完全重复的低价值节点，不得改事实或自创文案。不把内部规划信息放上屏；不用 emoji/Unicode 图标（用本地小 SVG、CSS 形状或文字）。
4. **功能页不是界面原型**：不得把源产品页的 tab、筛选 / 搜索 / 重置、分页、表头、列表行、工具栏、抽屉等界面家具搬上屏，也不把多个 KPI、图表、排行榜拼成 dashboard；先提炼 2–4 条功能论点，只保留 1 个代表性局部或主视觉。界面字段不是功能清单，要转写成“能做什么、联动什么、得到什么”。
5. 普通页用 `.slide-title`、`.slide-body`、`.slide-footer`；封面 `.slide--cover`；结尾 `.slide--cover.slide--closing`；章节页 `.slide.slide--cover.slide--section`；满铺页 `.slide--bleed`。不要自造 `.slide--divider` / `.slide--transition`。视频/章节/结尾不套普通页页脚家具。页面根使用 `base.css` 的 `.slide` 固定骨架（`--canvas-w/--canvas-h`）。
6. 字号：听众正文 ≥20px，注释/来源/辅助说明 ≥18px；token 更大时听 token。放不下先减少卡片数、删重复屏显文字、调层级，确需拆页返回 Story；不缩字、不用 `overflow:hidden` 藏内容。正文、说明句、卡片描述的 `line-height` ≥1.5；不得用 1.2–1.3 的紧行距硬塞。
7. 图表用本 deck 的 `assets/vendor/echarts.min.js`（deck.py 已准备），数据必须按逐页计划映射，不伪造图表。大型流程/架构/机制/关系用 Canvas 几何 + HTML 文字层（显式内部尺寸与 DPR 缩放，从 CSS token 取色，等字体就绪后绘制），SVG 做小元素及序号 / 功能点的局部装饰（见 design-rules §2.1）；不用大型 SVG 冒充主视觉。Canvas 只用于这类有明确信息关系的结构图，不用于氛围、纹理或装饰背景。**PPTX 导出时 ECharts 和 Canvas 一律作为渲染后的图片嵌入，不转成 native chart；HTML 源页保留原图表实现。**
8. 写完后批量渲染（一次尽量复用同一个 Chromium；不要用管道或后接 `echo` 掩盖非零退出码）：

   ```bash
   "$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/render.py" --batch "$DECK_DIR" --pages NN,NN
   ```

   也可只传 `--batch "$DECK_DIR"` 渲染全册。成功回执给出 PNG 绝对路径与 `renders/render.json`；逐页用 `read_image` 看新鲜 PNG。

### 制作期看图与修复

- 看图像顺序：新鲜 PNG → 必要的 HTML/计算样式 → `render-issues.json`/bbox 诊断线索；不要先用 lint 替代看图。
- 逐页开放式检查：第一眼焦点与阅读路径；主要视觉载体是否有足够分量；文字、证据视觉、空白各自的作用；是否出现外框铺满但内部空洞、主体被压在窄带、应有图片退化成小图标；位图保护部位/裁切是否正确；然后查对象、方向、领域证据、结论、遮挡、溢出、边界与字阶。检查每个容器的底部边界（容器内完整 / 越过底边 / 被裁切）。
- 首次看图后的“合并修改 → 重渲 → 复看”记为一轮 refine，每页最多 1 轮；发现问题先汇总到 `_trace/review-issues.md`（页码、对象、条件、证据、修法），再集中修、重渲、复看。修改前读取当前 HTML 和计划；把旧 HTML 备份到 `slides/` 之外（如 `_trace/slide-backups/`）；`slides/` 只保留正式 `slide_NN.html`。
- 最后一次修改后必须重新渲染并 `read_image`；不能以 HTML 写完代替通过。
- 全部页面（含封面、章节页、结尾和改后页）完成制作期像素检查后，才进入阶段 5。

## 7. 阶段 5：正式 Review、构建与导出

1. 先运行正式待审准备（全册渲染 + 字体 + 同步讲稿 + build + audit；返回 `prepared / qa: not-run`，只代表产物就绪，不代表验收通过）：

   ```bash
   "$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" review-prep "$DECK_DIR" --expected <总页数>
   ```

   成功回执里的 `images`、`review_contact`、`review_ledger`、`next_instructions` 是绝对定位。`present.html` 缺失是技术故障。
2. 完整读取 `subagents/review.md` 和 `quality-checklist.md`，按 `mode=final_review` 由主 Agent 完成全册诊断：内容保真（附件/Research 事实对照，写 `_trace/content-fidelity.md`）、全册联系表与特殊页单页检查、逐页计划视觉验收兑现、讲稿抽读。诊断阶段先不改页面。
3. 有硬伤时按 `review.md` 集中修复（先修 `base.css` 共性根因，再修局部页；同步计划与讲稿；备份旧版；不新增未规划事实/素材）。修改后不能单独跑 prepare 跳过全册验收：直接重新运行 `review-prep` 生成最终版本与联系表，再用 `read_image` 按原问题+受影响区域复验并覆盖全册回归；Review 最多 3 次受控验收，每页/页组返修上限按 review.md，停止后带 warnings 交付可用成稿。
4. 更新唯一 `_trace/review-issues.md` 的 `## Final review contract` 段（全文件唯一），并可选更新 `_trace/content-fidelity.md`；最终合同必须包含并满足：

   ```text
   status: ready
   final_pixels_inspected: yes
   remaining: none
   ```

   只有真的用 `read_image` 看过最终全册 PNG 才能写 `final_pixels_inspected: yes`。没有该合同，exporter 会拒绝导出；不得用 `--force` 绕过，不得自造旁路。最后看图后不再修改视觉源、renders、build 或字体。
5. 导出 PPTX（唯一合法产出路径；`static_postprocess` 含 `pptx` 时必做）：

   ```bash
   "$SKILL_ROOT/scripts/node" "$SKILL_ROOT/scripts/export_pptx/html_to_pptx.mjs" \
     --deck-dir "$DECK_DIR" --pages-dir "$DECK_DIR/slides" \
     --output "$DECK_DIR/<DECK_ID>.pptx"
   ```

   命令会校验页面、review 合同、字体等。成功时 stdout 返回 JSON（`success`、`output`、`pages`、`converted`、`failed`、`fileSize`）；失败时保留 HTML、写 `_trace` 与 `task_pack.state.last_error`、状态记 `partial`，不得用 python-pptx 或自写脚本补产出。导出器会把所有 ECharts 图表和可见 Canvas 捕获为图片嵌入（按导出时的实际渲染像素）；`[data-pptx-capture]` 可标记需要整体截图入 PPT 的复杂图层，`[data-pptx-capture-exclude]` 标记在截图时临时隐藏、但仍单独导出的 HTML 文字层。导出后建议用 LibreOffice 转 PDF/PNG 抽查导出页面（`soffice -env:UserInstallation=file://$HOME/.cache/dsh-ppt/lo-profile --headless --convert-to pdf --outdir ...`；随后用本技能 Python 的 `pymupdf` 把 PDF 指定页渲染为 PNG，再用 `read_image` 看转出的图），确认没有丢线/错位等明显问题。
6. 产物核验：确认 `outline.md`、全部 `slides/slide_NN.html`、`renders/slide_NN.png`、`speech.md`、`present.html`、`_trace/review-issues.md`、`.pptx` 存在；`present.html` 能覆盖全部页面并保留依赖（`slides/`、`base.css`、`assets/`）。把真实绝对路径登记到 `task_pack.state.artifacts`，状态置 `ready`；缺任何必需产物或验收失败则 `partial` 并记录真实错误。
7. 最终回复给 `present.html` 与 `.pptx` 的可点击链接；调用 `present` 工具发布最终文件。交付后不要删除既有 QA 文件或做未要求的清理。

## 8. 编辑现有 deck

先完整读取 `references/editing-contract.md`，只读检查现有 plan、HTML、素材、讲稿、渲染图，列出受影响页面/文件清单后再动手。

- **简单编辑**（不改核心论点、页序、页面职责、跨页叙事，不需要新研究/新事实/新素材，不改全局 Style Lock 或字体系统，影响边界明确）：读取受影响页计划与 HTML → 备份 → 集中改 HTML（同步受影响的逐页计划与讲稿）→ 重新 `prepare`（如屏显文案或字体 token 变化）→ `render.py --batch --pages` 重渲 → `read_image` 复看 → `review-prep` → 更新最终合同 → 重导出 PPTX。
- **复杂编辑**（改变事实、页序、页面职责或核心结论，或要新事实/新素材）：先回 Entry/Story 更新材料或同一 `outline.md`，再回到 Standard 按本文件重做受影响部分。不得在 Standard 里改大纲或编造事实。
- 任何编辑后：未受影响页面/素材保持不变；变更页看最终像素；字体包、渲染新鲜度、`speech.md`、`present.html` 重新通过；最后重跑 exporter。

## 9. 硬红线

- 图表用 ECharts，不用假图或生成图伪造数据；AI 生成图（如宿主提供）不承载需精确呈现的文字，文字放 HTML 层；生成图不得冒充真实主体/证据或伪造项目现场。
- SVG 做 icon、局部装饰与序号 / 功能点增色，不做大型结构图 / 主视觉；大型机制用 Canvas + HTML 标签或真实图片 + HTML 标注。
- `slides/` 只保留正式 `slide_NN.html`，不放备份或临时页；`renders/` 的正式 PNG 由 `render.py` 生成。
- 页面固定骨架、页脚安全区、最小字号、对比度与无溢出是硬门；正文 <20px 或注释/来源 <18px 必须重排。
- 内部规划标签、来源路径、证据编号、制作状态、无听众价值的伪元数据不得上屏。
- 最终判断看 PNG；修改后未重渲、未看新图不得声称完成。
- 必须由 Standard 自有 exporter 生成 PPTX；`present.html` 是必交付产物，不能用 PPTX 或其他文件代替。
- Review 最多 3 次受控验收；达到预算停止返工，带 warnings 交付可用成稿，不把 advisory 判成整项失败。

## 10. 确定性脚本速查

| 脚本 | 用途 |
| --- | --- |
| `deck.py init` | 只复制缺失的基础 `base.css`、准备运行资源；不改已有 CSS |
| `deck.py prepare` | 校验计划、同步讲稿、打包字体、准备 echarts；制作前冻结规划 |
| `deck.py asset-register / asset-assign / asset-contact / asset-review / material-figure` | 素材登记、分组、联系表、验收状态与页图裁切 |
| `deck.py contact` | 生成全册/指定页联系表 |
| `deck.py build` | 构建 `present.html` 与总览 |
| `deck.py audit` | 交付前确定性审计 |
| `deck.py review-prep` | 一次性完成正式待审前的字体、全册渲染、build 和 audit |
| `render.py --batch` | 批量渲染 HTML → PNG（同一 Chromium 复用） |
| `render.py --pages` / 单页 | 指定页渲染诊断 |
| `font_bundle.py` | 字体打包（prepare/review-prep 自动调用） |
| `image_cutout.py` | 透明主体检查/抠图 |
| `export_pptx/html_to_pptx.mjs` | 唯一 PPTX 导出器 |
`parse_user_docs.py`（Entry 附件解析）与 `fetch_image.py`（图片下载）在 Entry/Stage 4 使用。脚本位置都在 `<SKILL_ROOT>/scripts/`。

## 11. 失败与收口

- `prepare` / `review-prep` 失败：保留错误 JSON 与现有产物；按错误修复对应项，不猜、不绕过。
- `render.py` 失败：读 `_trace/render-issues.json` 与失败页 HTML，修后只重渲指定页；原样重复渲染未修复页不作为进展。
- 可视化能力不可用（`read_image` 不可用或失败）：不得用 HTML/文件尺寸冒充像素验收；保留产物与未验状态，`partial` 交付并说明未验范围。
- 导出失败：保留全部 HTML 与 PNG、讲稿、播放器；`state.status = "partial"`，`last_error` 写原始错误；绝不伪造 PPTX 路径或改用其他工具。
- 交付不以清空 QA 目录为条件；不主动做递归删除。
