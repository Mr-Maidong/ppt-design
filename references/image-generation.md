# Image Generation · 生图位规划与执行

本文件补足宿主可用的图片生成能力。是否具备能力取决于**当前会话实际暴露的工具与配置**，不能只看插件名、安装记录或历史经验。用户明确要求不用 AI 图、必须实拍时，整册停用本流程。

## 1. 开工前检查

1. 查看当前 agent 的工具列表：是否有 `image2_generate` / `image2_edit`，或当前宿主提供的同类生图工具。没有工具就只能走真实检索、用户素材或非位图表达，不得伪造调用结果。
2. 检查配置是否真的可用。DSH Image Studio 的设置位于当前 profile 的 `image2/settings.json`（无 profile 变量时回落到 `~/.dsh/image2/settings.json`）；只检查 endpoint、model 和“是否已有密钥”，不要在命令、日志、计划里回显密钥。必要时调用接口的 `/models` 确认所选模型存在。
3. 把结论写入 `task_pack.state.capabilities.image_generation`：`available` / `unavailable` / `failed`，同时写 `source`、非敏感错误摘要和 ISO 时间。不要用“插件已启用”替代可用性验证。
4. 只有工具与配置都可用时，Story 才能把页面规划为生图；工具缺失、密钥缺失、模型不可用或网络失败时，回到 `capability-policy.md` 的降级路径。

## 2. 先询问用户生图尺度（必问）

环境生图能力为 `available`、且用户未明确禁用 AI 图时，**Story 开始前必须用 `ask_user_question` 问一次**：“这套 PPT 的 AI 生图尺度（用多少 AI 图、放在哪些页面）想要哪一档？” 给出四个选项：

| 值 | 档位 | 执行含义 |
| --- | --- | --- |
| `minimal` | 少量点题 | 只在封面或 1–2 个关键画面用生成图；其余用用户素材、真实图片、图表、排印或结构示意图。 |
| `key_pages` | 关键页主视觉 | 封面、章节页、重点内容页用生成主视觉；普通内容页用真实素材、图表或排印，不为每页铺生成背景。 |
| `ambient` | 全册氛围 | 重点页有主视觉，多个内容页也可用生成氛围背景；仍需全册统一的背景配方，不逐页随机生成。 |
| `off` | 不用 AI 图 | 不调用生图，只用用户素材、真实图片或非位图表达。 |

- 每个任务只问一次，不按页反复追问；恢复已有任务时沿用已记录的 `task_pack.choices.image_scale`，不重复问。用户原话已明确尺度或明确“不用 AI 图”时直接采用，不再重复问；用户明确授权“你决定”或跳过问题时默认 `key_pages`。
- 把最终选择写入 `task_pack.choices.image_scale`。它约束 AI 生图的覆盖范围，不改变按槽位决定画幅比例、按页面需要做配图机会判断的要求。
- 生图能力不可用时不要问，也不要把默认档当成可用：不写生图位，回到 `capability-policy.md` 的降级路径。

## 3. 在大纲里写出生图位

Story 在逐页大纲中判断配图机会。需要生图或有明确图片机会的页面，写一节：

```markdown
### 配图与生图

- 位置：页面右侧 2/5 的主视觉位 / 章节页满幅背景 / 封面背景。
- 方式：生成图。
- 用途：提供场景临场感，不承担数据或事实证明。
- 画面：林区暮色、四足机器狗沿山脊巡护，主体偏右，左侧留暗部放标题。
- 比例：16:9，主体不贴边。
- 约束：无文字、无水印、无品牌标识；不冒充实拍；不可用时降级为设备线框 + 暗色背景。
```

- “位置”写成页面方位和所占画幅即可，不写像素、CSS、组件名或坐标。
- “方式”区分生成图 / 真实检索 / 用户素材 / 非位图；用户禁用 AI 图或环境无生图能力时，不得写“生成图”。
- “画面”要具体到主体、场景、构图、光线、色调与留白，不只写“科技感背景”“高级氛围”。
- 每页都要做图片机会判断；没有图片机会时保持非位图表达即可，不要为凑图写生图位。
- 大纲的生图位是 Standard 的输入：逐页计划的 `image_opportunity`、`image_opportunity_reason` 与图片 brief 必须承接它，不得静默删掉。

## 4. 什么时候生成，什么时候取真图

- **生成图**：概念场景、氛围主视觉、风格化插画、未建成/未出现的空间、抽象背景、成套主视觉的风格统一。生成图不承担数据图表，也不替代产品界面截图或事实证据。
- **背景与装饰**：封面/章节页的氛围背景、纸张纹理、墨迹、舞台光、抽象环境背景等，属于生成图优先场景。用户确认的 `image_scale` 允许时，用生图模型生成位图；不要用 Canvas/JS 手绘光晕、粒子、纹理、渐变或抽象装饰来冒充生图背景（Canvas 只用于有明确信息关系的结构图）。
- **真实检索 / 用户素材**：具名真实人物、地点、建筑、产品、作品、品牌、历史现场、案例、用户提供的项目实拍。检索或附件不可得时，必须改为非位图表达，不能用“看起来像”的生成图冒充。
- **数据与精确文字**：交给 ECharts / Canvas / HTML；不把数字、坐标轴、表格、界面控件交给生图模型。
- 生成画面上屏时，如可能被误认为实拍或真实主体，加 `画面示意` / `概念示意`；纯抽象背景可不加，但不得写成真实记录。
- 同一 deck 生成图共用一套 `image_language`（写实摄影 / 编辑插画 / 概念渲染等）和调色板；优先先生成一张风格基准，再用相同风格词扩展，必要时用 `image2_edit` 改图。

## 5. 提示词与画面合同

- 写清主体、动作/状态、环境、构图方向、焦段/视角、光线、色调、材质、背景留白、禁止项。留白要给排版让位。
- 默认 `no text, no watermark, no logo, no signage`；精确标签、数字、标题放到 HTML 层。
- 具名真实人物、品牌、logo、可识别人像与受保护角色不生成；需要它们时走真实素材。
- 生成比例服从最终槽位（16:9 / 4:3 / 1:1 / 3:4 / 9:16），不生成一张再暴力裁掉主体。透明拼贴元素写清 `background: transparent` 并检查真实 alpha。
- 提示词与模型、尺寸、quality/background 设置要记录到素材目录；不要只留图片、不留来源。

## 6. 生成与素材登记

执行阶段优先用当前宿主暴露的工具，例如：

```text
image2_generate(prompt, size, quality, background, outputDir)
image2_edit(image, prompt, mask?, size, quality, background, outputDir)
```

- 生成/改图结果落到 `<DECK_DIR>/assets/`；优先在调用时指定 `outputDir` 到 `assets/`，避免在别的目录生成后再补拷。
- 生成后用 `read_image` 看最终文件，检查主体正确、无乱码/水印/多余肢体、边缘/透明、比例和风格一致；不通过就重生成，重复失败按大纲降级。
- 用真实 origin 与模型信息登记，不把生成图伪装成下载图：

```bash
"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-register "$DECK_DIR" \
  --path assets/<name>.png --origin generated \
  --generator-model "<模型名>" --prompt "<最终提示词>"
"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-assign "$DECK_DIR" \
  --path assets/<name>.png --asset-id <asset_id> --group-id <group_id>
"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-contact "$DECK_DIR" --group-id <group_id>
"$SKILL_ROOT/scripts/py" "$SKILL_ROOT/scripts/deck.py" asset-review "$DECK_DIR" \
  --group-id <group_id> --ready <asset_id>
```

- 逐页计划写清 `image_opportunity: generated_ok`、`image_opportunity_reason`、`presentation`、`asset_id`、`image`（含 `origin: generated`）、`crop_contract`；`assets/catalog.json` 保留 `generator_model` 与 `prompt`。
- 生成图用于 PPT 时按普通图片嵌入，不做 native chart；若生图不可用，不保留空图框、“待生成”或占位图，必须改回真实检索 / 用户素材 / 非位图。

## 7. 验收

- 逐页看最终像素，不只看生成结果缩略图；检查画面内容是否服务本页结论、主体是否被裁坏、文字是否可读。
- 检查生成图与全册风格、色彩、颗粒、留白是否同一套；不要每页各生成一种风格。
- 生成图不得伪造数据、坐标、真实产品功能、真实人物/地点/事件，不得让听众误以为这是项目实拍或证据。
- 若生成图没有兑现大纲中的生图位，或成稿静默退回纯文字，按 `quality-checklist.md` 的“配图机会已兑现”记问题并修复。
