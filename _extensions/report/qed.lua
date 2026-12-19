--- qed.lua: end every proof with a box, as amsthm does in LaTeX.
---
--- Quarto parses `::: {.proof}` into its own `Proof` node, which it renders
--- without an end mark. This filter appends a right-aligned box to the last
--- paragraph of each proof, or a paragraph that holds only the box when the
--- proof ends with another block. Remarks and solutions share the node and get
--- no box.

local function mark()
  if quarto.doc.is_format("typst") then
    return pandoc.RawInline("typst", "#h(1fr)$square.stroked$")
  elseif quarto.doc.is_format("html") then
    return pandoc.Span({ pandoc.Str("□") }, { class = "qed" })
  end
  return nil
end

return {
  {
    Proof = function(el)
      if el.type:lower() ~= "proof" then
        return nil
      end
      local m = mark()
      if m == nil then
        return nil
      end
      local content = el.div.content
      local last = content[#content]
      if last and (last.t == "Para" or last.t == "Plain") then
        last.content:insert(m)
      else
        content:insert(pandoc.Para({ m }))
      end
      return el
    end,
  },
}
