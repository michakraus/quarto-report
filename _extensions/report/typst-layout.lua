--- typst-layout.lua: layout rules for the Typst PDF that Quarto's template leaves out.
---
--- Every PDF: headings are not hyphenated, captions are set flush left (a
--- justified caption of several lines otherwise ends in a centred last line),
--- table cells are set ragged right, since narrow justified columns open wide
--- gaps between words, and a long table breaks across pages instead of leaving
--- the rest of the page before it empty.
---
--- A book: Quarto resets the counters of equations, figures and tables at each
--- chapter but prints the numbers without the chapter, so "Equation 3" names a
--- different equation in every chapter. Here each number carries the number or
--- letter of its chapter, "(3.2)" and "Figure D.1"; a chapter without a number
--- keeps the plain counter.

if not quarto.doc.is_format("typst") then
  return {}
end

local LAYOUT = [[
#show heading: set text(hyphenate: false)
#show figure.caption: set align(start)
#show table.cell: set par(justify: false)
#show figure.where(kind: "quarto-float-tbl"): set block(breakable: true)
]]

local CHAPTER_NUMBERING = [[
#let report-chapter(n, loc: auto) = {
  let at = if loc == auto { here() } else { loc }
  let chapters = query(heading.where(level: 1).before(at))
  let chapter = if chapters.len() > 0 { chapters.last() } else { none }
  if chapter == none or chapter.numbering == none {
    str(n)
  } else {
    let k = counter(heading).at(chapter.location()).first()
    numbering(chapter.numbering, k).trim(".", at: end) + "." + str(n)
  }
}
#let equation-numbering = n => "(" + report-chapter(n) + ")"
#set figure(numbering: n => report-chapter(n))
#show ref: it => {
  let el = it.element
  if el == none or el.func() != math.equation { return it }
  let n = counter(math.equation).at(el.location()).first()
  let number = report-chapter(n, loc: el.location())
  if it.supplement == [] or it.supplement == none {
    link(el.location(), number)
  } else {
    link(el.location(), [#it.supplement~#number])
  }
}
]]

return {
  {
    Pandoc = function(doc)
      local code = LAYOUT
      if doc.meta.book ~= nil then
        code = code .. CHAPTER_NUMBERING
      end
      doc.blocks:insert(1, pandoc.RawBlock("typst", code))
      return doc
    end,
  },
}
