# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- A light and a dark HTML theme in the style of VitePress: `report.scss` and
  `report-dark.scss`, on top of Bootswatch `cosmo`. A book with a docked sidebar has the
  sidebar at the left edge of the window and the text centred to its right.
- README: how to make a report with one page per section as a Quarto book.
- `typst-layout.lua`, layout rules for the PDF: headings are not hyphenated,
  captions are set flush left, table cells are set ragged right, and a long
  table breaks across pages, with its header repeated. In a book,
  the numbers of equations, figures and tables carry the number or letter of
  their chapter, "(3.2)" and "Table D.1", since Quarto restarts them in every
  chapter.

### Fixed

- `\big`, `\Big`, `\bigg` and `\Bigg` delimiters, with or without `l`, `m` or
  `r`, no longer leave a gap beside them in the PDF: `typst-math.lua` writes
  them as `lr(..., size: ...)` instead of Pandoc's scaled glyph.

### Changed

- The PDF link of the HTML moves from the format to the template's
  `_quarto.yml`, so that a book can link the PDF from its sidebar instead.

- The `report` format: `report-html` and `report-typst`, with New Computer
  Modern for text and math in the PDF and the same citation style in both.
- `typst-math.lua`, which repairs the Typst translation of `\;`, `\!`,
  `\hspace`, `\mspace`, `\limits`, `\nolimits`, `\|` and `\operatorname`.
- `qed.lua`, which ends every proof with a box.
- `provenance.lua`, which marks passages that an AI system wrote.
- The template: `index.qmd`, `_macros.qmd`, `references.bib`, `_quarto.yml`.
- `render.yml`, the reusable workflow that renders, deploys to GitHub Pages and
  attaches the PDF to a release; `publish.yml`, the template's caller.
- `tests/math.qmd` and `tests/check-math.sh`, with `test.yml` to run them.
