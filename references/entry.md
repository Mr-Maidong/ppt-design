# Entry · 任务建立、材料解析与定向证据补充

Entry 只负责：识别任务、建立唯一任务目录、写任务包与材料包、解析附件、理解材料、做必要的定向检索。**不写大纲、不做视觉方案、不生成页面。**

命令中的 `<SKILL_ROOT>` 是本次 skill 工具回执的绝对路径；`<DECK_DIR>` 是本阶段创建的绝对目录。Python 统一用 `"$SKILL_ROOT/scripts/py"`。

## 1. 识别任务

从用户 query、附件和已有上下文提取：

- 角色、受众、场景、页数、语言（默认跟随用户主要语言）、交付格式、明确的设计要求；
- 用户提供的全部附件绝对路径；已有任务目录（含 `task_pack.json`）时直接走“恢复规则”；
- 交付格式：默认 `static_html` + PPTX；只有用户明确说“只要 HTML/不要 PPTX”时才把 `static_postprocess` 写为 `[]`；
- 页面尺寸：默认 1600×900；用户指定像素尺寸时记录并在 init 时传入。

**任务选择（Entry 给默认值，不阻塞追问；生图尺度除外）：**

| 选择 | 取值 | 默认与说明 |
| --- | --- | --- |
| `execution_depth` | `standard` / `draft` | 默认 `standard`：Story 前做至少一次定向外部检索，Story 后确认大纲。用户明确要“草稿/先出方向”时可 `draft`：跳过外部检索与大纲确认。不提供 `deep`。 |
| `choices.output` | `static_html` | 固定；`ppt_mode` 写 `standard`。不提供动态/dazzle。 |
| `design_richness` | `restrained` / `rich` / `high_creative` | 默认 `rich`；政企、学术、法务等克制场景可选 `restrained`，发布会/品牌创意可选 `high_creative`。用户明确指定时采用。 |
| `image_scale` | `minimal` / `key_pages` / `ambient` / `off` | 只有生图能力可用且用户未禁用 AI 图时才需询问：Story 开始前按 `references/image-generation.md` §2 用 `ask_user_question` 问清并把选择写入 `task_pack.choices.image_scale`。用户原话已给尺度就直接采用；跳过或授权你决定时默认 `key_pages`；用户禁用时写 `off`。 |

无生图能力时不要问，也不写生图位；能力状态照常写入 `state.capabilities`。

用户明确禁止联网或要求只用给定材料时，不检索，写 `state.research.skipped_reason = "user_forbidden"`，并在 `info_pack.document_digest.open_questions` 里写清事实覆盖限制。

如果用户要求动态演示、快速模式或原位编辑一个不是本技能制作的 PPTX，先说明当前技能只支持静态设计模式/本技能自己的 deck，询问是否按静态设计模式继续或改用其他工具。不要静默改需求。

## 2. 唯一目录规则

1. 执行 `pwd -P`，把实际返回的完整绝对路径记为 `workspace_root`。
2. 唯一父目录是 `<workspace_root>/ppt_decks/`；目录名是 `<topic_concise>_<YYYYMMDD_HHMMSS>`（主题用简短英文/拼音/中文小写均可，只保留安全字符）。
3. 创建后用 `pwd -P` 回显 `deck_dir`，立即写入 `task_pack.deck_dir`。此后全链路逐字复用该绝对路径。
4. 不使用用户 home 根、Skill 目录、repo 根、`/tmp`、另一个 workspace。无法创建 `ppt_decks/` 时停止并报告权限问题。
5. 已有任务必须复用 `task_pack.json` 里的 `deck_dir`，不新建第二个目录。Skill 安装目录只读，不要往 Skill 目录写产物。

QA 临时文件（只为看图检查的缩略图、裁片）不入库；正式产物和其引用的素材都放 `<DECK_DIR>`。

## 3. `task_pack.json`

创建目录后立即写入，并在每个阶段边界原地更新（只改相关字段，不重写用户选择和历史完成项）：

```json
{
  "schema_version": "ppt_task_v2",
  "deck_id": "topic_20260729_143015",
  "deck_dir": "/absolute/workspace/ppt_decks/topic_20260729_143015",
  "workspace_root": "/absolute/workspace",
  "ppt_mode": "standard",
  "params": {
    "role": "...",
    "audience": "...",
    "scene": "...",
    "page_count": 8,
    "language": "zh-Hans",
    "image_source": "auto",
    "infographic_source": "echarts"
  },
  "request": {
    "query": "...",
    "source_files": []
  },
  "choices": {
    "execution_depth": "standard",
    "output": "static_html",
    "design_richness": "rich",
    "image_scale": "key_pages",
    "static_postprocess": ["pptx"]
  },
  "state": {
    "status": "preparing",
    "current_stage": "entry",
    "completed_stages": [],
    "research": {"required": false, "executor": null, "mode": null},
    "capabilities": {},
    "artifacts": {},
    "last_error": null,
    "updated_at": "ISO-8601"
  },
  "created_at": "ISO-8601"
}
```

阶段更新约定：开始阶段写 `current_stage` / `status` / `updated_at`；完成时把阶段名加入 `completed_stages` 并把真实存在的产物绝对路径写入 `state.artifacts`（如 `raw_documents`、`info_pack`、`research_report`、`outline`、`speech`、`present_html`、`pptx`、`review_ledger`、`content_fidelity`）；失败时写 `last_error`。文件系统中的真实产物优先于过时状态字段。

## 4. `info_pack.json`

只承载材料与事实信息，不复制运行状态：

```json
{
  "user_query": "...",
  "user_assets": {
    "reference_images": [],
    "reference_image_captions": {},
    "reference_docs": [],
    "reference_docs_failed": []
  },
  "document_digest": {
    "topic_summary": "...",
    "key_sections": [],
    "key_points": [],
    "data_highlights": [],
    "conflicts": [],
    "open_questions": [],
    "inherited_tables": [],
    "inherited_images": []
  },
  "raw_documents": "/absolute/deck/raw_documents.json",
  "research_report": null
}
```

`document_digest` 由主 Agent 阅读完整材料后直接写入。数字、专有名词、时间、单位、材料间冲突必须保真。图片只理解一次：用户上传图片用 `read_image` 读后把说明缓存到 `reference_image_captions[绝对路径]`；文档内图片的说明缓存到 `raw_documents.documents[].inherited_images[].visual_summary`。已有缓存且文件未变时，下游跳过重复读图。

## 5. 解析附件

对 PDF、DOCX、MD、TXT 执行：

```bash
"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/parse_user_docs.py" \
  --files <absolute paths...> \
  --output "<DECK_DIR>/raw_documents.json" \
  --asset-dir "<DECK_DIR>/source_assets"
```

- 保留 DOCX 表格与内嵌图片、Markdown 表格与本地图片、PDF 文本（有 PyMuPDF 时含页图）；继承图片路径必须是 `<DECK_DIR>/source_assets/` 下的绝对路径，写入 `inherited_images[].path`，并随 `raw_documents.json` 交接。
- 一份文件失败时把它记录到 `user_assets.reference_docs_failed`，继续处理其他文件。
- 其他格式（如 PPTX、XLSX、图片）不能解析时记录失败或作为参考图片处理，不要伪造解析结果。

## 6. 理解全部材料

读取 `raw_documents.json` 中全部正文、表格和图片索引；材料较长时用 `read` 分段读完整，不能只看摘要或开头。用 `read_image` 逐张理解相关上传图片与文档内图片（可一次读多张，但每张都要实际形成结论），按缓存字段写入视觉说明。然后生成 `document_digest` 并写 `info_pack.json`。

要点：可直接使用的事实、数据、案例、定义和结论；表格与图片承载的信息；材料间的重复、冲突、时效与口径差异；仍需证据或只能推断的内容。

## 7. 定向外部检索（Standard）

`execution_depth=standard` 且用户未禁止联网时，Story 前至少完成一次真实、定向的 `web_search`：

- 目标只来自用户 query、材料中的时效性风险、关键事实和会影响叙事的明显缺口；优先官方与一手来源。
- 必要时用 `web_fetch` 读原文；为关键结论记录来源标题、URL、日期、支持的结论与未解决限制。
- 停止条件是 Story 所需关键证据已覆盖或缺口已明确，不为扩写漫游；不做 scout、多维拆解或反复补研。
- 把简洁结果写到 `<DECK_DIR>/research/report.md`，写清检索时间、执行者、检索目标、结果与未解决限制。
- 把该路径写入 `info_pack.research_report` 和 `task_pack.state.artifacts.research_report`；`state.research` 写 `required=true`、`executor="entry"`、`mode=null`。
- 检索不可用时 `required=false`、`skipped_reason="search_unavailable"`，把覆盖限制写入 `open_questions` 后继续，不伪造 Research。

Draft 模式默认跳过外部检索，写 `required=false`、`executor=null`、`mode=null`；用户明确要求核查某个事实时可用普通搜索完成该核查。

## 8. 交接 Story 与大纲确认

把同一绝对 `<DECK_DIR>` 交给 Story（开始前读 `references/story.md`）。Story 完成后：

1. 重新读取磁盘上的 `<DECK_DIR>/outline.md`，确认页数、页序和摘要。
2. 若是 `standard` 且用户没有明确要求跳过确认：展示一行叙事概括、已确认的 `choices.image_scale` 和 `outline.md` 绝对路径，调用 `ask_user_question`。若 `choices.image_scale` 尚未确认且生图可用、用户未禁用 AI 图，先按 `references/image-generation.md` §2 补问并写回，再确认大纲：
   - 问题：“是否按此大纲继续制作？”
   - 选项：“按此大纲继续（推荐）”（沿用当前大纲制作）、“需要修改”（先改大纲）。
   用户选择修改或填写意见时，回到 Story 更新同一份 `outline.md` 并再次展示确认；只有选择“需要修改”但没给意见时，问清具体修改点再改。大纲实质变化后必须重新确认。
3. 用户在当前对话中已明确同意该大纲（或明确说“直接做，不用确认”）时，可直接进入 Standard，不重复弹问。
4. 若是 `draft` 或用户明确跳过确认，直接继续，同时告知大纲路径。

## 9. 路由 Standard 与收尾

大纲就绪且确认后，读 `references/standard.md` 并进入 Standard，传入同一绝对 `<DECK_DIR>`、`choices` 和任务参数。不得绕过 Story；Standard 不再研究、不重排页面、不改写大纲。

Standard 完成后由 Entry/主 Agent 核对：

- `<DECK_DIR>/present.html` 存在、覆盖全部页面、可打开；保留它引用的 `slides/`、`base.css`、`assets/`；
- `static_postprocess` 含 `pptx` 时 `<DECK_DIR>/<DECK_ID>.pptx` 存在且通过导出回执，且已经用 `read_image` 检查导出的页面；
- `outline.md`、全部 HTML/PNG、`speech.md`、`_trace/review-issues.md` 存在；Review 最终合同为 `status: ready`、`final_pixels_inspected: yes`、`remaining: none`；
- 把已存在产物的绝对路径登记到 `task_pack.state.artifacts`，状态置 `ready`。任一必需产物缺失或未通过验收时保留现有产物，`state.status = "partial"`，写 `last_error`，如实报告；不得伪造路径或用其他工具补产 PPTX。

最终回复提供 `present.html` 与 `.pptx` 的真实可点击链接，并可调用 `present` 工具发布最终文件。

## 10. 恢复规则

用户给出 deck 目录，或当前目录有明确任务包时：

1. 读取 `task_pack.json`、`info_pack.json` 和磁盘实际文件。
2. 当前 `outline.md` 存在时，以磁盘版本为 Story 真相。
3. Research 报告、outline、页面、渲染图、产物已存在时不因状态字段滞后而重做；从最早一个“必要产物确实缺失”的阶段继续。
4. 用户本轮要求修改标题、结论或事实时，先让 Story 只更新同一 `outline.md` 的受影响项；不因局部修改重做材料或 Research；只失效 Story 之后受影响的页面及其派生 PPTX。若 HTML、PNG、讲稿、播放器完整而仅 PPTX 缺失，只重跑 exporter。
5. 不创建 `task_pack_v2.json`、`outline_v2.md` 或第二个 deck 目录。

## 11. 硬规则

1. Entry 不生成页面、图片或视觉方案。
2. 不静默切换输出格式或设计档位；不新增外部模型客户端、额外 API 配置、通用状态机或大型调度脚本。
3. 不用 mock 数字冒充事实；缺口回到 Research/Story 或明确标示。
4. 可选搜索或图片能力失败时最多尝试一次，随后走无工具路径并记录状态；不伪造结果。
5. 只把真实存在的产物写入 `task_pack.state.artifacts`。
6. 进度反馈：超过约 30 秒的工作要让用户看到有意义的阶段进展（建目录、解析、检索、大纲、制作、验收、导出），不重复复述已确认的选择。
