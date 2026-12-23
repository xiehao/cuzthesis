# GB/T 7714—2025 参考文献技术路线评估（第八阶段 8.1）

## 1. 学校模板要求

上传的《（自然科学版）浙江传媒学院学位论文 Word 版参考模板》在“参考文献”部分明确标注 GB/T 7714—2025，并给出顺序编码制示例。模板列出的资源类别包括：普通图书、在线图书、期刊、论文集/会议集、报告、学位论文、专利、标准、专著中析出文献、报纸中析出文献、档案资源和电子资源。

模板示例采用方括号顺序编码（如 `[2]`、`[70,83]`、`[255-256]`）。已使用 `python-docx` 检查原始 Word 模板正文示例的字符格式：这些引用对应的 Word run 均设置 `font.superscript = True`，包括带页码的 `[258]63`、`[258]89-92`。因此本项目的明确要求是：**正文数字引用必须采用方括号上标形式**，不能使用行内方括号数字。

国家标准信息平台记录：GB/T 7714—2025 于 2025-12-02 发布、2026-07-01 实施，全部代替 GB/T 7714—2015。项目当前日期已晚于实施日期，因此新开发应以 2025 版为目标。

## 2. 现状审计

- `bibliography/gbt7714-unsrt.bst` 和 `bibliography/gbt7714-plain.bst` 文件头均来自 CTeX-org `gbt7714-bibtex-style` 的 2015 numerical/author-year 实现，文件版本为 2019/01/02 v1.1。
- `styles/artratex.sty` 当前默认走 `natbib + BibTeX`，数字顺序编码使用旧 `gbt7714-unsrt`。
- 本科正文和任务书/开题/综述仍使用 `\citet`、`\citep`、`\bibliography` 等 natbib/BibTeX 接口。
- 硕士主文档参考文献暂时注释，尚未完成后端接入。
- 开发容器有 Biber 2.20 和 BibLaTeX，但 `gbt7714.sty` 是 2022/10/03 v2.1.5；未安装当前 GB/T 7714—2025 BibTeX 样式，也未安装 `gb7714-2025.bbx/cbx`。容器中 `bibtex` 可执行程序缺失。

因此，当前环境不能验证任何 GB/T 7714—2025 样式的真实排版输出。不能把通用 `biblatex numeric-comp` 的成功构建误称为国标样式通过。

## 3. 候选方案

### A. 更新 BibTeX + natbib

候选实现：`gbt7714` 宏包的新版本。CTAN/上游资料显示 2026 年版本提供 `gbt7714-2025-numeric` 与 `gbt7714-2025-authoryear` 样式，并兼容 natbib。

优点：
- 最大程度保留现有 `\citet`、`\citep`、`\bibliography` 代码；
- 对本科旧论文工程迁移成本较低；
- 可以继续使用 BibTeX 工作流。

风险/待验证：
- 必须安装确实包含 2025 样式的新版，而非当前容器中的 2.1.5；
- BibTeX 数据模型和标准条目类型较有限；数据集、预印本等新资源类型如何表达、是否有规范映射，需要逐项实测；
- 需要确认上游样式对模板示例中的所有类型和标点细节的覆盖情况。

### B. biblatex + biber + biblatex-gb7714-2025

候选实现：`biblatex-gb7714-2015` 包中提供的 `gb7714-2025` 数字样式（包名保留 2015 是历史命名，不代表只支持 2015 版）。上游/CTAN 当前资料列出 2025 样式，并有 2026 年维护版本。

优点：
- Biber/BibLaTeX 数据模型更丰富，适合 dataset、online、software、preprint/eprint 等结构化类型；
- Unicode、姓名解析、日期、DOI/URL 等字段处理更灵活；
- 本地已具备 Biber 2.20 和 BibLaTeX 基础包。

风险/待验证：
- GB/T 7714—2025 专用样式未安装；
- 需要调整 `\bibliography` / `\bibliographystyle` 到 `\addbibresource` / `\printbibliography`；
- 可通过 `biblatex` 的 `natbib=true` 兼容层尽量保留 `\citet` / `\citep`，但必须验证当前项目全部命令和可选参数；
- Windows、macOS、Linux 学生环境需安装兼容版本的 Biber；构建脚本需显式支持后端选择或统一迁移。

## 4. 初步结论

两种路线均已有 2025 版实现，不应再继续使用旧 2015 `.bst` 作为最终方案。

从长期维护和新版标准中新增资源类型的覆盖能力看，**biblatex + biber + `gb7714-2025` 值得优先进入实际验证**；但在取得并安装 GB/T 7714—2025 专用样式、跑完本项目 fixture 之前，不将其宣布为最终选型。若专用样式实测存在重大缺项，而新版 BibTeX 实现覆盖更完整，则应重新比较，不因“新技术”预设结论。

## 5. 测试夹具

- `tests/bibliography/gbt7714-2025-core.bib`：覆盖学校 Word 模板列出的 14 类核心资源。
- `tests/bibliography/gbt7714-2025-extended.bib`：补充 dataset、software、online、preprint 等扩展资源类型。
- `tests/bibliography-biber-capability.tex`：验证本地 XeLaTeX + BibLaTeX + Biber 能读取两份数据库并完成通用数字样式构建。此测试只验证工具链和数据解析，不验证 GB/T 7714—2025 格式。

## 6. 下一步验收门槛

1. 安装当前稳定版的 2025 专用 BibTeX 与 BibLaTeX 样式（候选方案均准备好），记录包版本与来源。
2. 使用相同 `.bib` 数据分别生成两套结果，比较条目类型覆盖、标点、责任者、题名、出版项、日期、载体标识、DOI/URL、析出文献和排序。
3. 对照学校 Word 示例逐条人工检查，不能只检查 PDF 是否生成。
4. 选定后端后，统一修改 `artratex`、硕士参考文献入口和 `scripts/build.sh`，并更新 Windows 构建脚本。
5. 对本科、学术硕士、专业硕士、任务书、开题报告、文献综述回归；博士仅保持占位测试。
6. 明确最低 TeX Live、BibTeX/Biber 版本和安装说明。

## 7. 外部依据

- 国家标准信息公共服务平台：GB/T 7714—2025 标准状态、发布日期、实施日期和代替关系。
- CTAN `gbt7714`：新版 BibTeX 实现与 2025 数字/著者-出版年样式信息。
- CTAN `biblatex-gb7714-2015` 及上游 `hushidong/biblatex-gb7714-2025`：BibLaTeX 2025 样式实现信息。

具体外部链接及阶段核验记录见第八阶段报告。


## 8. 阶段 8.2：上标要求确认与候选实现检查

### 8.1 学校要求已确认

- 原始 Word 模板正文示例中的引用标注均使用上标字符格式。
- 上标范围包含普通编号、多篇并列/压缩编号，以及带页码的形式。
- 后续所有后端测试必须检查上标方括号，不能仅检查编号内容。

### 8.2 候选实现的上标能力

- BibTeX 候选 `gbt7714`：CTAN 当前条目显示版本 3.1.2（2026-11-16），支持 2025 数字样式并兼容 natbib。上游 2.2.0 更新说明已加入 `gbt7714-2025-numeric`；natbib 可通过 `super` 选项产生上标数字引用。
- BibLaTeX 候选 `biblatex-gb7714-2015`：CTAN 当前条目显示 1.1x（2026-06-10），包含 `gb7714-2025`。检查上游 `gb7714-2025.cbx` 源码，确认它重定义了 `\cite`、`\citep`、`\citet` 等命令，其中 `\cite` 和 `\citep` 以 `\mkbibsuperscript` 输出方括号编号；`\citetns` / `\citepns` 则提供行内形式。

### 8.3 本地实测

- 新增 `tests/bibliography-supercite-capability.tex`，使用本机 Biber 2.20 和通用 `biblatex numeric-comp`，调用 `\supercite`。XeLaTeX + Biber + XeLaTeX 两轮构建通过，PDF 视觉检查确认正文引用确实上标。
- 该测试仅验证 Biber 工作流及上标排版能力，**不代表 GB/T 7714—2025 样式验收通过**。
- 新增 `tests/bibliography-gb7714-2025-superscript.tex` 作为 BibLaTeX 2025 专用样式验收入口。
- 新增 `tests/bibliography-bibtex-2025-superscript.tex` 作为 BibTeX 2025 专用样式验收入口。
- 当前容器未安装 `gb7714-2025.bbx/cbx`，也未安装新版 `gbt7714-2025-numeric.bst`；且缺少 `bibtex` 可执行程序。因此两种专用样式尚不能在本机进行同数据构建对照。

### 8.4 当前判断

上标这一项已经从未决问题变成明确验收条件。两个候选方案在设计上都能实现上标，但本地只有通用 Biber 上标能力通过实测，尚不足以选定最终后端。不得将通用 `numeric-comp` 的结果视为 2025 标准样式通过。

## 9. 阶段 8.3：候选样式文档核验与环境预检

- CTAN 当前 `gbt7714` 3.1.2 文档明确说明数字引用默认上标、支持排序/压缩、页码置于编号方括号外、`\citet` 作者叙述式上标编号；并列出 `@gpatent`、`@standard`、`@archive`、`@dataset`、`@preprint` 等类型。
- `gbt7714` 文档默认 `mincompress=2`，符合将两个及以上连续编号压缩的策略；其 `bibpunct=half` 可作为与学校 Word 示例半角标点的候选配置。
- `biblatex-gb7714-2015` 当前 CTAN 版本为 1.1x（2026-06-10）；2026-04-13 更新曾修复 numeric 样式多篇 `\citet` 上标编号不完整的问题，应加入回归。
- 本地环境已确认有可执行的 `/usr/bin/bibtex.original`，但 PATH 中 `bibtex` alternatives 链接不可用；本地 `gbt7714.sty` 仍为 2.1.5，两个 2025 专用样式均缺失。容器外网 DNS 失败，无法下载完整宏包。
- 通用 Biber 测试再次通过，Biber 2.20 读取 18 个 citekeys 并生成 PDF；这不是 GB/T 7714—2025 专用样式验收。
- 新增 `scripts/check-bibliography-env.sh` 和 `scripts/compare-bibliography-candidates.sh`，并修订 BibTeX 专用测试入口。正式后端仍未锁定。
