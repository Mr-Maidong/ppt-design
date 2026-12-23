---
name: ppt-design
description: 制作、续改或重做 PPT/PPTX/HTML 演示文稿（设计模式）。当用户要求做一份 PPT、汇报材料、产品介绍、路演、培训课件或演示文稿，提供了 docx/pdf/md 等材料，或给出已有 ppt_decks 任务目录要继续修改时使用。流程固定为解析材料 → 唯一大纲 → 设计系统与逐页 HTML → 渲染看图 → 导出 PPTX。
---

# PPT 设计制作（DSH 版）

按 SenseNova 演示套件的 **设计模式** 链路制作演示文稿：Entry（材料与证据）→ Story（唯一大纲）→ Standard（设计、HTML、渲染、验收、导出）。三个阶段必须顺序执行，不得跳步；每个阶段开始前完整读取对应参考文件：

| 阶段 | 必须先读 | 产出 |
| --- | --- | --- |
| Entry | `references/entry.md` | `<DECK_DIR>/task_pack.json`、`info_pack.json`、`raw_documents.json`、`research/report.md` |
| Story | `references/story.md`；`references/layout-patterns.md` §0 | `<DECK_DIR>/outline.md`（唯一叙事真相源） |
| Standard | `references/standard.md` | `plan/`、`base.css`、`slides/`、`renders/`、`speech.md`、`present.html`、`<DECK_ID>.pptx` |

本技能只有一个模式：静态设计模式。默认交付 `present.html` + `.pptx`；用户明确只要 HTML 时省略 PPTX。不提供快速模板模式、动态动画模式、DSL/XML 模式；遇到明确要求这些形式的任务，先说明本技能范围再确认是否继续。已有 PPTX 的原位编辑不在本技能范围内；本技能制作的 deck（`ppt_decks/<deck_id>/`）可继续修改。

## 工具与路径（DSH）

- **Skill 根目录**：取 `skill` 工具回执里的 `Base directory for this skill` 绝对路径，记为 `SKILL_ROOT`；后续所有脚本都用这个绝对路径，不用当前目录猜、不复制脚本到别处。每次 bash 调用前可先 `SKILL_ROOT="<绝对路径>"`。
- **运行时**：首次使用先执行 `bash "$SKILL_ROOT/scripts/check.sh"`；若未就绪，执行一次 `bash "$SKILL_ROOT/scripts/bootstrap.sh"`（创建 Python venv、安装依赖、准备 OFL 字体与浏览器、安装 PPTX exporter 依赖）。不要把依赖装进任务目录。
- **命令入口**：不要直接调用裸 `python` 或 `node`。用 `"$SKILL_ROOT/scripts/py" <python脚本> ...` 和 `"$SKILL_ROOT/scripts/node" <js脚本> ...`，它们会加载 `~/.cache/dsh-ppt/runtime.env`（可用 `DSH_PPT_HOME` 覆盖）。
- **用户交互**：需要确认时用 `ask_user_question`（模式、大纲确认、能否修改等）。能从材料或用户原话确定的不要再问。生图能力可用且用户未明确禁用或指定 AI 图尺度时，Story 开始前必须问一次生图尺度（见 `references/image-generation.md`）；用户原话已给尺度就采用，不重复问。
- **看图**：用 `read_image` 查看渲染 PNG、联系表和 PPTX 转出的页面；它返回的图像就是你的像素证据。不要声称看过未调用的图片。
- **检索**：用 `web_search`，必要时 `web_fetch`；结果写入 `research/report.md` 并保留 URL、日期、支持的结论与限制。
- **委派**：默认由主 Agent 连续完成全部制作与验收（这是本技能的标准执行方式）。只有多个已就绪、互不依赖的页组且工作量确实很大时才用 `subagent` 委派；子任务必须拿到完整输入或精确路径、只写自己的页面范围，父级负责渲染、`read_image` 验收、修复和最终导出。
- **交付**：最终回复给出 `present.html` 与 `.pptx` 的真实可点击路径；同时用 `present` 工具发布最终文件。不要伪造不存在的路径。

## 图片能力

开工前先检查当前环境是否真的具备生图能力：当前 agent 工具列表里是否有 `image2_generate` / `image2_edit`（或同类生图工具），以及图像接口、模型与密钥是否可用。只装了插件、没有配置或当前会话没有暴露工具，都不算可用；不得假装已经生成。检查方法与降级路径见 `references/image-generation.md`。

图片来源按此顺序：用户附件 / 文档内图片 → 环境具备生图能力且页面需要概念场景、氛围或风格化主视觉时生成并登记 → 需要真实主体/证据时用 `web_search` + `web_fetch` 找可信来源，再用 `scripts/fetch_image.py` 下载并登记 → 无合适位图时使用排印、ECharts、Canvas + HTML 标签、CSS 几何。不得用假图、占位图、破图或 hotlink 外链；生成图不得冒充真实主体/证据，也不得伪造数据图表。用户明确要求不用 AI 图时，禁用生图，只保留用户素材、真实检索或非位图表达。设计规范中关于“生成图”的条目据此执行。需要氛围、纹理或装饰性主视觉时，优先按用户确认的 `image_scale` 使用生图模型；Canvas 只用于有明确信息关系的结构图，不得手绘背景装饰。

## 固定流程

### 1. Entry（材料与证据）

先 `read` 完整 `references/entry.md`，按其中步骤执行：识别任务与选项 → 用 `pwd -P` 建唯一目录 `<workspace_root>/ppt_decks/<topic>_<YYYYMMDD_HHMMSS>` → 写 `task_pack.json` → 解析附件 → 通读材料并生成 `info_pack.json` → 需要时做定向检索并写 `research/report.md`。Entry 不写页面、不做视觉方案。

### 2. Story（大纲）

读 `references/story.md`，并读 `references/layout-patterns.md §0` 的版式选择矩阵，把 query、全部材料与已完成的 Research 编排成一份 `<DECK_DIR>/outline.md`（页序、每页结论、证据、前后关系、主导关系、版式与图形、页面表达）。

开始 Story 前先确认生图尺度（用多少 AI 图、放在哪些页面）：若生图能力可用、用户未明确禁用 AI 图，且用户原话没有指定尺度，按 `references/image-generation.md` 用 `ask_user_question` 问一次（少量点题 / 关键页主视觉 / 全册氛围 / 不用 AI 图），并把结果写入 `task_pack.choices.image_scale`。用户未选择或明确授权你决定时默认 `key_pages`；生成能力不可用或用户禁用时不得写生图位。

Story 完成后：

- 有配图机会的页面，按 `references/image-generation.md` 在 `outline.md` 写出 `### 配图与生图`：位置、方式、用途、画面、比例与约束。环境具备生图能力时写清需要生图的位置；无能力或用户禁用 AI 图时，不得写空头生成计划。
- `execution_depth=standard`：展示一行叙事摘要和 `outline.md` 绝对路径，调用一次 `ask_user_question` 确认继续或修改；用户已说“直接做/不用确认”时跳过。修改意见先交回 Story 更新同一份大纲并重新确认。
- `execution_depth=draft`：直接继续，同时告知大纲路径。

### 3. Standard（设计、制作、验收、导出）

读 `references/standard.md`，按其中阶段 0–5 执行：补齐 `plan/design-brief.md`、`plan/deck.md`、逐页计划 → `deck.py init` / `prepare` → 素材获取与登记 → 写 `slides/slide_NN.html` → `render.py --batch` → `read_image` 逐页检查并修正 → `deck.py review-prep` → 按 `subagents/review.md` 正式 Review 并写最终合同 → 运行 Standard 自有 exporter 生成 PPTX → 用 `read_image` 看导出后的页面（可先用 LibreOffice/PDF 转图）确认 → 交付。

生图位在 Standard 阶段执行前必须先确认工具与配置仍可用；生成结果按 `references/image-generation.md` 保存、登记、验收，再进入页面制作。生成失败时按大纲的降级方案回到真实检索 / 用户素材 / 非位图，不留下空图框。

严禁用其他工具或 python-pptx 生成/替代 PPTX；导出失败时保留 HTML 产物，状态记 `partial` 并写明原因。

## 事实与质量红线

1. `outline.md` 是页数、页序、标题、核心结论和内容关系的唯一真相源；Standard 不研究、不改写大纲、不增删页、不新增事实。事实不足返回 Entry/Story。
2. 用户材料是事实来源，外部检索只做补充并标明来源；区分事实、推断与待确认项，不编造数字、引文、界面或截图。生成图只作概念/氛围示意，不冒充真实主体、现场或证据；可能被误认为实拍时按需标注“画面示意 / 概念示意”。
3. 最终判断看最新 PNG。修改 HTML/CSS/字体后必须重渲并用 `read_image` 复查；未看新图不得声称通过。
4. 屏显文案不得出现内部标签、文件路径、证据编号、制作状态或无意义伪元数据；不得使用 emoji / Unicode 图标。
5. 正文字号不低于 20px，注释/辅助说明不低于 18px；放不下时减少重复内容、调整层级，确需拆页返回 Story，不缩字硬塞。
6. `present.html` 始终是必交付产物；`static_postprocess` 含 `pptx` 时 `.pptx` 同为必交付产物。
7. 复用已有任务目录时不要新建 `task_pack_v2.json`、`outline_v2.md` 或第二个目录；以磁盘真实产物为准，从最早缺失的必要产物继续。
8. **功能页不是界面原型**：不把 tab、筛选、搜索、分页、表头、列表行、工具栏或整屏 dashboard 搬上屏，也不以“界面结构示意”替代功能叙事；产品特色页也不以与功能无关的运行 KPI、轨迹统计或距离排行图填充，只有页面职责就是数据分析时才使用这类图表。先提炼 2–4 条功能论点和一个代表性局部。正文/说明句行距 ≥1.5。ECharts 与 Canvas 在 PPTX 中一律以渲染后的图片嵌入，不做 native chart。
9. **基础卡面去模板感**：默认不用 1px 全包围边框、圆角卡 + 左侧彩条或大圆角左粗边；卡片用明度层次、低对比同色系简渐变和轻软阴影衬托，圆角保持克制。无品牌或题材依据不用紫色 / 靛紫及紫蓝、靛粉渐变；阴影不要重黑硬边，不用无主题的霓虹发光。
10. **版式服从信息关系**：Story 在大纲阶段先判断每个内容页的主导关系（结论 / 对比 / 并列 / 顺序 / 时间 / 循环 / 因果 / 层级 / 矩阵 / 漏斗 / 放射 / 定量证据 / 空间 / 场景 / 功能机制），再选版式家族和图形；一个内容页只承担一种主导关系，两种以上就拆页或删支线。封面 / 章节 / 结尾按特殊页系统确定识别、氛围和转折职责，不硬套关系图。不用鱼骨、循环、矩阵、靶心等复杂图形硬套内容，不把“看起来高级”当选择依据。
11. **Canvas 只画信息关系，不画装饰背景**：Canvas 只用于有明确节点、连线、路径、层级或数据关系的结构示意图；不得用 Canvas 手绘背景光晕、粒子、星图、波纹、纹理、渐变、抽象几何或装饰线条。需要氛围、纹理、装饰性主视觉时，优先按 `references/image-generation.md` 和用户确认的 `image_scale` 使用生图模型；用户禁用 AI 图或生图不可用时，改用用户素材、真实图片、简单 CSS 色场或排印，不要用 Canvas 模拟生图背景。

## 恢复已有任务

用户给出 deck 目录，或当前目录已存在 `task_pack.json` 时：读取 `task_pack.json`、`info_pack.json`、磁盘文件；以磁盘上的 `outline.md` 为叙事真相；已存在的页面/渲染/产物不因状态字段滞后而重做；从最早缺失阶段继续。修改标题、结论或事实先走 Story 更新同一 `outline.md`，再重做受影响页面及派生 PPTX；仅 PPTX 缺失时只重跑 exporter。

## 参考文件路由

- 阶段流程：`references/entry.md`、`references/story.md`、`references/standard.md`
- 工具与交付契约：`references/dsh-tool-contract.md`
- 图片生成规划与执行：`references/image-generation.md`、`references/capability-policy.md`
- 设计/规划/质量：`references/planning-contract.md`、`references/design-rules.md`、`references/design-styles.md`、`references/layout-patterns.md`、`references/quality-checklist.md`、`references/fonts.md`、`references/editing-contract.md`
- 角色说明：`subagents/slide.md`、`subagents/review.md`、`subagents/image.md`
- 确定性脚本：`scripts/deck.py`、`scripts/render.py`、`scripts/parse_user_docs.py`、`scripts/fetch_image.py`、`scripts/export_pptx/html_to_pptx.mjs`
