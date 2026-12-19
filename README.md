# 浙江传媒学院学位论文 LaTeX 模板集（开发中）

## 项目说明

本仓库以原本科毕业论文模板为基础，正在扩展为统一的 `cuzthesis` 文档类，计划通过文档类选项支持本科、学术硕士和专业硕士。博士选项目前仅保留接口占位，尚未实现博士论文格式。

当前版本仍处于改造阶段：本科模板已有较完整的实现；硕士模板的封面、声明、摘要和正文格式正在逐步对照学校 Word 模板完善。请勿将当前硕士输出视为学校最终验收版。

## 文档类型选项

```latex
% 本科
\documentclass[bachelor]{styles/cuzthesis}

% 学术硕士
\documentclass[master,academic]{styles/cuzthesis}

% 专业硕士
\documentclass[master,professional]{styles/cuzthesis}

% 博士：仅占位，格式尚未实现
\documentclass[doctor]{styles/cuzthesis}
```

## 目录结构

- `styles/`：文档类、通用宏包和学位类型配置；
- `src/common/`：论文基本信息；
- `src/thesis_bachelor/`：本科论文内容；
- `src/thesis_master/`：硕士论文内容；
- `bibliography/`：参考文献数据库和样式；
- `figures/`：校徽及其他图片；
- `scripts/`：构建和清理脚本。

本科和硕士内容目录目前仍分开保存，后续将按兼容优先的原则逐步统一为 `common/frontmatter/mainmatter/backmatter` 逻辑结构。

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

- `src/common/initialization.tex`：填写论文题目、作者、导师、专业、培养单位等元信息；
- `src/thesis_master/frontmatter/abstracts.tex`：硕士中英文摘要；
- `src/thesis_master/mainmatter/`：硕士正文；
- `src/thesis_master/backmatter/`：附录、科研成果和致谢；
- `src/thesis_bachelor/`：本科论文各部分内容；
- `bibliography/references.bib`：BibTeX 文献数据库。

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

- `src/thesis_master/backmatter/achievements.tex` 提供学术论文、专利、研究项目及获奖情况三个类别。只保留真实存在的成果类别，并按学校要求填写完整信息。
- `src/thesis_master/backmatter/acknowledgement.tex` 提供致谢正文框架。可在环境内使用 `\acknowledgementdate{2026年12月}` 输出右对齐日期；不需要日期时删除该命令。

## 开发状态

- 已完成：第二阶段构建与字体基础、第三阶段硕士核心结构、第四阶段本科声明修复与硕士版式精修、第五阶段目录与正文基础格式、第六阶段图表/公式/附录/索引/成果/致谢专项完善。
- 尚待完成：硕士封面坐标级校准、参考文献后端及 GB/T 7714—2025 核验、统一目录迁移、跨平台完整构建与最终视觉验收。
- 本阶段的 smoke test 证明相关功能在当前 TeX Live + XeLaTeX 环境可编译，不等于学校最终格式验收通过。

格式要求以学校正式发布的 Word 模板为依据；遇到模板未明确规定的事项，应先记录并确认，不应擅自推断。
