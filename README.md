# 浙江传媒学院学位论文 LaTeX 模板集（开发中）

> AI 智能体与贡献者开始修改前，请先阅读仓库根目录 [`AGENTS.md`](AGENTS.md)。该文件是跨智能体开发规范的唯一权威版本。

## 项目说明

本仓库以原本科毕业论文模板为基础，正在扩展为统一的 `cuzthesis` 文档类，计划通过文档类选项支持本科、学术硕士和专业硕士。博士选项目前仅保留接口占位，尚未实现博士论文格式。

当前版本仍处于改造阶段：本科模板已有较完整的实现；硕士模板的封面、声明、摘要和正文格式正在逐步对照学校 Word 模板完善。请勿将当前硕士输出视为学校最终验收版。

## 文档类型与格式使用说明（本科 / 硕士）

本模板通过文档类选项在**同一套 `cuzthesis` 文档类**下切换本科与硕士格式；博士选项目前仅保留接口占位，尚未实现博士格式。

### 1. 文档类选项

```latex
% 本科毕业论文（默认，保持原有版式不变）
\documentclass[singlesided,cuzhdr,bachelor]{styles/cuzthesis}

% 学术硕士学位论文（默认双面打印 doublesided，奇偶页页眉不同）
\documentclass[cuzhdr,master,academic]{styles/cuzthesis}

% 专业硕士学位论文（默认双面打印 doublesided，奇偶页页眉不同）
\documentclass[cuzhdr,master,professional]{styles/cuzthesis}

% 专业硕士 + 使用了生成式 AI 工具（输出“使用人工智能工具的声明”）
\documentclass[cuzhdr,master,professional,ai=used]{styles/cuzthesis}

% 不输出 AI 声明页
\documentclass[cuzhdr,master,academic,ai=none]{styles/cuzthesis}

% 博士：仅占位，格式尚未实现
\documentclass[doctor]{styles/cuzthesis}
```

常用控制选项：

| 选项 | 说明 | 默认值 |
| --- | --- | --- |
| `bachelor` / `master` / `doctor` | 切换学位层次（`doctor` 为占位） | `bachelor` |
| `academic` / `professional` | 切换硕士学位类别（仅 `master` 生效） | `academic` |
| `singlesided` / `doublesided` / `printcopy` | 单面 / 双面 / 印刷装订版式 | 本科 `singlesided`；硕士 `doublesided` |
| `cuzhdr` | 启用浙江传媒学院样式页眉页脚 | 关闭（主入口已启用） |
| `ai=none` / `unused` / `used` | 控制 AI 工具使用声明页 | 本科 `none`；硕士 `unused` |
| `blinded` | 盲审模式（隐藏校徽与作者信息） | 关闭 |

### 2. 本科与硕士格式主要差异

| 项目 | 本科（`bachelor`） | 硕士（`master`） |
| --- | --- | --- |
| 入口文件 | `cuzthesis-bachelor.tex` | `cuzthesis-master.tex` |
| 封面命令 | `\maketitle` | `\makeoutercover` + `\makeinnercover` |
| 声明页 | 单页郑重声明 | 原创性声明 + 版权授权书（同页）+ AI 声明（另页） |
| 前置页码 | 沿用原本科格式 | 大写罗马数字（`I, II, III...`），连续排页 |
| 页眉页脚 | 左/右对称页眉页脚 | 双面时居中：奇数页为中文题目，偶数页为“浙江传媒学院学术/专业硕士学位论文”；页脚居中页码 |
| 目录与后置标题 | 沿用原本科格式 | `目 录`、`图目录`、`表目录` 为小二黑体居中；目录一级条目加粗；`参考文献`、`附录`、`索引`、`攻读学位期间取得的研究成果`、`致谢` 为黑体 |
| 参考文献样式 | 默认 `natbib` + `bibliography/gbt7714-unsrt` | `artratex` 传入 `gbt2025`（`gbt7714` v3.x + `gbt7714-2025-numeric`，暂不使用 `biber`） |

### 3. 宏包选项（`styles/artratex`）

```latex
% 本科默认（BibTeX + 旧版 gbt7714-unsrt）
\usepackage[super,list,table,tikz]{styles/artratex}

% 硕士默认（BibTeX + GB/T 7714—2025 专用样式，上标方括号引用）
\usepackage[super,list,table,tikz,gbt2025]{styles/artratex}
```

> 说明：`gbt2025` 依赖 TeX Live 中较新的 `gbt7714` 宏包（包含 `gbt7714-2025-numeric.bst`）。如需改回普通数字引用或后续迁移至 `biblatex + biber`，只需调整 `artratex` 选项即可。

### 4. 元信息填写位置

- 跨文档共享信息（中英文题目、作者、学号、导师、专业、班级、学院、毕业年份、学位层次）：修改 `src/common/project-metadata.tex`；
  - 硕士项目请将其中的 `\degree{学士}` 改为 `\degree{硕士}`。
- 论文专属信息（中图分类号、UDC、密级、学校代码、研究方向、学位类别、提交日期、声明日期、签名图片、AI 声明信息）：修改 `src/thesis/common/initialization.tex`。

## 目录结构

项目采用“项目级共享信息 + 多类毕业文档”的组织方式。任务书、开题报告、文献综述与学位论文处于同一层级；论文自身再按前置、正文、后置部分组织。

```text
src/
├── common/                         # 跨文档共享的项目事实与命令
│   ├── project-metadata.tex        # 题目、作者、导师、专业、学位层次等
│   ├── commands.tex                # 确实跨文档使用的公共命令
│
├── thesis/                         # 学位论文
│   ├── common/                     # 论文专属初始化和元信息
│   ├── frontmatter/                # 前置部分
│   │   ├── bachelor/
│   │   └── master/
│   ├── mainmatter/                 # 正文
│   │   ├── bachelor/
│   │   └── master/
│   └── backmatter/                 # 后置部分
│       ├── bachelor/
│       └── master/
│
├── assignment/                     # 任务书
├── opening/                        # 开题报告
└── review/                          # 文献综述
```

其他顶层目录：

- `styles/`：文档类、通用宏包和学位类型配置；
- `bibliography/`：参考文献数据库和样式；
- `figures/`：校徽、签名及其他图片；
- `scripts/`：构建和清理脚本；
- `tests/`：构建与回归测试。

### 元信息分层

- `src/common/project-metadata.tex`：跨文档共享的项目事实，包括中英文题目、作者、学号、指导教师、专业、班级、学院、毕业年份和学位层次。任务书、开题报告、文献综述和论文入口均加载它，避免重复填写。
- `src/thesis/common/initialization.tex`：论文专属配置入口，只放密级、研究方向、学位类别、封面补充字段、原创性声明日期、签名图片和 AI 声明信息；它加载 `src/common/project-metadata.tex`。这里的 `initialization` 是实际使用的论文配置文件，不是旧路径兼容 wrapper。
- 各类文档自身的内容仍放在对应目录中；文档特有日期或字段不应为了“共享”而塞入项目元信息。

修改题目、作者或导师等项目事实时，编辑 `src/common/project-metadata.tex` 一处即可。硕士项目请将其中的 `\degree{学士}` 改为 `\degree{硕士}`；本科项目保持 `\degree{学士}`。

### 旧路径清理

目录迁移稳定后，已删除仅用于过渡的旧路径 wrapper（`src/frontmatter/`、`src/mainmatter/`、`src/backmatter/`、`src/thesis_bachelor/`、`src/thesis_master/`），以及旧的 `src/common/metadata.tex`、`src/common/initialization.tex` 兼容入口。新项目统一使用本节列出的正式路径。若已有个人论文工程仍引用这些旧路径，需要同步更新为 `src/thesis/` 下的新路径。

本次 7.1 结构修订详见 `第七阶段-统一目录结构迁移与回归测试报告.md`。

## 编译环境

推荐使用 XeLaTeX，并安装较新的 TeX Live。命令行构建还需要 `latexmk` 和 `BibTeX`。若使用代码高亮等功能，还需按文档内容安装相应依赖（例如 Pygments）。

### Linux 字体（当前开发默认）

为便于跨平台开发，Linux 环境暂时使用以下开源字体作为近似替代：

- 中文衬线：Noto Serif CJK SC；
- 中文无衬线：Noto Sans CJK SC；
- 中文等宽：Noto Sans Mono CJK SC；
- 西文衬线：优先 Times New Roman，缺失时使用 Liberation Serif；
- 西文等宽：优先 Fira Mono，缺失时使用 DejaVu Sans Mono。

这些字体只是开发测试替代品，不代表学校规定字体。正式提交前应根据学校最终规范配置字体，并检查 PDF 的实际字体嵌入情况。

### 命令行构建

在仓库根目录执行：

```bash
# 编译硕士论文（默认启用 BibTeX）
scripts/build.sh cuzthesis-master.tex

# 编译本科论文
scripts/build.sh cuzthesis-bachelor.tex

# 编译成功后打开 PDF
scripts/build.sh --preview cuzthesis-master.tex

# 无参考文献的最小测试文档可禁用 BibTeX
scripts/build.sh --no-bib tests/font-smoke.tex
```

默认输出目录为 `cache/`，可通过 `--outdir DIR` 修改。`--no-bib` 仅适用于没有引用的文档；若检测到未解析引用，构建会失败。脚本不会自动打开 PDF，只有显式指定 `--preview` 才会调用系统阅读器。

Windows 可使用 `scripts\\build.bat`，需要 XeLaTeX、latexmk 和 BibTeX 均已加入 PATH。

## 内容编辑

- `src/common/project-metadata.tex`：统一填写题目、作者、学号、导师、专业、学院、学位层次等跨文档共享信息；
- `src/thesis/common/initialization.tex`：填写论文专属元信息；
- `src/thesis/frontmatter/master/abstracts.tex`：硕士中英文摘要；
- `src/thesis/mainmatter/master/mainbody.tex` 与 `src/thesis/mainmatter/master/chapters/`：硕士正文；
- `src/thesis/backmatter/master/`：硕士附录、科研成果和致谢；
- `src/thesis/frontmatter/bachelor/`、`src/thesis/mainmatter/bachelor/`、`src/thesis/backmatter/bachelor/`：本科对应内容；
- `src/assignment/`、`src/opening/`、`src/review/`：任务书、开题报告和文献综述内容。

## 硕士论文后置部分（第六阶段）

### 附录与跨页长表

硕士模式加载 `longtable` 和 `booktabs`。附录主文件已经调用 `\appendix`，附录内使用 `\section{附录标题}` 生成 A、B、C……编号。跨页长表的续页题注可写为：

```latex
\begin{longtable}{p{0.25\textwidth}p{0.60\textwidth}}
  \caption{长表示例}\label{tab:long}\\
  \toprule 项目 & 说明 \\
  \midrule
  \endfirsthead
  \mastercontinuedcaption{长表示例}
  \toprule 项目 & 说明 \\
  \midrule
  \endhead
  条目一 & 内容…… \\
  \bottomrule
\end{longtable}
```

续页使用 `\mastercontinuedcaption{原表题}`，不会重复写入表目录。表格列格式、表头和表尾规则应按实际内容调整。

### 公式

硕士公式沿用按章编号，例如 `(1-1)`。单个公式使用 `equation`；需要换行并保持单一编号时，使用 `equation` 包裹 `aligned`：

```latex
\begin{equation}
  \begin{aligned}
    f(x) &= a+b+c+d+e \\
         &\quad +g+h+i
  \end{aligned}
\end{equation}
```

公式应另起居中，编号由数学环境放在右端。长公式优先在运算符后换行；`align` 会为每一行分别编号，若希望整组公式只有一个编号，不要直接用未加星号的 `align`。

### 三类索引

硕士模式预置创新索引、主题索引、专有名称索引，并由 `\printmasterindexes` 统一输出。正文中按需标记：

```latex
% 创新索引：排序键按首次出现顺序填写，建议固定宽度数字。
\innovationindex{0001}{提出的改进算法}

% 主题索引、专有名称索引：排序键填写拼音（小写、无声调）。
\subjectindex{tuxiangchuli}{图像处理}
\propernameindex{zhejiangchuanmeixueyuan}{浙江传媒学院}
```

同一词条需要在多个页面建立页码时，重复使用相同排序键和相同词条。创新索引按数字排序键排列；主题索引和专有名称索引按作者提供的拼音排序键排列。当前工具链不自动把汉字转换为拼音，也不自动判断创新点，排序键和词条内容由作者负责核对。

索引由 `makeindex` 处理。使用 `scripts/build.sh` 构建时，latexmk 会检测并处理索引文件；系统需安装 TeX Live 的 `makeindex`。

### 研究成果与致谢

- `src/thesis/backmatter/master/achievements.tex` 提供学术论文、专利、研究项目及获奖情况三个类别。只保留真实存在的成果类别，并按学校要求填写完整信息。
- `src/thesis/backmatter/master/acknowledgement.tex` 提供致谢正文框架。可在环境内使用 `\acknowledgementdate{2026年12月}` 输出右对齐日期；不需要日期时删除该命令。

## 参考文献（第八阶段）

学校 Word 模板明确要求 GB/T 7714—2025 顺序编码制。旧 `gbt7714-plain.bst` / `gbt7714-unsrt.bst` 是 2015 版实现，不应作为新论文的最终参考文献样式。当前正在比较新版 BibTeX/natbib 与 `biblatex + biber + gb7714-2025`。测试数据库位于 `tests/bibliography/`，评估记录见 [`BIBLIOGRAPHY-2025-STRATEGY.md`](BIBLIOGRAPHY-2025-STRATEGY.md)。在完成专用样式实际排版验证前，不宣称 GB/T 7714—2025 格式验收通过。

## 开发状态

- 已完成：第二阶段构建与字体基础、第三阶段硕士核心结构、第四阶段本科声明修复与硕士版式精修、第五阶段目录与正文基础格式、第六阶段图表/公式/附录/索引/成果/致谢专项完善。
- 尚待完成：硕士封面坐标级校准、GB/T 7714—2025 专用样式集成与逐条验收、跨平台完整构建与最终视觉验收。
- 本阶段的 smoke test 证明相关功能在当前 TeX Live + XeLaTeX 环境可编译，不等于学校最终格式验收通过。

格式要求以学校正式发布的 Word 模板为依据；遇到模板未明确规定的事项，应先记录并确认，不应擅自推断。
