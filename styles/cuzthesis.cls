%---------------------------------------------------------------------------%
%-                                                                         -%
%-                           Document Class                                -%
%-                                                                         -%
%---------------------------------------------------------------------------%
%- Copyright (C) Hao XIE <oaheix@gmail.com>
%- This is free software: you can redistribute it and/or modify it
%- under the terms of the GNU General Public License as published by
%- the Free Software Foundation, either version 3 of the License, or
%- (at your option) any later version.
%---------------------------------------------------------------------------%
%->> Identification
%---------------------------------------------------------------------------%
\NeedsTeXFormat{LaTeX2e}%
\ProvidesClass{cuzthesis}[2019/01/07 v2.0 LaTeX document class]%
%---------------------------------------------------------------------------%
%->> Declare options
%---------------------------------------------------------------------------%
\RequirePackage{kvoptions}%
\SetupKeyvalOptions{
    family=cuz,
    prefix=cuz@,
    setkeys=\kvsetkeys
}

%-
%-> Layout
%-
\newif\ifcuz@print@explicit \cuz@print@explicitfalse
\newif\ifcuz@singlesided    \cuz@singlesidedtrue
\newif\ifcuz@doublesided    \cuz@doublesidedfalse
\newif\ifcuz@printcopy      \cuz@printcopyfalse
\DeclareVoidOption{singlesided}{% enable single-sided printing
    \cuz@print@explicittrue%
    \cuz@singlesidedtrue%
    \cuz@doublesidedfalse%
    \cuz@printcopyfalse%
}
\DeclareVoidOption{doublesided}{% enable double-sided printing
    \cuz@print@explicittrue%
    \cuz@singlesidedfalse%
    \cuz@doublesidedtrue%
    \cuz@printcopyfalse%
}
\DeclareVoidOption{printcopy}{% enable print copy layout
    \cuz@print@explicittrue%
    \cuz@singlesidedfalse%
    \cuz@doublesidedfalse%
    \cuz@printcopytrue%
}

\newif\ifcuz@hdr \cuz@hdrfalse
\DeclareVoidOption{cuzhdr}{% enable cuz-styled header and footer
    \cuz@hdrtrue%
}
\newif\ifcuz@plain \cuz@plainfalse
\DeclareVoidOption{plain}{%
    \PassOptionsToClass{scheme=plain}{ctexbook}%
    \cuz@plaintrue%
}
\newif\ifcuz@blinded \cuz@blindedfalse
\DeclareVoidOption{blinded}{%
    \cuz@blindedtrue%
}

%-
%-> 学位级别与类别选项
%-
\newif\ifcuz@bachelor \cuz@bachelortrue   % 默认本科
\newif\ifcuz@master   \cuz@masterfalse
\newif\ifcuz@doctor   \cuz@doctorfalse
\DeclareVoidOption{bachelor}{%
    \cuz@bachelortrue%
    \cuz@masterfalse%
    \cuz@doctorfalse%
}
\DeclareVoidOption{master}{%
    \cuz@bachelorfalse%
    \cuz@mastertrue%
    \cuz@doctorfalse%
}
\DeclareVoidOption{doctor}{%
    \cuz@bachelorfalse%
    \cuz@masterfalse%
    \cuz@doctortrue%
}

\newif\ifcuz@academic     \cuz@academictrue   % 默认学术型（仅硕/博生效）
\newif\ifcuz@professional \cuz@professionalfalse
\DeclareVoidOption{academic}{%
    \cuz@academictrue%
    \cuz@professionalfalse%
}
\DeclareVoidOption{professional}{%
    \cuz@academicfalse%
    \cuz@professionaltrue%
}

%-
%-> AI 工具使用声明选项（none | unused | used，auto 表示按学位自动设定）
%-
\DeclareStringOption[auto]{ai}

%-
%-> Draft version info
%-
\newif\ifcuz@versioninfo \cuz@versioninfofalse
\DeclareVoidOption{draftversion}{%
    \cuz@versioninfotrue%
}

%-
%-> Handle non-implemented options
%-
\DeclareDefaultOption{%
    \PassOptionsToClass{\CurrentOption}{ctexbook}%
}

%-
%-> Terminates all options processing & resolve defaults
%-
\ProcessKeyvalOptions{cuz}\relax%

% 1. 打印模式默认联动：若未显式指定，硕博默认启用 doublesided；显式指定 singlesided 时稳定覆盖
\ifcuz@print@explicit\else
    \ifcuz@bachelor\else
        \cuz@singlesidedfalse%
        \cuz@doublesidedtrue%
    \fi
\fi
\ifcuz@doublesided
    \PassOptionsToClass{twoside}{ctexbook}%
\else
    \ifcuz@printcopy
        \PassOptionsToClass{twoside}{ctexbook}%
    \else
        \PassOptionsToClass{oneside}{ctexbook}%
    \fi
\fi

% 2. AI 声明默认联动：本科默认 none，硕博默认 unused
\def\cuz@tempa{auto}
\ifx\cuz@ai\cuz@tempa
    \ifcuz@bachelor
        \def\cuz@ai{none}%
    \else
        \def\cuz@ai{unused}%
    \fi
\fi
%---------------------------------------------------------------------------%
%->> Load class information
%---------------------------------------------------------------------------%
\LoadClass[UTF8,a4paper,zihao=-4]{ctexbook}
%---------------------------------------------------------------------------%
%->> Required packages
%---------------------------------------------------------------------------%
\RequirePackage{ifxetex}% LaTeX engine detection
\RequirePackage{etoolbox}% a toolbox of programming facilities
\RequirePackage{textcase}% Uppercase and lowercase letters
\RequirePackage{hologo}% Some useful logos
\RequirePackage{framed}% Framed paragraphs
\RequirePackage{lineno}
\RequirePackage{setspace}
\RequirePackage{multirow}
\RequirePackage{adjustbox}% for image alignment
\RequirePackage{styles/cuzcommon}% common definitions
%---------------------------------------------------------------------------%
%->> Load class configuration
%---------------------------------------------------------------------------%
\AtEndOfPackage{% class cfg loaded after package to make preamble commands take effect
    \makeatletter
    \InputIfFileExists{styles/cuzthesis.cfg}{}{}
    % 按学位类型加载专属配置；通用配置先加载，学位配置后加载。
    \ifcuz@master
        \InputIfFileExists{styles/cuzthesis-master.cfg}{}{}
    \else
        \ifcuz@bachelor
            \InputIfFileExists{styles/cuzthesis-bachelor.cfg}{}{}
        \fi
    \fi
    \makeatother
}
%---------------------------------------------------------------------------%
%->> Page layout
%---------------------------------------------------------------------------%
% %- part one -- horizontal widths
% %- left side width + textwidth + right side width = paperwidth
% %- binding side width + textwidth + nonbinding side width = paperwidth
% %- binding side width of [odd, even] page = [left, right] side width
% %- left side width of [odd, even] page = 1.0in (fixed) + hoffset + [odd, even]sidemargin
% %- assuming A4 paper (210mm x 297mm)
% \setlength{\textwidth}{160mm}% set required text width first
% \setlength{\hoffset}{0mm}% set horizontal offset
% \ifcuz@printcopy% if print copy layout enabled
%     \setlength{\oddsidemargin}{12.6mm}% binding side margin
%     \setlength{\evensidemargin}{0mm}% ensure uniform binding side width for printing
% \else
%     \setlength{\oddsidemargin}{0mm}% left side margin
%     \setlength{\evensidemargin}{0mm}% ensure uniform left side width for EThesis
% \fi
% % \setlength{\marginparwidth}{35pt}% width of margin notes
% % \setlength{\marginparsep}{10pt}% width of space between body text and margin notes
% %- part two -- vertical heights
% %- top height + textheight + bottom height = paperheight
% %- top height = 1.0in (fixed) + voffset + topmargin + headheight + headsep
% \setlength{\textheight}{246.2mm}% set required text height first
% \setlength{\voffset}{-17.4mm}% set vertical offset
% \setlength{\topmargin}{20pt}% vertical margin above header
% \setlength{\headheight}{12pt}% header height
% \setlength{\headsep}{17.5pt}% vertical margin between header and body text
% \setlength{\footskip}{29.5pt}% vertical margin between footer and body text
% %- specifies the amount of space between paragraphs.
\setlength{\parskip}{0.0\baselineskip}
% %- line spacing
\linespread{1.25}% line space setting
% \raggedbottom% prevent adding vertical white space in strange places
% %- default pagestyle is page number at bottom without headers and footers
% \pagestyle{plain}
\RequirePackage[a4paper, margin=2.5cm]{geometry}
%---------------------------------------------------------------------------%
%->> Page headers and footers
%---------------------------------------------------------------------------%
\ifcuz@hdr% user defined header and footer style
    \RequirePackage{fancyhdr}
    \RequirePackage{lastpage}
    \pagestyle{fancy}%
    \providecommand{\chaptermark}{}% compatibility for non-book classes
    \providecommand{\thechapter}{}% compatibility for non-book classes
    \providecommand{\CTEXthechapter}{\thechapter.}% compatibility for non ctex classes
    %- reset style of chapter and section mark to actual name
    \renewcommand{\chaptermark}[1]{\markboth{\MakeUppercase{#1}}{}}%
    \renewcommand{\sectionmark}[1]{\markright{\MakeUppercase{#1}}{}}%
    %- deactivate uppercase effect
    \renewcommand{\MakeUppercase}[1]{#1}%
    %- Define different kinds of header and footer for different parts
    \fancypagestyle{frontmatterstyle}{% style for frontmatter
        \fancyhf{}% clear fields
        \ifcuz@master
            % 硕士前置部分（摘要、目录等）：无页眉，页脚罗马数字页码居中，小五号宋体
            \fancyfoot[C]{\zihao{-5}\songti \thepage}%
            \renewcommand{\headrulewidth}{0pt}% header rule
        \else
            \fancyhead[LEO]{\footnotesize \ifcuz@blinded\cuz@label@blindedtext\else\cuz@label@university\fi\cuz@label@header@bacthesis}% structure elements
            \fancyhead[REO]{\footnotesize \@title}% structure elements
            \fancyfoot[LEO]{\footnotesize \cuz@footer@author{\cuz@value@author}}% page number
            \fancyfoot[REO]{\footnotesize \cuz@footer@pagenumber{\thepage\ }{\pageref{LastPage}\ }}% page number
            \renewcommand{\headrulewidth}{0.8pt}% header rule
        \fi
        \renewcommand{\footrulewidth}{0pt}% footer rule
    }
    %- Redefine \frontmatter to include the change
    \providecommand{\frontmatter}{}% compatibility for non-book classes
    \let\cuzfrontmatter\frontmatter%
    \renewcommand{\frontmatter}{%
        \cuzfrontmatter%
        \pagestyle{frontmatterstyle}%
    }
    \fancypagestyle{mainmatterstyle}{% style for mainmatter
        \fancyhf{}% clear fields
        \ifcuz@master
            % 硕士正文部分：页眉五号宋体居中"浙江传媒学院硕士学位论文"，页脚小五号宋体居中阿拉伯数字页码
            \fancyhead[C]{\zihao{5}\songti \cuz@label@university\cuz@label@header@masthesis}%
            \fancyfoot[C]{\zihao{-5}\songti \thepage}%
            \renewcommand{\headrulewidth}{0.5pt}% header rule
        \else
            \fancyhead[LEO]{\footnotesize \ifcuz@blinded\cuz@label@blindedtext\else\cuz@label@university\fi\cuz@label@header@bacthesis}% structure elements
            \fancyhead[REO]{\footnotesize \@title}% structure elements
            \fancyfoot[LEO]{\footnotesize \cuz@footer@author{\cuz@value@author}}% page number
            \fancyfoot[REO]{\footnotesize \cuz@footer@pagenumber{\thepage\ }{\pageref{LastPage}\ }}% page number
            \renewcommand{\headrulewidth}{0.5pt}% header rule
        \fi
        \renewcommand{\footrulewidth}{0pt}% footer rule
    }
    %- Redefine \mainmatter to include the change
    \providecommand{\mainmatter}{}% compatibility for non-book classes
    \let\cuzmainmatter\mainmatter%
    \renewcommand{\mainmatter}{%
        \cuzmainmatter%
        \pagestyle{mainmatterstyle}%
    }
    \fancypagestyle{backmatterstyle}{% header and footer style for backmatter
        \fancyhf{}% clear fields
        \ifcuz@master
            % 硕士后置部分（参考文献、附录等）：与正文保持一致的页眉页脚
            \fancyhead[C]{\zihao{5}\songti \cuz@label@university\cuz@label@header@masthesis}%
            \fancyfoot[C]{\zihao{-5}\songti \thepage}%
            \renewcommand{\headrulewidth}{0.5pt}% header rule
        \else
            \fancyhead[LEO]{\footnotesize \ifcuz@blinded\cuz@label@blindedtext\else\cuz@label@university\fi\cuz@label@header@bacthesis}% structure elements
            \fancyhead[REO]{\footnotesize \@title}% structure elements
            \fancyfoot[LEO]{\footnotesize \cuz@footer@author{\cuz@value@author}}% page number
            \fancyfoot[REO]{\footnotesize \cuz@footer@pagenumber{\thepage\ }{\pageref{LastPage}\ }}% page number
            \renewcommand{\headrulewidth}{0.5pt}% header rule
        \fi
        \renewcommand{\footrulewidth}{0pt}% footer rule
    }
    %- Redefine \backmatter to include the change
    \providecommand{\backmatter}{}% compatibility for non-book classes
    \let\cuzbackmatter\backmatter%
    \renewcommand{\backmatter}{%
        \cuzbackmatter%
        \pagestyle{backmatterstyle}%
    }
    %- Some Latex commands, like \chapter, use the \thispagestyle command
    %- to automatically switch to the plain page style, thus ignoring the
    %- page style currently in effect. To customize such pages you must
    %- redefine the plain pagestyle. If you want the plain style inherits
    %- the current style, comment all the lines in plain style definition.
    \fancypagestyle{plain}{%
        %\fancyhf{}% clear fields
        %\renewcommand{\headrulewidth}{0pt}% header rule
        %\renewcommand{\footrulewidth}{0pt}% footer rule
    }
    %- Redefine \plainmatter to include the change
    \providecommand{\plainmatter}{}% compatibility for non-book classes
    \let\cuzplainmatter\plainmatter%
    \renewcommand{\plainmatter}{%
        \cuzplainmatter%
        \pagestyle{plain}%
    }
    \fancypagestyle{noheaderstyle}{% header and footer style for no header
        \fancyhf{}% clear fields
        %\fancyhead[LEO]{\footnotesize \ifcuz@blinded\cuz@label@blindedtext\else\cuz@label@university\fi\cuz@label@header@bacthesis}% structure elements
        %\fancyhead[REO]{\footnotesize \@title}% structure elements
        \fancyfoot[LEO]{\footnotesize \cuz@footer@author{\cuz@value@author}}% page number
        \fancyfoot[REO]{\footnotesize \cuz@footer@pagenumber{\thepage\ }{\pageref{LastPage}\ }}% page number
        \renewcommand{\headrulewidth}{0pt}% header rule
        \renewcommand{\footrulewidth}{0pt}% footer rule
    }
    %- Redefine \noheadermatter to include the change
    \providecommand{\noheadermatter}{}% compatibility for non-book classes
    \let\cuznoheadermatter\noheadermatter%
    \renewcommand{\noheadermatter}{%
        \cuznoheadermatter%
        \pagestyle{noheaderstyle}%
    }
    \fancypagestyle{nofooterstyle}{% header and footer style for no footer
        \fancyhf{}% clear fields
        \ifcuz@master
            % 硕士前置部分（摘要、目录）：无页眉，页脚罗马数字页码居中，小五号宋体
            \fancyfoot[C]{\zihao{-5}\songti \thepage}%
            \renewcommand{\headrulewidth}{0pt}% header rule
        \else
            \fancyhead[LEO]{\footnotesize \ifcuz@blinded\cuz@label@blindedtext\else\cuz@label@university\fi\cuz@label@header@bacthesis}% structure elements
            \fancyhead[REO]{\footnotesize \@title}% structure elements
            % \fancyfoot[LEO]{\footnotesize \thepage}% page number
            % \fancyfoot[REO]{\footnotesize \thepage}% page number
            \renewcommand{\headrulewidth}{0.5pt}% header rule
        \fi
        \renewcommand{\footrulewidth}{0pt}% footer rule
    }
    %- Redefine \nofootermatter to include the change
    \providecommand{\nofootermatter}{}% compatibility for non-book classes
    \let\cuznofootermatter\nofootermatter%
    \renewcommand{\nofootermatter}{%
        \cuznofootermatter%
        \pagestyle{nofooterstyle}%
    }
\fi
%---------------------------------------------------------------------------%
%->> Style control commands
%---------------------------------------------------------------------------%
%- thesis-specific style commands (common commands are in cuzcommon.sty)
%---------------------------------------------------------------------------%
%->> Titlepage
%---------------------------------------------------------------------------%
%-
%-> Chinese item commands
%-

% \newcommand{\cuzunderline}[2][\cuz@length@otherinfowidth]{
%     \uline{\hbox to #1{\hss#2\hss}}\hskip3pt
% }
\newcommand{\confidential}[1]{\gdef\cuz@value@confidential{#1}}
\newcommand{\schoollogo}[2]{
    \gdef\cuz@value@schoollogo{
        \ifcuz@blinded
            \vspace*{4.5em}
        \else
            \includegraphics[width=#1\textwidth]{#2}
        \fi
    }
}
\renewcommand{\title}[2][\cuz@value@title]{%
    \gdef\cuz@value@title{#2}
    \gdef\cuz@value@titlemark{\MakeUppercase{#1}}
}
\newcommand{\englishtitle}[1]{\gdef\cuz@value@englishtitle{#1}}
\renewcommand{\@title}{\cuz@value@titlemark}
\renewcommand{\author}[1]{\gdef\cuz@value@author{\ifcuz@blinded\cuz@label@blindedtext\else#1\fi}}
%- Other common commands are defined in cuzcommon.sty
%-
%-> Title processing for declaration page
%-
\ExplSyntaxOn
\tl_new:N \l_cuz_title_tl
\cs_new:Npn \cuz@declaration@title {
    % Full expansion to get the actual title text
    \tl_set:Nf \l_cuz_title_tl { \@title }
    % Replace double quotation marks with single quotation marks
    \tl_replace_all:Nnn \l_cuz_title_tl { 《 } { 〈 }
    \tl_replace_all:Nnn \l_cuz_title_tl { 》 } { 〉 }
    \tl_use:N \l_cuz_title_tl
}
\ExplSyntaxOff
%-
%-> Redefine Chinese style
%-
% \newcounter{iline}
% \newcounter{numbertitlelines}
% \newcount\numbertitlelines
% \newbox\titlebox
% Define a macro to calculate the number of title lines
% #1: The length of title line (set by paper)
% #2: The text of title (set by user)
% \def\cuz@macro@numbertitlelines#1#2{
%     \setbox\titlebox=\vbox{\hsize=#1 \cuz@macro@titleformat
%         #2\par
%         \global\numbertitlelines=\the\prevgraf
%     }
%     \setcounter{numbertitlelines}{\the\numbertitlelines}
% }
% Define a macro to calculate the lift of title rules
% #1: The number of title lines (calculated by \cuz@macro@numbertitlelines)
% #2: The base height (set by user)
% #2: The height of one line (set by user)
% \newlength{\titlerulelift}
% \def\cuz@macro@titlerulelift#1#2#3{
%     \setlength{\titlerulelift}{#2}
%     \setcounter{iline}{1}
%     \@whilenum\value{iline}<\value{#1}\do{
%         \stepcounter{iline}
%         \addtolength{\titlerulelift}{#3}
%     }
% }
% Define a macro to calculate the total title height
% #1: The number of title lines (calculated by \cuz@macro@numbertitlelines)
% #2: The base height (set by user)
% #2: The height of one line (set by user)
% \newlength{\titleheight}
% \def\cuz@macro@titleheight#1#2#3{
%     \setlength{\titleheight}{#2}
%     \setcounter{iline}{1}
%     \@whilenum\value{iline}<\value{#1}\do{
%         \stepcounter{iline}
%         \addtolength{\titleheight}{#3}
%     }
% }
% Define a macro for underlined title with adaptive multilines
% #1: The length of title line (set by paper)
% #2: The thickness of title line (set by paper)
% #3: The text of title (set by user)
% \def\cuz@macro@multiunderline#1#2#3{
%     \cuz@macro@titleformat
%     \cuz@macro@numbertitlelines{#1}{#3}
%     \cuz@macro@titlerulelift{numbertitlelines}{3.5ex}{4.0ex}
%     \def\ULthickness{#2}
%     \centering #3 \\
%     \raisebox{\titlerulelift}[0pt][0pt]{
%         \parbox[t][][t]{#1}{
%             \setcounter{iline}{0}
%             \@whilenum\value{iline}<\value{numbertitlelines}\do{
%                 \stepcounter{iline}
%                 \rule{#1}{\ULthickness}\\
%             }
%         }
%     }
% }

% Define a macro for underlined text with adaptive multilines
% #1: The width of text line, not text itself (set by paper)
% #2: The thickness of text line (set by paper)
% #3: The content of text (set by user)
\def\cuz@macro@exmultiunderline#1#2#3{
    \begin{minipage}[t][][t]{#1}
        \centering\internallinenumbers
        \renewcommand{\makeLineNumber}{\rule[-0.6ex]{\textwidth}{#2}\hss}
        #3\par
    \end{minipage}
}
%- Common formatting commands and lengths are defined in cuzcommon.sty
\renewcommand{\maketitle}{%
    \cuzifstreq{\cuz@value@degree}{学士}{%
        \def\cuz@label@thesis{\cuz@label@bacthesis}%
        \def\cuz@label@major{\cuz@label@ungradmajor}%
        \def\cuz@label@institute{\cuz@label@ungradinstitute}%
    }{%
        \cuzifstreq{\cuz@value@degree}{硕士}{%
            \def\cuz@label@thesis{\cuz@label@masthesis}%
            \def\cuz@label@major{\cuz@label@gradmajor}%
            \def\cuz@label@institute{\cuz@label@gradinstitute}%
        }{%
            \def\cuz@label@thesis{\cuz@label@docthesis}%
            \def\cuz@label@major{\cuz@label@gradmajor}%
            \def\cuz@label@institute{\cuz@label@gradinstitute}%
        }}%
    %- 预计算选填字段行内容（须在 tabular 外部进行条件判断）
    %- 直接在 tabular 内使用 \ifdefined...\fi 跨越 & 对齐符号是非法的，
    %- 会导致"Incomplete \ifdefined"等编译错误。此处将各条件行预先定义
    %- 为宏，再在 tabular 中直接展开，从而避免上述问题。
    %
    %- 合作/企业教师行（各学位类型均适用，选填）
    \ifdefined\cuz@value@coadvisor%
        \def\cuz@tmp@coadvisorrow{%
            \rule{0pt}{10mm}%
            \makebox[6.5em][s]{\cuz@label@coadvisor}：%
            & \cuz@macro@exmultiunderline{\cuz@length@leftinfowidth}{0.6pt}{\cuz@value@coadvisor}%
            & \makebox[2.5em][s]{\cuz@label@coadvisortitle}：%
            & \cuz@macro@exmultiunderline{\cuz@length@rightinfowidth}{0.6pt}{\cuz@value@coadvisortitle}%
            \\%
        }%
    \else%
        \def\cuz@tmp@coadvisorrow{}%
    \fi%
    %- 研究方向行与学位类别行（仅硕士/博士适用，选填）
    \cuzifstreq{\cuz@value@degree}{学士}{%
        \def\cuz@tmp@researchrow{}%
        \def\cuz@tmp@degreetyperow{}%
    }{%
        \ifdefined\cuz@value@researchdirection%
            \def\cuz@tmp@researchrow{%
                \rule{0pt}{10mm}%
                \makebox[6.5em][s]{\cuz@label@researchdirection}：%
                & \cuz@macro@exmultiunderline{\cuz@length@leftinfowidth}{0.6pt}{\cuz@value@researchdirection}%
                & &%
                \\%
            }%
        \else%
            \def\cuz@tmp@researchrow{}%
        \fi%
        \ifdefined\cuz@value@degreetype%
            \def\cuz@tmp@degreetyperow{%
                \rule{0pt}{10mm}%
                \makebox[6.5em][s]{\cuz@label@degree}：%
                & \cuz@macro@exmultiunderline{\cuz@length@leftinfowidth}{0.6pt}{\cuz@value@degreetype}%
                & &%
                \\%
            }%
        \else%
            \def\cuz@tmp@degreetyperow{}%
        \fi%
    }%
    \cleardoublepage
    \thispagestyle{empty}
    \par
    \begin{center}
        {\cuz@value@schoollogo}\par
        \vspace{24mm}
        {
            {\lishu \zihao{-0} \bfseries \cuz@label@thesis} \par
            \vspace{5mm}
            {\heiti \zihao{-2} (\;\cuz@value@graduateyear 届\;)}
        }\par
    \end{center}
    \vspace{4mm}
    \begin{center}
        \begin{tabular}[t]{>{\zihao{2}\heiti\bfseries}rc}
            \cuz@label@thesistitle & {
                    \cuz@macro@titleformat
                    \cuz@macro@exmultiunderline{\cuz@length@titlelinewidth}{0.8pt}{\cuz@value@title}
            }                          \\%
            \rule{0pt}{4.5ex}      & {
                    \cuz@macro@englishtitleformat
                    \cuz@macro@exmultiunderline{\cuz@length@titlelinewidth}{0.8pt}{\MakeTextUppercase{\cuz@value@englishtitle}}
            }                          \\
        \end{tabular}
        \vfill
        \cuz@macro@otherinfoformat
        \begin{tabular}{cccc}
            \makebox[6.5em][s]{\cuz@label@author}：                                              &
            \cuz@macro@exmultiunderline{\cuz@length@leftinfowidth}{0.6pt}{\cuz@value@author}    &
            \makebox[2.5em][s]{\cuz@label@authorid}：                                            &
            \cuz@macro@exmultiunderline{\cuz@length@rightinfowidth}{0.6pt}{\cuz@value@authorid}
            \\
            \rule{0pt}{10mm}
            \makebox[6.5em][s]{\cuz@label@institute}：                                           &
            \cuz@macro@exmultiunderline{\cuz@length@leftinfowidth}{0.6pt}{\cuz@value@institute} &
            \makebox[2.5em][s]{\cuz@label@major}：                                               &
            \cuz@macro@exmultiunderline{\cuz@length@rightinfowidth}{0.6pt}{\cuz@value@major}
            \\
            \cuz@tmp@researchrow%
            \rule{0pt}{10mm}
            \makebox[6.5em][s]{\cuz@label@advisor}：                                             &
            \cuz@macro@exmultiunderline{\cuz@length@leftinfowidth}{0.6pt}{\cuz@value@advisor}   &
            \makebox[2.5em][s]{\cuz@label@advisortitle}：                                        &
            \cuz@macro@exmultiunderline{\cuz@length@rightinfowidth}{0.6pt}{\cuz@value@advisortitle}
            \\
            \cuz@tmp@coadvisorrow%
            \cuz@tmp@degreetyperow%
        \end{tabular}
    \end{center}
}
%---------------------------------------------------------------------------%
%->> Author's declaration
%---------------------------------------------------------------------------%
\newcommand{\makedeclaration}{%
    \cleardoublepage
    \thispagestyle{empty}
    {
        \linespread{2}
        \songti\zihao{4}
        \vspace*{3ex}

        \begin{center}
            {
                \heiti\zihao{-2}\bfseries\sffamily\makebox[6em][s]{\cuz@value@declare@create}
            }
        \end{center}
        \vspace{3ex}

        {\cuz@value@declare@creativity}

        \vspace{4ex}
        {
            \heiti\zihao{-3}\bfseries\sffamily
            % \hfill{} {\cuz@value@declare@s \hspace*{8em}}
            % \vspace{1ex}

            % \hfill{} {\cuz@value@declare@d \hspace*{8em}}
            \renewcommand\arraystretch{1.3}
            \begin{tabular}{@{}p{0.4\linewidth}cl@{}}
                 & \cuz@value@declare@s & \ifdefined\cuz@value@signature\adjustbox{valign=m}{\includegraphics[width=6em]{\cuz@value@signature}}\fi \\
                 & \multicolumn{2}{r}{\ifdefined\cuz@value@declaredate\cuz@value@declaredate\else\cuz@value@declare@d\fi} \\
            \end{tabular} \par
        }
    }
    \clearpage
    \if@twoside
        \thispagestyle{empty}
        \cleardoublepage[empty]
    \fi
}
%---------------------------------------------------------------------------%
%->> 硕士论文专用封面与声明
%---------------------------------------------------------------------------%
% 外封面：依照学校硕士模板提供标题、提交日期及学位类型。
\newcommand{\makeoutercover}{%
    \ifcuz@master
        \cleardoublepage\thispagestyle{empty}\begin{titlepage}\centering
        \vspace*{0.22\textheight}
        {\heiti\zihao{1}\bfseries 浙江传媒学院\par}
        \vspace{2em}
        {\heiti\zihao{2}\bfseries
          \ifcuz@academic 学术学位硕士论文\else 专业学位硕士论文\fi\par}
        \vfill
        {\songti\zihao{3}\cuz@value@submissiondate\par}
        \vspace*{0.12\textheight}
        \end{titlepage}
    \else
        \ClassWarning{cuzthesis}{\string\makeoutercover is intended for master mode}\fi
}
% 内封面：元信息逐项独立，空字段不输出，避免本科封面表格被误用。
\newcommand{\makeinnercover}{%
    \ifcuz@master
        \cleardoublepage\thispagestyle{empty}
        \begin{center}\vspace*{8mm}
        {\heiti\zihao{2}\bfseries 浙江传媒学院\par}\vspace{8mm}
        {\heiti\zihao{2}\bfseries
          \ifcuz@academic 学术学位硕士论文\else 专业学位硕士论文\fi\par}\vspace{12mm}
        {\heiti\zihao{3}\bfseries\cuz@value@title\par}\vspace{4mm}
        {\rmfamily\zihao{4}\MakeTextUppercase{\cuz@value@englishtitle}\par}
        \vspace{14mm}
        \renewcommand{\arraystretch}{1.8}
        \begin{tabular}{r l}
        中图分类号：&\cuz@value@classification\\
        学校代码：&\cuz@value@schoolcode\\
        UDC：&\cuz@value@udc\\
        密级：&\cuz@value@confidential\\
        论文类型：&\cuz@value@thesistype\\
        作者姓名：&\cuz@value@author\\
        学号：&\cuz@value@authorid\\
        指导教师：&\cuz@value@advisor\quad\cuz@value@advisortitle\\
        学科专业：&\cuz@value@major\\
        研究方向：&\cuz@value@researchdirection\\
        培养单位：&\cuz@value@institute\\
        \end{tabular}
        \vfill {\songti\zihao{4}\cuz@value@submissiondate\par}
        \end{center}\clearpage
    \else
        \ClassWarning{cuzthesis}{\string\makeinnercover is intended for master mode}\fi
}
\newcommand{\cuz@master@declarationpage}[2]{%
    \cleardoublepage\thispagestyle{empty}\begingroup
    \songti\zihao{4}\setlength{\parindent}{2em}\setlength{\parskip}{0pt}
    \setlength{\baselineskip}{28pt}% 声明正文采用较宽松行距，后续按学校正式规范校准
    \begin{center}{\heiti\zihao{3}\bfseries #1\par}\end{center}
    \vspace{2.5em}#2\par\vfill
    \noindent\hfill 作者签名：\rule{5em}{0.4pt}\qquad 日期：\rule{2em}{0.4pt}年\rule{2em}{0.4pt}月\rule{2em}{0.4pt}日\par
    \endgroup\clearpage
}
\newcommand{\cuz@master@copyrightpage}{%
    \cleardoublepage\thispagestyle{empty}\begingroup
    \songti\zihao{4}\setlength{\parindent}{2em}\setlength{\parskip}{0pt}
    \setlength{\baselineskip}{26pt}
    \begin{center}{\heiti\zihao{3}\bfseries 学位论文版权使用授权书\par}\end{center}
    \vspace{2.5em}
    本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权浙江传媒学院可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。\par
    \vspace{2em}本学位论文属于：\par\vspace{1em}
    \noindent 1. 保密\,\ensuremath{\square}，在\rule{3em}{0.4pt}年解密后适用本授权书。\par\vspace{1em}
    \noindent 2. 不保密\,\ensuremath{\square}。\par
    \vspace{0.5em}\hfill（请在以上相应方框内打“√”）\par\vfill
    \noindent 作者签名：\rule{5em}{0.4pt}\qquad 日期：\rule{2em}{0.4pt}年\rule{2em}{0.4pt}月\rule{2em}{0.4pt}日\par\vspace{1.5em}
    \noindent 导师签名：\rule{5em}{0.4pt}\qquad 日期：\rule{2em}{0.4pt}年\rule{2em}{0.4pt}月\rule{2em}{0.4pt}日\par
    \endgroup\clearpage
}
\newcommand{\cuz@master@aiunusedpage}{%
    \cuz@master@declarationpage{学位论文关于未使用人工智能工具的声明}{本人在学位论文的研究与撰写过程中未使用任何生成式人工智能工具（指能够根据提示自动生成文本、代码、图表等内容的大模型及其衍生工具）。所有内容均基于个人研究、文献阅读及实验数据完成，本人承诺符合学术诚信要求，论文中不存在任何人工智能辅助生成内容。违反本声明所产生的责任与后果，由本人独立承担。}%
}
\newcommand{\cuz@master@aiusedpage}{%
    \cuz@master@declarationpage{学位论文关于使用人工智能工具的声明}{本人在学位论文撰写过程中使用了人工智能工具，现就有关使用情况说明如下：本学位论文的核心观点、研究设计、实验方案、论证过程均由本人独立完成；人工智能生成内容均经过本人人工审核、修改与验证，并对其内容负责。本人对论文全部内容的原创性、真实性、学术规范性承担全部责任，不存在由人工智能代写、伪造等学术不端行为。本人承诺人工智能工具在学位论文（实践成果报告）中的使用符合国家相关法律法规要求，不存在不当使用行为，愿意接受审查与监督，并独立承担相应责任和后果。\par\vspace{1em}\noindent 一、工具名称、版本号：\cuz@value@aiprovider\par\vspace{0.8em}\noindent 二、使用范围及过程：\cuz@value@aiusage\par\vspace{0.8em}\noindent 三、涉及章节、段落、图表及其他说明：\cuz@value@aicontent}%
}
% 保存本科原有声明页实现。硕士专用声明不得改变本科声明页版式。
\let\cuz@bachelor@makedeclaration\makedeclaration
\renewcommand{\makedeclaration}{%
    \ifcuz@master
      \cuz@master@declarationpage{浙江传媒学院学位论文原创性声明}{本人郑重声明：所提交的学位论文是本人在导师的指导下，独立进行研究所取得的研究成果。除文中已经加以标注引用的内容外，本论文不包含其他个人或集体已经发表或撰写过的研究成果，也不含为获得浙江传媒学院或其它教育机构的学位证书而使用过的材料。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式标明。本人承担本声明的法律责任。}
      \cuz@master@copyrightpage
      \ifdefstring{\cuz@ai}{none}{}{%
        \ifdefstring{\cuz@ai}{used}{%
          \cuz@master@aiusedpage
        }{%
          \cuz@master@aiunusedpage
        }%
      }%
    \else
      \cuz@bachelor@makedeclaration
    \fi
}

%---------------------------------------------------------------------------%
%->> Configure table of contents
%---------------------------------------------------------------------------%
%- define spacing and length
\def\@dotsep{1mu}% spacing for dots
\def\@pnumwidth{1em}% spacing between titles and page numbers
\def\@tocrmarg{1em}% right margin indentation
\def\@chaptervspace{1ex}% spacing between chapter titles
%- redefine dottedtocline from classes.dtx and latex.ltx
\renewcommand*{\@dottedtocline}[5]{% [<level>,<indent>,<numwidth>,<title>,<page>]
    \ifnum #1>\c@tocdepth \else
        \vskip \z@ \@plus.2\p@
        {\leftskip #2\relax \rightskip \@tocrmarg \parfillskip -\rightskip
            \parindent #2\relax\@afterindenttrue
            \interlinepenalty\@M
            \leavevmode \zihao{-4}%\sffamily
            \@tempdima #3\relax
            \advance\leftskip \@tempdima \null\nobreak\hskip -\leftskip
            {#4}\nobreak
            % \leaders\hbox{$\m@th\mkern \@dotsep \cdot\mkern \@dotsep$}
            \leaders\hbox{$\m@th\mkern \@dotsep \hbox{.}\mkern \@dotsep$}
            \hfill
            \nobreak
            \hb@xt@\@pnumwidth{\hfil\normalfont \normalcolor #5}%
            \par\penalty\@highpenalty}%
    \fi
}
%- redefine l@part from book.cls to add dotted toc line
\renewcommand*{\l@part}[2]{% [<title>,<page>]
    \ifnum \c@tocdepth >-2\relax
        \addpenalty{-\@highpenalty}%
        \addvspace{2.25em \@plus\p@}%
        \setlength\@tempdima{3em}%
        \begingroup
        \parindent \z@ \rightskip \@pnumwidth
        \parfillskip -\@pnumwidth
        {
            \leavevmode\zihao{-4}%\sffamily
            #1
            % \leaders\hbox{$\m@th\mkern \@dotsep \cdot\mkern \@dotsep$}% add dotted toc line
            \leaders\hbox{$\m@th\mkern \@dotsep \hbox{.}\mkern \@dotsep$}
            \hfil \hb@xt@\@pnumwidth{\hss #2}
        }\par
        \nobreak
        \global\@nobreaktrue
        \everypar{\global\@nobreakfalse\everypar{}}%
        \endgroup
    \fi
}
%- redefine l@chapter from book.cls to add dotted toc line
\renewcommand*{\l@chapter}[2]{% [<title>,<page>]
    \ifnum \c@tocdepth >\m@ne
        \addpenalty{-\@highpenalty}%
        % \vskip \@chaptervspace \@plus\p@
        \setlength\@tempdima{1.5em}%
        \begingroup
        \parindent \z@ \rightskip \@pnumwidth
        \parfillskip -\@pnumwidth
        \leavevmode \zihao{-4}%\sffamily
        \advance\leftskip\@tempdima
        \hskip -\leftskip
        #1\nobreak
        % \leaders\hbox{$\m@th\mkern \@dotsep \cdots\mkern \@dotsep$}% add dotted toc line
        \leaders\hbox{$\m@th\mkern \@dotsep \hbox{.}\mkern \@dotsep$}
        \hfil \nobreak\hb@xt@\@pnumwidth{\hss #2}\par
        \penalty\@highpenalty
        \endgroup
    \fi
}
\renewcommand*\l@section{\@dottedtocline{1}{2em}{2.1em}}
\renewcommand*\l@subsection{\@dottedtocline{2}{4em}{3em}}
\renewcommand*\l@subsubsection{\@dottedtocline{3}{6em}{3.8em}}
%---------------------------------------------------------------------------%
%->> Redefine Chapter styles
%---------------------------------------------------------------------------%
\renewcommand\chapter{%
  \ifcuz@doublesided\cleardoublepage\else\clearpage\fi%
  \phantomsection	%
  \global\@topnum\z@ %
  \@afterindenttrue % indentation of the first paragraph
  \secdef\@chapter\@schapter}
\def\@chapter[#1]#2{%
    \ifnum \c@secnumdepth >\m@ne
        \if@mainmatter
            \refstepcounter{chapter}%
            \addcontentsline{toc}{chapter}{\protect\numberline{\CTEXthechapter}#1}
        \else
            \addcontentsline{toc}{chapter}{#1}%
        \fi
    \else
        \addcontentsline{toc}{chapter}{#1}%
    \fi
    \chaptermark{#1}%
    % add 10pt space at the corresponding position of figure list and table list
    %\addtocontents{lof}{\protect\addvspace{10\p@}}%
    %\addtocontents{lot}{\protect\addvspace{10\p@}}%
    \@makechapterhead{#2}
    \@afterheading
}
\def\@makechapterhead#1{%
    \ifcuz@master
        % 硕士：三号黑体居中，章序与标题之间空一个汉字。
        {\parindent\z@\centering\heiti\zihao{3}\bfseries
            \ifnum\c@secnumdepth>\m@ne
                \if@mainmatter
                    \CTEXthechapter\hskip 1em%
                \fi
            \fi
            \interlinepenalty\@M #1\par\nobreak}
        \vspace{24pt}%
    \else
        % 本科沿用原有标题格式，避免硕士版式改造影响本科。
        {\parindent\z@\songti\zihao{4}\bfseries\rmfamily
            \ifnum\c@secnumdepth>\m@ne
                \if@mainmatter\CTEXthechapter\hskip 0.5em\fi
            \fi
            \interlinepenalty\@M #1\par\nobreak}
        \vspace{.6ex}%
    \fi
}
\def\@schapter#1{%
    \@makeschapterhead{#1}
    \@afterheading
}
\def\@makeschapterhead#1{%
    % \vspace*{1.5ex} % \vspace*{20\p@}%
    {
            \parindent \z@ \centering
            \heiti\zihao{3}\bfseries%\sffamily
            \interlinepenalty\@M
            #1\par\nobreak
        }
    % \vspace{1.5ex} % \vskip 24\p@
}
%---------------------------------------------------------------------------%
%->> Define some useful environments
%---------------------------------------------------------------------------%
%- define Chinese keywords
\newcommand{\chinesekeywords}[1]{%
    {\bfseries\cuz@label@chinesekeywords} #1%
}
%- define Chinese abstract
\newenvironment{chineseabstract}[1]{%
    \clearpage
    \ifcuz@master
        \phantomsection
        \addcontentsline{toc}{chapter}{\cuz@label@chineseabstract}%
        \begingroup
        \setlength{\parindent}{2em}%
        \setlength{\parskip}{0pt}%
        \setlength{\baselineskip}{20pt}% 固定 20 磅行距
        \begin{center}{\zihao{3}\heiti\cuz@value@title\par}\vspace{1.5em}%
            {\zihao{-3}\heiti\bfseries 摘要\par}\end{center}\vspace{1em}%
        \zihao{-4}\songti
        \def\temp{\par\vspace{1.5em}{\zihao{4}\heiti\bfseries 关键词：}\zihao{-4}\songti #1}%
    \else
        \begin{center}\zihao{3}\heiti\cuz@value@title\end{center}
        \par {\bfseries\cuz@label@chineseabstract：}%
        \def\temp{\chinesekeywords{#1}}%
    \fi
}{%
    \par\temp\par
    \ifcuz@master\endgroup\fi
}
%- define English keywords
\newcommand{\englishkeywords}[1]{%
    {\bfseries\cuz@label@englishkeywords} #1%
}
%- define English abstract
\newenvironment{englishabstract}[1]{%
    \ifcuz@master
        \phantomsection
        \addcontentsline{toc}{chapter}{\cuz@label@englishabstract}%
        \begingroup
        \setlength{\parindent}{2em}%
        \setlength{\parskip}{0pt}%
        \setlength{\baselineskip}{20pt}%
        \begin{center}{\zihao{3}\rmfamily\bfseries\MakeTextUppercase{\cuz@value@englishtitle}\par}\vspace{3em}%
            {\zihao{4}\bfseries ABSTRACT\par}\end{center}\vspace{2em}%
        \zihao{-4}\rmfamily
        \def\temp{\par\vspace{2em}{\zihao{4}\bfseries KEY WORDS: }\zihao{-4}\rmfamily #1}%
    \else
        \begin{center}\zihao{3}\bfseries\MakeTextUppercase{\cuz@value@englishtitle}\end{center}
        \par {\bfseries\cuz@label@englishabstract:}\hspace{-.5em}%
        \def\temp{\englishkeywords{#1}}%
    \fi
}{%
    \par\temp\par
    \ifcuz@master\endgroup\fi
}
%- define acknowledgement
\newenvironment{acknowledgement}{
    \intotoc{\cuz@label@acknowledgement}% should be placed first
    \chapter*{\songti\cuz@label@acknowledgement}
    \chaptermark{\cuz@label@acknowledgement}
    \vspace{2ex}
    \ifcuz@master
        \zihao{-4}\songti\selectfont
        \setlength{\parindent}{2em}% 硕士正文/后置部分统一首行缩进
        \setlength{\parskip}{0pt}%
        \setlength{\baselineskip}{20pt}%
    \fi
}{
    \par
}
%- define appendices
\newenvironment{appendices}{
    \begingroup
    \intotoc{\cuz@label@appendices}% should be placed first
    \chapter*{\songti\cuz@label@appendices}
    \chaptermark{\cuz@label@appendices}
    \vspace{2ex}
    % 启用附录模式：使用section作为主要层级，编号改为字母格式
    \setcounter{section}{0}
    \setcounter{equation}{0}
    \setcounter{figure}{0}
    \setcounter{table}{0}
    % 重新定义section编号格式为字母（A, B, C...）
    \renewcommand{\thesection}{\Alph{section}}
    \renewcommand{\thesubsection}{\thesection.\arabic{subsection}}
    \renewcommand{\thesubsubsection}{\thesubsection.\arabic{subsubsection}}
    % 重新定义图表编号格式，使用section的字母编号
    \renewcommand{\thefigure}{\thesection\cuz@label@captionnumberconnector\arabic{figure}}
    \renewcommand{\thetable}{\thesection\cuz@label@captionnumberconnector\arabic{table}}
    \renewcommand{\theequation}{\thesection\cuz@label@captionnumberconnector\arabic{equation}}
    % 修改section标题格式，使其与正文section保持一致
    \ctexset{
        section = {
            format = \linespread{1.5}\zihao{-4}\bfseries\raggedright,
            number = \Alph{section},
            name = {},
            aftername = \hskip 0.5em,
            beforeskip = 0.4ex,
            afterskip = 0.4ex,
            indent = 2em,
        }
    }
    \ifcuz@master
        \zihao{-4}\songti\selectfont
        \setlength{\parindent}{2em}%
        \setlength{\parskip}{0pt}%
        \setlength{\baselineskip}{20pt}%
    \fi
}{
    \par
    \endgroup
}
\newenvironment{cuzchapter}[2]{
    \chapter{#1}
    \label{#2}
    % \renewcommand{\baselinestretch}{1.3}
    % \setlength{\parskip}{0.4\baselineskip}
    % \selectfont
}{
    \par
}
%---------------------------------------------------------------------------%
%->> Customized bibliography settings
%---------------------------------------------------------------------------%
\ifcuz@plain%
    \def\bibetal{\cuz@value@englishbibetal}
    \def\biband{\cuz@value@englishbiband}
\else%
    \def\bibetal{\cuz@value@chinesebibetal}
    \def\biband{\cuz@value@chinesebiband}
\fi
%---------------------------------------------------------------------------%
\endinput

