# DSH 工具契约

本文件是本技能在 DeepSeek Harness 上的薄适配层：只翻译宿主工具与路径，不降低设计、事实、视觉验收和交付要求。文中各 reference 的旧称按下表映射；凡出现 "Box-Agent 静态新建" 即本技能默认的连续制作流程，凡 "其他环境" 分支不适用于本技能。

## 1. 路径与所有权

- `<SKILL_ROOT>` 只取 `skill` 工具回执里的 `Base directory for this skill` 绝对路径。运行脚本一律 `"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/<name>.py" ...` 或 `"$SKILL_ROOT/scripts/node" "$SKILL_ROOT/scripts/export_pptx/html_to_pptx.mjs" ...`；不依赖 `${SKILL_DIR:-skills/...}`、不猜相对路径、不把脚本复制到任务目录。
- 任务根统一从 `task_pack.deck_dir` 取绝对 `<DECK_DIR>`；所有 bash 命令传入已验证的绝对路径。只有明确的资产键（如 `--path assets/x.png`、`--output assets/x.png`）用 deck 内相对路径。产物直接写 `plan/`、`assets/`、`slides/`、`renders/`、`speech.md`、`present.html`、`<DECK_ID>.pptx`，不要加 `output/` 层。
- 主 Agent 负责 `deck.py`、`render.py`、下载/素材、渲染、看图、Review、build 和导出。委派的子任务只写自己的 `slides/slide_NN.html`（或获准的页组），不写 `renders/`、不导出。
- 不得修改 Skill 安装目录（运行时会写 `~/.cache/dsh-ppt/` 和 exporter 的 `node_modules/`，这些是安装/依赖缓存，不是任务产物）。不得往任务目录写 `.box-agent` 之类的宿主元数据。
- 任务根与 `task_pack.deck_dir` 不一致时停止，不扫描其他 workspace 寻找任务。

## 2. 工具映射

| 旧称 / 常见等价工具 | DSH 实际使用 |
| --- | --- |
| `get_skill(skill_name=...)` | `skill` 工具；阶段文件用 `read` 读取 |
| `read_file` | `read` |
| `write_file` / `append_file` | `write` |
| `edit_file` / `replace` | `edit`（大范围用 `apply_patch`） |
| `terminal(command)` | `bash` |
| `web_search` | `web_search`；需要正文/页面内容时 `web_fetch` |
| `vision_analyze` / `inspect_images` | `read_image`（一次一个文件；可在同一轮并行读多张） |
| `generate_image` / 生图 | 当前 DSH 可用 `image2_generate`（生成）与 `image2_edit`（改图）时按 `references/image-generation.md` 使用；当前会话没有暴露工具或配置不可用时，改用用户附件、真实检索下载或非位图表达（见下）。不得伪造调用结果。 |
| `sub_agent` | `subagent`（不继承上下文）或 `subagent_fork`（继承对话）；仅必要时使用 |
| `request_user_decision` | `ask_user_question`（选项 + 允许自定义） |
| `local_environment(chromium)` | `bash "$SKILL_ROOT/scripts/check.sh"`；未就绪跑 `scripts/bootstrap.sh` |
| `artifact_delivery` / publish | DSH `present` 工具（最终文件卡片）；最终回复给出真实链接 |

`read_image` 返回的图像才算看过。工具结果只显示图片已附加不等于完成视觉判断；不能只靠 HTML、文件大小或渲染日志摘要替代像素检查。

## 3. 视觉检查分批与新鲜度

- 每次检查（逐页初检、制作期修复复验、正式 Review）都必须使用**最新** PNG；修改 HTML/CSS/字体后旧 PNG 立即失效。
- 可以在一轮里调用多个 `read_image`，但每次检查的图片数量以模型上下文能稳定理解为准（建议每批 2–4 张，长册分批覆盖）；看完一批形成结论并记录已覆盖页码与问题，再看下一批。
- 联系表/总览只用来确认跨页亲缘与明显回归，不能替代逐页、特殊页（封面/章节/结尾）和修改页的单页检查。
- 图像读取失败或不可用时：不得假称已看过；保留未验页清单与真实错误，按实际已有产物做确定性检查，必要时 `partial` 交付并说明未验范围。
- `read_image` 读到的实际画面与 `render-issues.json` / bbox 告警冲突时，记录 `checker mismatch` 并保留视觉更好的版本，不要为消警告破坏内容。

## 4. 图片获取与来源

1. **用户附件 / 文档内图片**：最高优先级。复制到 `<DECK_DIR>/assets/` 并用 `deck.py asset-register --origin attachment --source-path <原绝对路径>`；文档内 Figure 先用 `material-figure` 裁切；记录 `material_asset_type`（`attachment-image` / `page-facsimile`）。
2. **真实外部图片**：用 `web_search` / `web_fetch` 找到官方或可信来源与图片直链，然后：

   ```bash
   "$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/fetch_image.py" \
     --deck-dir "$DECK_DIR" --output assets/<name>.png --url '<直链>' [--referer '<页面 URL>']
   "$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-register "$DECK_DIR" \
     --path assets/<name>.png --origin downloaded --source-url '<直链>'
   "$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-assign "$DECK_DIR" \
     --path assets/<name>.png --asset-id <asset_id> --group-id <group_id>
   "$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-contact "$DECK_DIR" --group-id <group_id>
   ```

   `fetch_image.py` 只校验并保存（拒绝非图片内容、限制大小），不自动登记 catalog。下载后必须用 `read_image` 看候选、检查比例/主体/水印/身份，再用 `asset-review --group-id <g> --ready <id>` 写回 `ready`。不得下载后未经查看就标 ready。不得把图片直链写进 HTML（no hotlink、no 占位图）。
3. **生成图**：仅当页面计划为 `image_opportunity: generated_ok`、大纲已有生图位、用户未禁用 AI 图、`task_pack.choices.image_scale` 覆盖该位置且当前 `image2_generate` / `image2_edit`（或同类工具）与配置确实可用时，按 `references/image-generation.md` 生成并落盘到 `assets/`：

   ```bash
   # 生成后把返回的文件登记为 generated（模型与最终提示词一并写入 catalog）
   "$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-register "$DECK_DIR" \
     --path assets/<name>.png --origin generated \
     --generator-model "<模型名>" --prompt "<最终提示词>"
   "$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-assign "$DECK_DIR" \
     --path assets/<name>.png --asset-id <asset_id> --group-id <group_id>
   ```

   先用 `read_image` 看生成结果，检查主体、比例、边缘、文字与水印；通过后 `asset-contact` / `asset-review` 标 `ready`。生成失败、工具或配置不可用时，按第 4 条降级；不得将生成图登记成 downloaded / attachment。
4. **无生成能力、生图尺度不覆盖或没有合格真实图**：不调用也不伪造生图。改用 `canvas_only` / `typography_only` / `chart_only` / `none` 表达（Canvas 只用于信息关系结构图，不得手绘背景装饰），同步更新 `plan/slide_NN.md`、`plan/image-strategy.json`、`design-brief.md` 并重新通过 `prepare`。不要在页面留下空图框、"待生成"或破图。
5. `assets/catalog.json` 是素材真相源：保留 `path`、`origin`、`source_url`、`source_path`、`prompt`/`generator_model`（如适用）、`parent_asset`、`material_asset_type`、`status`、`asset_id`、`group_id`。不手工伪造状态或来源。
6. 图片工作在 DSH 中没有独立 Image Worker，由主 Agent 按 `subagents/image.md` 执行（或按同文件说明委派）。候选、被替换与废弃素材不算正式素材；Slide 只引用 catalog 中 `ready` 且已回填逐页计划的 `asset_id → 实际路径 + crop_contract`。

## 5. 渲染、构建与导出

- 渲染：`"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/render.py" --batch "$DECK_DIR" [--pages NN,NN]`。命令单独执行以保留非零退出码，不要接 `| tail` 或 `; echo`。
- 正式待审：`"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" review-prep "$DECK_DIR" --expected N`；成功回执 `prepared / qa: not-run` 不是验收通过，但它是正式版本的唯一准备入口。消费回执中的 `images`、`review_contact`、`review_ledger`、`next_instructions`，不另造 contact/build。
- Review 通过后写唯一 `_trace/review-issues.md` 的 `## Final review contract`（`status: ready`、`final_pixels_inspected: yes`、`remaining: none`）。最终看图后不再改 HTML/CSS/字体/资源。
- 导出：

  ```bash
  "$SKILL_ROOT/scripts/node" "$SKILL_ROOT/scripts/export_pptx/html_to_pptx.mjs" \
    --deck-dir "$DECK_DIR" --pages-dir "$DECK_DIR/slides" \
    --output "$DECK_DIR/<DECK_ID>.pptx"
  ```

  stdout JSON 的 `success`、`output`、`pages`、`converted`、`failed` 必须核对；`output` 指向文件必须存在。禁止 python-pptx、自写脚本或宿主演示工具替代；失败时保留 HTML、状态记 `partial`、写真实错误，不伪造路径。
- 导出后复核：可用 LibreOffice 把 PPTX 转 PDF（需给一个可写 profile：`soffice -env:UserInstallation=file://$HOME/.cache/dsh-ppt/lo-profile --headless --convert-to pdf --outdir <dir> <pptx>`）；再用本技能 Python 的 `pymupdf` 把 PDF 指定页渲染为 PNG，`read_image` 抽查关键页；发现丢线/错位按 `standard.md` 修复后重走 review-prep → 导出。若没有可用的转图工具，至少核对导出 JSON 与文件存在，并在回复中说明做了哪一层复核。

## 6. 最终交付

- `present.html` 始终必须存在；`static_postprocess` 含 `pptx` 时 `.pptx` 同时必须存在。最终回复给出两者的真实可点击链接，并保留 `present.html` 引用的 `slides/`、`base.css`、`assets/`。
- 用 `present` 工具发布最终交付文件（通常 `.pptx` 与 `present.html`，最多 4 个）；`present` 不是验收步骤，验收仍以最终像素、review 合同和产物核验为准。
- 最终日志/回复不出现密钥、Authorization、内部 prompt 或敏感配置。

## 7. 失败处理

- 工具调用失败、超时或权限拒绝：保留原始错误和已有产物；同一失败最多重试一次，仍失败则走降级或如实报告阻塞，不搜索/修改 DSH 源码或 Skill 安装代码来绕过。
- 依赖缺失：运行 `scripts/bootstrap.sh` 一次；仍失败时报告缺的依赖与影响范围（例如无法渲染则不能交付最终版本），不伪称已运行。
- 子任务失败或未自然收尾的结果不能当成成品；父级必须重新检查产物。
- 渲染/导出/看图不可用时，不降低合同：保留可用 HTML，按实际验证范围记 `partial` 与未验项，不伪造 `ready`。
