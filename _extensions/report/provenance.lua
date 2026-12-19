--- provenance.lua: mark passages that an AI system wrote.
---
--- A div with class `ai` gets a margin bar and a label, in HTML and in the PDF.
--- The optional attribute `by` names the system: `::: {.ai by="Claude"}`.
--- With `ai-marks: false` in the document metadata, the marks go and the text
--- stays. The disclosure section of the report is independent of this setting.

local show = true

local COLOR = "#5b8db8"

local function typst_open(by)
  local label = "AI-written"
  if by and by ~= "" then
    label = label .. " · " .. by
  end
  return pandoc.RawBlock(
    "typst",
    '#block(stroke: (left: 1.5pt + rgb("' .. COLOR .. '")), inset: (left: 0.8em))['
      .. '#block(below: 0.6em)[#text(size: 0.8em, fill: rgb("' .. COLOR .. '"))[' .. label .. "]]\n"
  )
end

return {
  {
    Meta = function(meta)
      if meta["ai-marks"] == false then
        show = false
      end
    end,
  },
  {
    Div = function(el)
      if not el.classes:includes("ai") then
        return nil
      end
      if not show then
        return el.content
      end
      if quarto.doc.is_format("typst") then
        local blocks = pandoc.Blocks({ typst_open(el.attributes.by) })
        blocks:extend(el.content)
        blocks:insert(pandoc.RawBlock("typst", "]"))
        return blocks
      end
      return el
    end,
  },
}
