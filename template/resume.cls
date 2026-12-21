%% resume.cls -- shared class for all CV variants
%% Single-column, serif, compact layout with ruled section headers.
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{template/resume}[2026/07/20 Single-source multi-variant CV class]

\LoadClass[letterpaper,10pt]{article}

\RequirePackage[left=0.55in,right=0.55in,top=0.5in,bottom=0.5in]{geometry}
% Fonts: a Helvetica clone, matching the sans-serif reference layout, with
% ligatures (fi, fl, ff) switched off so ATS parsers never see ligature glyphs.
% CI compiles with pdfLaTeX; the XeTeX branch serves local builds with tectonic.
% Both fonts are URW Nimbus Sans derivatives, so metrics and page breaks match.
\RequirePackage{iftex}
\ifXeTeX
  \RequirePackage{fontspec}
  \defaultfontfeatures{Extension=.otf, UprightFont=*-regular, BoldFont=*-bold,
    ItalicFont=*-italic, BoldItalicFont=*-bolditalic, Scale=0.92,
    Ligatures={NoCommon}}
  \setmainfont{texgyreheros}
  \setsansfont{texgyreheros}
\else
  \input{glyphtounicode}
  \pdfgentounicode=1
  \RequirePackage[T1]{fontenc}
  \RequirePackage[utf8]{inputenc}
  \RequirePackage[scaled=0.92]{helvet}
  \RequirePackage{microtype}
  % [f]: only fi, fl, ff...; keeps -- (en dash) and --- (em dash).
  \DisableLigatures[f]{encoding = *, family = *}
\fi
\renewcommand{\familydefault}{\sfdefault}
\RequirePackage{enumitem}
\RequirePackage{titlesec}
\RequirePackage{tabularx}
\RequirePackage{xcolor}
\RequirePackage{etoolbox}
\RequirePackage{needspace}
% bookmarks=false: section titles are uppercased through \MakeUppercase, which
% is awkward to expand inside PDF bookmarks, and a CV has no use for an outline.
\RequirePackage[hidelinks,bookmarks=false]{hyperref}

\pagestyle{empty}
\setlength{\parindent}{0pt}
\setlength{\tabcolsep}{0pt}
\raggedbottom
\raggedright
% No hyphenation: a split keyword ("Ten-sorFlow") no longer matches in an ATS.
\hyphenpenalty=10000
\exhyphenpenalty=10000

% ---------------------------------------------------------------------------
% Variant tagging
% ---------------------------------------------------------------------------
% Each variant file declares its identity via \cvsetvariant{<name>}. Content
% files then wrap variant-specific bullets in \cvitemif{tag,tag}{...} so that a
% given sentence is authored exactly once and merely switched on or off.
%
% Tags are matched literally -- there is deliberately no wildcard. Two phrasings
% of the same fact (e.g. a long and a short thesis line) can therefore never
% both fire, because no variant name appears in both tag lists.
% Valid tags: full, softeng, ai, data, consult, em.

\def\cv@variant{full}
\newcommand{\cvsetvariant}[1]{\def\cv@variant{#1}}

\newif\ifcv@match
\newcommand{\cvifvariant}[3]{%
  \cv@matchfalse
  \@for\cv@tag:=#1\do{%
    \ifx\cv@tag\cv@variant\cv@matchtrue\fi
  }%
  \ifcv@match#2\else#3\fi
}

% Bullet that only appears for the listed variants.
\newcommand{\cvitemif}[2]{\cvifvariant{#1}{\item #2}{}}

% Arbitrary block gated on variant.
\newcommand{\cvonly}[2]{\cvifvariant{#1}{#2}{}}

% ---------------------------------------------------------------------------
% Section headers: small-caps-free uppercase, bold, followed by a rule
% ---------------------------------------------------------------------------
% The fourth argument is before-code; ending it with \MakeUppercase makes
% titlesec pass the title in as that command's argument, so the whole heading is
% uppercased rather than just its first token.
\titleformat{\section}
  {\normalfont\large\bfseries}
  {}{0em}{\MakeUppercase}[\vspace{-0.6ex}\rule{\textwidth}{0.7pt}]
\titlespacing*{\section}{0pt}{1.6ex plus 0.4ex}{0.9ex}
% Never leave a section heading alone at the bottom of a page.
\preto\section{\needspace{6\baselineskip}}

% ---------------------------------------------------------------------------
% Header block
% ---------------------------------------------------------------------------
% \cvheader{Name}{one contact line}
\newcommand{\cvheader}[2]{%
  \begin{center}
    {\LARGE\bfseries #1}\\[0.5ex]
    {\small #2}
  \end{center}
  \vspace{-1ex}%
}

\newcommand{\cvsep}{\hspace{0.4em}|\hspace{0.4em}}
% Middle dot between role and team/domain on the role line.
\newcommand{\cvdot}{\hspace{0.35em}\textperiodcentered\hspace{0.35em}}

% Profile / summary paragraph.
\newcommand{\cvsummary}[1]{{\small #1}\par\vspace{0.4ex}}

% ---------------------------------------------------------------------------
% Entries
% ---------------------------------------------------------------------------
% \cventry[note]{Organisation}{Location}{Role \cvdot{} team/domain}{Date range}
% Line 1: bold organisation, location right-aligned.
% Line 2: grey italic role line, italic dates right-aligned. The optional note (e.g.
% Part-time, Contract, Internship) is appended to the role line.
% The location and dates get their own right-hand cells (rather than living in
% one "Org -- Location" string) so they align the way the reference layout does.
\definecolor{cvgrey}{gray}{0.35}
\newcommand{\cventry}[5][]{%
  \needspace{5\baselineskip}% keep the header with at least its first bullet
  \vspace{0.9ex}%
  \begin{tabularx}{\textwidth}{@{}X@{\hspace{1.5em}}r@{}}
    \textbf{#2} & #3\\
    {\leavevmode\color{cvgrey}\itshape #4\ifblank{#1}{}{\cvdot{}#1}} & \textit{#5}
  \end{tabularx}\par
  \vspace{-0.4ex}%
}

% Entry with no role line (achievements, certifications).
% \cvrecord{Title - Location}{Date}
\newcommand{\cvrecord}[2]{%
  \vspace{0.7ex}%
  \begin{tabularx}{\textwidth}{@{}X@{\hspace{1.5em}}r@{}}
    \textbf{#1} & #2
  \end{tabularx}\par
  \vspace{-0.3ex}%
}

% Free-standing descriptive line under an entry.
\newcommand{\cvdesc}[1]{{\small #1}\par}

% Tight bullet list.
\newlist{cvbullets}{itemize}{1}
\setlist[cvbullets]{
  label=\textbullet,
  leftmargin=1.4em,
  labelsep=0.5em,
  topsep=0.25ex,
  itemsep=0.15ex,
  parsep=0pt,
  partopsep=0pt,
  font=\small,
  before=\small,
}

% Skills block: bold category label on the left, comma-separated items on the
% right. Each row is typeset label-then-items, so text extraction stays in
% reading order.
% \begin{cvskills} \cvskill{Label}{items} ... \end{cvskills}
\newenvironment{cvskills}
  {\par\vspace{0.3ex}\small\renewcommand{\arraystretch}{1.1}%
   \tabularx{\textwidth}{@{}>{\bfseries}p{10.8em}@{}X@{}}}
  {\endtabularx\par}
\newcommand{\cvskill}[2]{#1 & #2\\}

\endinput
