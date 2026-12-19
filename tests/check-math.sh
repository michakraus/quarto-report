#!/usr/bin/env bash
# Render tests/math.qmd to Typst and check the translation of each construct
# that Pandoc's Typst writer gets wrong without the report filter.
# Run from the repository root. Exits non-zero when any check fails.
# The optional argument names the format; `typst` renders without the filter
# and must fail, which shows that the checks can fail.
set -euo pipefail

format="${1:-report-typst}"
quarto render tests/math.qmd --to "$format" -M keep-typ:true
typ=tests/math.typ

failures=0

expect() {
  if ! grep -qF -- "$1" "$typ"; then
    echo "FAIL: expected '$1' in $typ ($2)"
    failures=$((failures + 1))
  fi
}

reject() {
  if grep -qF -- "$1" "$typ"; then
    echo "FAIL: found '$1' in $typ ($2)"
    failures=$((failures + 1))
  fi
}

expect '#h(0.2778em)' 'thick space \;'
expect '#h(-0.1667em)' 'negative thin space \!'
expect '#h(0.5em)' 'explicit \hspace'
expect '#h(0.5000em)' '\mspace in mu'
reject '#h(0em)' 'a space rounded to zero'
reject '#h(-1em)' 'a negative space rounded to -1em'
expect 'limits(integral)_Omega' '\int\limits'
expect 'limits(integral.cont)_(partial Omega)' '\oint\limits'
expect 'integral_0^1' '\int without \limits stays unchanged'
expect 'scripts(sum)_(k = 1)^N' '\sum\nolimits'
reject 'parallel' '\| written as a relation'
expect 'lr(bar.v.double z / 2 bar.v.double)' '\left\| ... \right\| grows'
expect 'op("tr")' '\operatorname'
expect 'op("arg min", limits: #true)' '\operatorname*'
expect '<eq-spaces>' 'equation label kept'
expect '<eq-limits>' 'equation label kept'
expect 'cases(delim: "{"' 'cases unchanged'
expect 'lr(\(, size: #1.2em)' '\bigl( as a fixed-size delimiter'
expect 'lr(\), size: #1.2em)' '\bigr) as a fixed-size delimiter'
expect 'lr(\[, size: #1.8em)' '\Bigl[ as a fixed-size delimiter'
expect 'lr(‖, size: #1.2em)' '\bigl\| as a fixed-size delimiter'
expect 'lr(chevron.l, size: #1.2em)' '\bigl\langle as a fixed-size delimiter'
expect 'lr(|, size: #1.8em)' '\Bigr| as a fixed-size delimiter'
reject '#scale(x:' 'a scaled delimiter glyph'
expect '<eq-big>' 'equation label kept'
expect '#show heading: set text(hyphenate: false)' 'headings not hyphenated'
expect '#show table.cell: set par(justify: false)' 'table cells ragged right'
expect 'kind: "quarto-float-tbl"): set block(breakable: true)' 'tables break across pages'

if [ "$failures" -ne 0 ]; then
  echo "$failures check(s) failed"
  exit 1
fi
echo "All math translation checks passed"
