# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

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
