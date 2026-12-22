# Internship report: LaTeX authoring and PDF export

The report source is [report/internship-report.tex](report/internship-report.tex).
The content and chapter outline come from
[Internship_report.docx](Internship_report.docx), including its author details,
declaration, learning goals, personal notes and writing instructions.
[Pratical Training Report.pdf](Pratical%20Training%20Report.pdf) supplies the
format only: page layout, typography, cover arrangement and front/closing-page
presentation. The evaluation, technical references, answers and OneNote package
provide supporting evidence for the work described under the DOCX outline.

This setup supplies an editable report scaffold. The DOCX contains an outline
and drafting notes rather than a finished report; bracketed `Draft` notes carry
that guidance into LaTeX and mark prose still to write. The cover details and
declaration follow the DOCX, with spelling and grammar corrected. Its writing
instructions call for approximately 20–25 pages covering all nine tasks, with
the emphasis on concepts, theory and technical contributions at a high level.

## Format taken from the supplied PDF

The 25-page sample was inspected for text, fonts, page dimensions and visible
layout. It uses **US Letter, 612 × 792 PDF points**, rather than A4.

| Element | LaTeX setup |
| --- | --- |
| Page geometry | Letter portrait, one-inch margins |
| Body | 12 pt TeX Gyre Termes, a Times-style font available to pdfLaTeX |
| Paragraphs | Justified, no first-line indent, space between paragraphs; approximate sample line spacing |
| Headings | Bold, left aligned; `Chapter 1: Introduction` on one heading line where it fits; approximately 20/16/14 pt for chapter/section/subsection |
| Pagination | Arabic numbering from the cover, bottom right; no running header |
| Cover | University/company mark positions, centered academic heading and report title, identity table, year/location |
| Opening pages | Cover → Declaration with signature space → Acknowledgement → Table of Contents → Abstract |
| Main chapters | Eight chapters from the DOCX outline; the PDF supplies heading presentation |
| Closing pages | Unnumbered Conclusion and References, both included in the contents |
| Contents/citations | Generated contents with dot leaders; numeric citations in order of first use |
| Figures/tables | Numbered within sections, with captions and cross-reference support |

The sample heading `Abstraction` is corrected to `Abstract`. Actual pagination
depends on the finished prose, figures and available fonts; the scaffold does
not force the sample's page breaks or its exact 25-page count. These are
observations of the supplied example, not an independently verified university
format specification.

The university logo in `report/assets/vgu-logo.jpeg` comes from
`Internship_report.docx`. The cover uses the supplied
[company_logog.png](company_logog.png), copied unchanged to
`report/assets/company_logog.png` so the report folder remains self-contained
for export. Logo paths are configured in `report/metadata.tex`.

## Files to edit

| File | Purpose |
| --- | --- |
| [report/metadata.tex](report/metadata.tex) | Author, company, supervisor, internship dates, university, intake and logos |
| [report/preamble.tex](report/preamble.tex) | Fonts, margins, headings, contents, captions, citations and page style |
| [report/frontmatter/](report/frontmatter/) | Cover, declaration, acknowledgement and abstract |
| [report/chapters/](report/chapters/) | Eight chapters and conclusion; all nine tasks have labeled sections in `05-tasks-assigned.tex` |
| [report/references.bib](report/references.bib) | Bibliography entries; starts with the supplied internship evaluation |
| [report/assets/](report/assets/) | Logos, diagrams, plots and screenshots |
| [report/latexmkrc](report/latexmkrc) | pdfLaTeX build settings; latexmk handles bibliography and reference reruns |
| [scripts/report.ps1](scripts/report.ps1) | Windows build, watch, rebuild and cleanup commands |

Keep source files in UTF-8. The preamble uses `inputenc` and T5 font encoding
for Vietnamese names such as **Đào Hồng Minh**, with T1 encoding also available.
The Type 1 TeX Gyre fonts are Termes for body text, Heros for sans-serif text
and Cursor for monospace text. They are supplied by the TeX distribution and
do not require system-font lookup. Termes preserves the sample's Times-style
appearance; its metrics can produce different line breaks from Times New Roman.

## Local PDF export

Install a TeX distribution providing **pdfLaTeX**, **latexmk** and **Biber**.
On Windows, [MiKTeX's installation guide](https://miktex.org/howto/install-miktex)
describes the installer and missing-package installation. Install the Perl
runtime needed by latexmk as well, for example
[Strawberry Perl](https://strawberryperl.com/), if your distribution does not
already provide it. Reopen the terminal after installing tools so PATH updates
are available. A full [TeX Live](https://tug.org/texlive/) installation is another
option.

The LaTeX packages used here are `iftex`, `cmap`, `inputenc`, `fontenc`,
`tgtermes`, `tgheros`, `tgcursor`, `babel`, `geometry`,
`setspace`, `graphicx`, `array`, `tabularx`, `booktabs`, `amsmath`, `amssymb`,
`caption`, `titlesec`, `tocloft`, `fancyhdr`, `csquotes`, `biblatex`, `xurl`,
`hyperref` and `bookmark`. Install the `tex-gyre` font bundle and Vietnamese
T5 encoding support if the distribution does not already include them. These are TeX packages,
not Python dependencies. Keep BibLaTeX and Biber updated together through the
TeX distribution.

From this repository's root, run the following **when you want to compile**:

```powershell
.\scripts\report.ps1
```

The expected output is **`report/build/internship-report.pdf`**. All local
commands below use the same source and output directory:

```powershell
# Build and update the contents, citations and cross-references.
.\scripts\report.ps1 -Action Build

# Rebuild from cleaned generated state.
.\scripts\report.ps1 -Action Rebuild

# Explicitly watch and rebuild as files change; Ctrl+C stops the watcher.
.\scripts\report.ps1 -Action Watch

# Remove generated report output, including the PDF.
.\scripts\report.ps1 -Action Clean
```

If local script policy blocks the PowerShell helper, the direct latexmk command
below provides the same build without changing execution policy.

On Windows, Linux or macOS, the direct command is:

```text
cd report
latexmk -r latexmkrc -outdir=build internship-report.tex
```

Run it from `report/` so relative inputs, bibliography and assets resolve.
`latexmkrc` selects pdfLaTeX; latexmk also runs Biber and repeats the compiler
as needed for citations and cross-references. Build logs are written under `report/build/`. The build
directory and generated TeX artifacts are ignored by Git.

## VS Code

Install the recommended **LaTeX Workshop** extension and the local toolchain.
Open `report/internship-report.tex`, then run **LaTeX Workshop: Build LaTeX
project** (`Ctrl+Alt+B`). The configured recipe uses latexmk, pdfLaTeX and Biber.
Use **LaTeX Workshop: View LaTeX PDF file** to open the result in a tab.

Automatic compilation is disabled in `.vscode/settings.json`. File saves and
opening this repository do not start a build. Chapter files contain root-file
comments so the editor can find the main document. The build recipe is used
instead of a single engine call from a program magic comment.

## Overleaf export without a local TeX installation

Create an Overleaf project containing the **contents of `report/`**, including
`assets/`, `chapters/`, `frontmatter/`, `latexmkrc`, `metadata.tex`,
`preamble.tex` and `references.bib`. Set `internship-report.tex` as the main
document and select **pdfLaTeX** as compiler, then recompile and download the
PDF. The report source has no dependency on the reference DOCX/PDF/OneNote files
being present in the compilation project. Those remain writing sources in this
repository.

This is an optional export method; nothing is uploaded automatically.

## Writing and citations

Follow `Internship_report.docx` for the content plan and personal perspective.
The chapter names and drafting prompts follow its outline, with minor spelling
corrections; **Background** and **Motivation** belong under **Overview of the
Host Organization**. Use the DOCX's learning agenda, demonstration experience,
teamwork and personal evaluation to frame the technical evidence below.

Replace `\DraftNote{...}` with report prose as chapters are written. Use
`\cite{key}` with an entry in `references.bib`; cited entries appear in the
generated References chapter. Use `\label{...}` and `\ref{...}` for references
to tasks, figures and tables. For example, `Section~\ref{sec:task-6}` points to
the migration task. Place a figure's label after its caption.

Add actual diagram/image files to `report/assets/` before referring to them:

```latex
\begin{figure}[htbp]
  \centering
  \includegraphics[width=0.9\linewidth]{assets/system-overview.pdf}
  \caption{The documented system configuration.}
  \label{fig:system-overview}
\end{figure}
```

The existing evidence bundles support the task details and personal accounts
requested by the DOCX:

| Tasks | Primary writing sources |
| --- | --- |
| 1, 2, 4 | [Technical reference](Internship_Report_Tasks_1_2_4_Technical_Reference.md), [updated answers](clarification_answers/Answers_Tasks_1_2_4.md) |
| 3, 7 | [Technical reference](Internship_Tasks_3_5_7_Technical_Reference.md), [answers and report-wide context](clarification_answers/Answers_Tasks_3_7_and_Report_Wide.md) |
| 5 | [Task 5 answers](clarification_answers/Task5.md) and the Task 5 chapter in the Tasks 3/5/7 reference |
| 6 | [Technical reference](Task_6_S32G3_Migration_Technical_Reference.md), [updated answers](clarification_answers/task6.md); preserve the distinction between implemented results and proposed integration corrections |
| 8, 9 | [Technical reference](INTERNSHIP_TASK_8_9_TECHNICAL_REFERENCE.md), [updated answers and metric definitions](clarification_answers/ANSWERS_TASKS_8_9.md) |
| Personal experience | [OneNote package](Minh%20%40%20Bosch%20Group.onepkg) and the author's report-wide answers |

Use the updated answer qualifications when older passages differ. Cite public
sources for the underlying concepts. Keep measured results, internal
confirmation, implementation properties and assumptions distinguishable, and
use the author's confirmed scope without deriving work dates from commit dates.

## Setup verification

The PDF layout and DOCX content, outline and author details were inspected. The source files,
input paths, configuration and PowerShell syntax are checked statically during
setup. A LaTeX toolchain was not found on PATH, and no report compilation was
run under the repository's instruction to wait for build authorization. A
compiled PDF, final page count and rendered-layout comparison still require an
authorized build.

Tool documentation: [latexmk](https://ctan.org/pkg/latexmk),
[BibLaTeX/Biber](https://ctan.org/pkg/biblatex),
[TeX Gyre fonts](https://ctan.org/pkg/tex-gyre),
[searchable PDF text with cmap](https://ctan.org/pkg/cmap),
[LaTeX Workshop builds](https://github.com/James-Yu/LaTeX-Workshop/wiki/Compile),
and [Overleaf compiler selection](https://docs.overleaf.com/getting-started/recompiling-your-project/selecting-a-tex-live-version-and-latex-compiler).
