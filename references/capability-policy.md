# DSH 可选能力选择规则

本技能在 DSH 上使用以下能力，按实际可用性降级：

1. **普通搜索 / 抓取**：`web_search` 与 `web_fetch`。可用时做 Entry 定向检索；明确调用失败或宿主不提供时，记为不可用并跳过外部 Research。
2. **真实图片获取**：先用用户附件与文档内图片；其次用 `web_search` / `web_fetch` 找到可信来源，再用 `scripts/fetch_image.py` 下载并登记。真实主体、地点、产品、人物和证据必须走这一路。
3. **图片生成**：先看当前会话是否暴露 `image2_generate` / `image2_edit` 或同类工具，并确认当前 profile 的接口、模型与密钥可用（DSH Image Studio 设置见 `references/image-generation.md`，不得回显密钥）。可用时先按 `references/image-generation.md` §2 问清用户生图尺度并写入 `task_pack.choices.image_scale`，再由 Story 写生图位、Standard 生成并登记 `origin=generated`；工具缺失、未配置或模型不可用时按真实图片/非位图降级。不得伪造调用结果，也不得用生成图冒充真实主体/证据。
4. **看图**：`read_image`。不可用或读取失败时不能伪称完成像素验收；保留未验清单并如实交付 `partial`。
5. **委派**：`subagent` / `subagent_fork` 可用时可用于独立页组；不可用时由主 Agent 连续完成。

## 状态记录

使用某项能力后，在 `task_pack.state.capabilities` 中更新：

```json
{
  "web_search": {"source": "native", "status": "available", "last_error": null, "updated_at": "ISO-8601"},
  "image_search": {"source": "none", "status": "unavailable", "last_error": null, "updated_at": "ISO-8601"},
  "image_generation": {"source": "none", "status": "unavailable", "last_error": null, "updated_at": "ISO-8601"}
}
```

- `source`：`native`（宿主工具，如 `image2_generate`）、`bundled`（本技能脚本如 `fetch_image.py`）或 `none`。
- `status`：`available`、`unavailable` 或 `failed`。
- 只记录非敏感错误摘要；不得记录 key、Authorization header 或完整请求。
- 能力状态用于恢复和定位，不得反向改变 Story 或输出合同。

## 无能力路径

- 搜索不可用：跳过外部 Research，Story 基于用户材料继续，并在 `info_pack.document_digest.open_questions` 与 `task_pack.state.research` 写明覆盖限制。
- 真实图片不可得：相关页改用排印 / ECharts / 结构化示意图（Canvas 只用于信息关系） / 简单 CSS 色场等非位图表达，重新通过 `plan` 检查和 `deck.py prepare`；不保留空图框、破图、占位图或“待生成”文字。不得用 Canvas 手绘氛围装饰背景。检索与生成不互相冒充。
- 生成不可用：大纲不写生图位，或按已写的降级方案改用真实检索 / 用户素材 / 非位图；氛围背景改用简单色场或排印，不用 Canvas 手绘装饰。不保留“待生成”占位、不把生成失败悄悄当成纯装饰删除。用户明确禁用 AI 图时直接停用生成，不因工具可用而绕开用户要求。
- 看图不可用：不得伪填 `final_pixels_inspected: yes` 或 `ready`；保留产物与真实错误，交付时说明未验范围。
- 导出依赖不可用：保留 HTML 产物，状态 `partial` 并写原始错误；不伪造 PPTX 路径。
