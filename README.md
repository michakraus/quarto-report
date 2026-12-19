# quarto-report

A Quarto format for research reports, with HTML for the web and a PDF typeset
by Typst, plus the reusable GitHub workflow that renders and publishes them.

## Start a report

```bash
quarto use template michakraus/quarto-report
```

This creates `index.qmd`, `_macros.qmd`, `references.bib`, `_quarto.yml`, the
extension in `_extensions/` and the workflow `.github/workflows/publish.yml`.
`quarto render` writes `_site/index.html` and `_site/index.pdf`.

Update the format of an existing report with
`quarto update michakraus/quarto-report`.

## What the format adds

| feature | how |
|:--|:--|
| Typst PDF with New Computer Modern for text and math | `report-typst` |
| repair of TeX math that Pandoc translates wrongly to Typst: `\;`, `\!`, `\hspace`, `\mspace`, `\limits`, `\nolimits`, `\|`, `\operatorname` | `typst-math.lua` |
| an end-of-proof box in HTML and PDF | `qed.lua` |
| a mark for passages that an AI system wrote: `::: {.ai by="…"}`, removed with `ai-marks: false` | `provenance.lua` |
| one set of math macros for HTML and PDF | `\newcommand` in `_macros.qmd`, expanded by Pandoc |
| the same citation style in HTML and PDF | `citeproc: true` |
| a light and a dark HTML theme in the style of VitePress, with a switch between them | `report.scss`, `report-dark.scss` |

## A report with one page per section

A long report can be a Quarto book: `project: type: book` with the sections
under `book: chapters` and the appendices under `book: appendices`. The HTML
then has one page per section and lists the sections and the appendices in the
left sidebar; the PDF stays one document. Give the book `output-file: index`,
so that the PDF is `index.pdf`, as the workflow expects. Set `toc: false` for
`report-html`, leave out `other-links`, and link the PDF from the sidebar with
`book: sidebar: tools`. With `book: sidebar: style: docked`, the theme puts the
sidebar at the left edge of the window and centres the text to its right. Each chapter includes the macros with
`{{< include /_macros.qmd >}}`, and its image paths are relative to the
chapter's own file.

`tests/math.qmd` holds every construct that the filter repairs, and
`tests/check-math.sh` checks the generated Typst. `tests/check-math.sh typst`
runs the same checks without the filter and must fail.

## Publishing

`.github/workflows/publish.yml` calls `render.yml` of this repository at the tag
`v0`:

- a push to `main` renders the report and keeps HTML and PDF as artifacts;
- a tag `v*` also deploys the site to GitHub Pages and attaches the PDF to a
  GitHub Release.

A GitHub Pages site is public even when its repository is private. A draft
therefore stays off Pages until its first tag. Tag deploys need a rule for `v*`
under Settings → Environments → github-pages → Deployment branches and tags, and
Pages must use GitHub Actions as its source.

## Licence

The format and the workflows are under the MIT licence.
