# Known issues

## Upstream

### K1 · `\dfrac` and `\tfrac` lose their forced style in the Typst PDF

- **location:** `_extensions/report/typst-math.lua`
- **evidence:** Pandoc 3.10 writes `$\tfrac{1}{2}$` and `$\dfrac{1}{2}$` both as `$1 / 2$`, so Typst
  sets each fraction in the style of its surroundings. HTML keeps the forced style.
- **kind:** upstream
- **found:** 2026-12-19

### K2 · An inline `cases` environment is cramped in the Typst PDF

- **location:** —
- **evidence:** `$f(x) = \begin{cases} x^2 & x \ge 0 \\ -x & x < 0 \end{cases}$` becomes
  `cases(delim: "{", x^2 & x gt.eq 0, - x & x < 0)`, which Typst sets at text size with no visible
  gap between the columns. In display math the same environment renders correctly.
- **kind:** upstream
- **found:** 2026-12-19
