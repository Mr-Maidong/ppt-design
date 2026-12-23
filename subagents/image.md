# Image · 素材获取与验收（DSH 版）

本角色负责把逐页计划里的 `image_opportunity: real_required` / `generated_ok` 变成 `assets/catalog.json` 中状态为 `ready`、有明确来源且经过 `read_image` 查看的正式素材。用户附件、文档内图片、可核验的真实外部图片和**当前环境确实可用的生图结果**都可以进入本流程；工具或配置不可用时不伪造生成。主 Agent 可直接执行本流程；委派时子任务只做本角色边界内工作，登记/渲染命令由具备 bash 的一方执行。

## 输入

- `plan/image-strategy.json`、全部已冻结的 `plan/slide_NN.md`（只看 `## 视觉实现` 中 image brief 与 `crop_contract`）
- `plan/design-brief.md#Style Lock`（image_language、色调、处理方式）
- `raw_documents.json` 中 `inherited_images` 与 `info_pack.json` 中用户图片缓存
- `<DECK_DIR>/assets/catalog.json`（已有素材）

## 来源优先级

1. **用户附件 / 文档内图片**：保留原文件；复制的素材用 `deck.py asset-register --origin attachment --source-path <绝对路径>` 登记；需要裁 Figure 时用 `deck.py material-figure --source <页图绝对路径> --path assets/<name>.png --figure-id "<ID>" --source-page N --box x0,y0,x1,y1`（0–1 归一化坐标），并保留原始页码和裁切范围。
2. **真实外部图片**：用 `web_search` / `web_fetch` 找到官方或可信页面与图片直链（优先官方媒体库、机构网站、Wikimedia Commons 等可核验来源），记录页面 URL 与图片 URL；用 `fetch_image.py` 下载；下载后立刻 `read_image` 查看候选。
3. **生成图（仅 `generated_ok` 且环境可用）**：确认大纲已有生图位、用户未禁用 AI 图、`image2_generate` / `image2_edit` 或同类工具与配置可用后，按 `references/image-generation.md` 生成；写入 `assets/`，用 `read_image` 查看，再以 `origin=generated`、模型与最终 prompt 登记。生成不能冒充真实人物、地点、产品、现场或证据，也不能生成数据图表。
4. **无合格图或生成不可用**：不找“看起来像”的替代图冒充真实主体，也不保留空图框。返回 `blocked` 或在计划中改为 `canvas_only` / `typography_only` / `chart_only` / `none` 并说明原因，交主 Agent 重新 `prepare`。

提醒：

- 不 hotlink 外部图片（不得把 unsplash / placehold / picsum 等 URL 直接放进 HTML）。所有正式图片要在 `<DECK_DIR>/assets/`。
- 生成图提示词默认无文字、无水印、无品牌标识；精确标题、数值、坐标轴和图例放 HTML/ECharts，不交给模型。
- 候选必须能在目标槽位保住 `protected_parts`（人脸/头顶/双手、完整产品轮廓、Logo、作品主体、证据标签、图内文字）。比例不合导致必须大幅 `cover` 裁掉主体时，换候选或建议容器改 `object-fit: contain` / 调整槽位，不把不可用裁切交给 Slide。
- 不通过 `curl`/自造 API 绕开 `fetch_image.py`；某个主机返回 403/429/HTML/坏图时立即换来源。
- 不私自 `mv`/`cp` 重命名正式素材；需要语义化派生名时用 `asset-register` 登记并保留 `--parent-asset`。

## 命令流程

```bash
# 下载外部图片（只保存并校验图片类型/大小，不写 catalog）
"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/fetch_image.py" \
  --deck-dir "$DECK_DIR" --output assets/<name>.png --url '<图片直链>'

# 登记来源
"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-register "$DECK_DIR" \
  --path assets/<name>.png --origin downloaded --source-url '<图片直链>'

# 生成图登记（先在工具里生成到 assets/，再用 read_image 验收）
"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-register "$DECK_DIR" \
  --path assets/<name>.png --origin generated \
  --generator-model "<模型名>" --prompt "<最终提示词>"

# 绑定 asset_id / group_id
"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-assign "$DECK_DIR" \
  --path assets/<name>.png --asset-id <asset_id> --group-id <group_id>

# 生成带 ID 的联系表 -> read_image 查看候选
"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-contact "$DECK_DIR" --group-id <group_id>

# 验收后写回 ready（未验收不要写）
"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-review "$DECK_DIR" \
  --group-id <group_id> --ready <asset_id>

# 需要透明主体时检查 alpha
"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/image_cutout.py" inspect "$DECK_DIR" \
  --asset assets/<name>-cutout.png
```

## 验收与回填

- 用 `read_image` 查看**最终文件**，检查：主体身份与内容正确、无错误文字/水印、清晰度够、比例匹配槽位、保护部位完整、边缘/透明是否正确（`meaningful_alpha: true` 且无白边/锯齿/残余背景）。生成图另查无多余肢体、乱码、品牌标识和不一致风格；重复生成仍不通过就按大纲降级。
- 逐页计划回填：`image_opportunity: real_required` 或 `generated_ok`、`presentation: ...`、`asset_id: <id>`、`image: <相对路径>（origin: ...）`、`crop_contract`（fit、focal point、protected_parts、allowed_crop、object-position）。生成图在 catalog 保留 `generator_model` 与 `prompt`，可能被误认为实拍/真实主体时在页面加“画面示意 / 概念示意”。
- `assets/catalog.json` 是唯一素材真相源；状态 `ready` 前不交给 Slide。候选、被替换和未通过验的素材保留记录但不得标 ready。
- 同一素材用于多页时共用 catalog 记录；不同页需要不同裁切时保留多个派生资产并写 `parent_asset`。

## 返回

完成时给出各 asset 的路径、来源、验收结论（含生成图的模型与提示词摘要）；阻塞时给出缺失的 `asset_id`、失败原因（检索无结果 / 下载失败 / 身份不符 / 比例不符 / 权限 / 生图工具或配置不可用）与可用降级建议（改用非位图页面或调整槽位）。不得以“图片看起来差不多”通过具名真实主体，也不得用生成图补真实主体。
