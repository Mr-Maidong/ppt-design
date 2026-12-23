# ppt-design

面向 DeepSeek Harness（DSH）的 PPT 设计制作技能。按固定流程把文档、素材或主题制作成可编辑的 PPTX：

1. **Entry**：解析材料与证据
2. **Story**：确认唯一大纲
3. **Standard**：确定设计系统、逐页 HTML、渲染看图、验收并导出

默认交付 `present.html` 与 `.pptx`。完整规范与工作流见 [SKILL.md](SKILL.md)。

## 安装

```bash
git clone https://github.com/Mr-Maidong/ppt-design.git ~/.dsh/skills/ppt-design
cd ~/.dsh/skills/ppt-design
bash scripts/check.sh
bash scripts/bootstrap.sh  # 仅首次使用或 check.sh 提示环境未就绪时
```

## 使用

在 DSH 中直接说明要制作或美化 PPT，例如「用 ppt-design 做一份产品介绍 PPT」。技能会按 Entry → Story → Standard 的顺序执行；需要确认的节点会向你提问，具备生图能力时还会询问 AI 生图尺度（少量点题 / 关键页主视觉 / 全册氛围 / 不用 AI 图）。

## 目录

| 路径 | 内容 |
| --- | --- |
| `SKILL.md` | 技能入口与固定流程 |
| `references/` | 设计规则、版式、质量检查与流程规范 |
| `subagents/` | 幻灯片、图片与评审子代理提示词 |
| `scripts/` | 解析、渲染、检查与 PPTX 导出脚本 |
| `assets/` | 内置 ECharts 等前端资源及许可 |
| `requirements.txt` | Python 依赖 |

## 运行时

`scripts/py` 与 `scripts/node` 会加载 DSH 的 PPT 运行时，默认位于 `~/.cache/dsh-ppt`。`scripts/bootstrap.sh` 负责创建 venv、安装 Python 和 PPTX exporter 依赖并准备浏览器字体。`scripts/export_pptx/node_modules` 不纳入版本控制，由 bootstrap 安装。
