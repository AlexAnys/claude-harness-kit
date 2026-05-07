# demo-knowledge-base — 项目规则

> 仅供阅读——本 demo 不是可运行 vault。但 CLAUDE.md 是真实写法的样板。

## 项目定位

虚构研究员 Q 的个人 LLM 工具研究 vault。三个跟踪对象：BarFlow / NimbusIndex / Stratus。

## Frontmatter Schema（强约束）

### sources/

```yaml
---
source_files: [raw/{slug}.md]    # 必填，至少 1 项
compiled: YYYY-MM-DD             # 必填
type: source                     # 必填，固定值
tags: [framework, paper|blog|talk, ...]
public: true | false             # 默认 true；false 时 export 排除
---
```

### concepts/

```yaml
---
type: concept                    # 必填
created: YYYY-MM-DD              # 必填
updated: YYYY-MM-DD              # 必填，每次更新必改
sources: [source-slug-1, ...]    # 必填，至少 1 项
confidence: high | medium | low  # 必填
---
```

### synthesis/

```yaml
---
type: synthesis
trigger: query | lint | manual
question: "完整的触发问句"
created: YYYY-MM-DD
sources: [s1, s2]
---
```

## 命名规范

- 文件名：英文 kebab-case，简短，不超过 5 个 token
- entity 页用 `{kind}-{name}` 模式（`tool-barflow.md`、`person-foo-et-al.md`）
- 不要纯拼音文件名（`andelie-kapasi.md` ✗），混合拼写（`andrej-karpathy.md` ✓）

## 隐私分层

源文件 frontmatter `public: false` → 整页排除导出。
段落级隐私 → `<!-- PRIVATE -->...<!-- /PRIVATE -->` 包裹。
本 demo 所有内容都是合成数据，故全部 `public: true`。

## 不变量

- raw/ 不可修改（compiler 只读）
- log.md 只 append，永不重写
- index.md 计数必须与 4 个目录的实际文件数一致
- 任何 wikilink 指向的页必须存在（QA 维度 2）
