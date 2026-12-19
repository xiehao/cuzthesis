# -*- mode: perl -*-
# Reproducible XeLaTeX build configuration for cuzthesis.
$pdf_mode = 5;
$xelatex = 'xelatex -shell-escape -file-line-error -synctex=1 %O %S';
$lualatex = 'lualatex -shell-escape -file-line-error -synctex=1 %O %S';
$pdflatex = 'pdflatex -shell-escape -file-line-error -synctex=1 %O %S';

# Bibliography: latexmk invokes BibTeX when required.
$bibtex_use = 1.5;
$biber = 'biber --bblencoding=utf8 -u -U --output_safechars %O %S';
$max_repeat = 6;
$out_dir = 'cache';
$preview_continuous_mode = 0;
$preview_mode = 0;
$clean_ext = 'synctex.gz synctex.gz(busy) run.xml tex.bak bbl bcf fdb_latexmk run tdo %R-blx.bib';

# Search source, style, and bibliography trees (actual repository layout).
$ENV{'TEXINPUTS'} = './/:./src//:./styles//:' . ($ENV{'TEXINPUTS'} // '');
$ENV{'BIBINPUTS'} = './bibliography//:' . ($ENV{'BIBINPUTS'} // '');
$ENV{'BSTINPUTS'} = './bibliography//:' . ($ENV{'BSTINPUTS'} // '');
$ENV{'TEXEDIT'} = 'texworks --position=%d "%s"';
