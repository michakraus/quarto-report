--- typst-math.lua: repair TeX math that Pandoc's Typst writer translates wrongly.
---
--- Pandoc rounds every math space to a whole em (`\;` becomes 0em, `\!` becomes
--- -1em), drops `\limits` and `\nolimits`, writes `\|` as the relation
--- `parallel`, and writes `\operatorname` as plain text without operator
--- spacing. This filter rewrites the TeX before the translation and patches the
--- Typst after it. It touches only math that holds one of these constructs; all
--- other math goes through Pandoc unchanged. It runs on Typst output only, after
--- Quarto's own filters, so that equation numbering is already in place.

if not quarto.doc.is_format("typst") then
  return {}
end

-- TeX big operators and their Typst names, as Pandoc writes them.
local OPERATORS = {
  int = "integral",
  iint = "integral.double",
  iiint = "integral.triple",
  oint = "integral.cont",
  sum = "sum",
  prod = "product",
}

local TYPST_OPERATORS = {}
for _, name in pairs(OPERATORS) do
  TYPST_OPERATORS[name] = true
end

-- Units that TeX and Typst share. Any other unit is left to Pandoc.
local UNITS = { em = true, pt = true, mm = true, cm = true, ["in"] = true }

local PLACEHOLDER = "QZPHQ"

-- The fixed delimiter sizes of `\big`, `\Big`, `\bigg` and `\Bigg`, with an
-- optional `l`, `m` or `r`, and the Typst code of each delimiter they take.
-- Pandoc writes these as a scaled glyph, whose box keeps its unscaled width,
-- so a gap opens beside the delimiter; `lr` with a size sets it like TeX.
local BIG_SIZES = { big = "1.2em", Big = "1.8em", bigg = "2.4em", Bigg = "3em" }

local BIG_DELIMITERS = {
  ["("] = "\\(",
  [")"] = "\\)",
  ["["] = "\\[",
  ["]"] = "\\]",
  ["|"] = "|",
  ["/"] = "/",
  ["\\{"] = "\\{",
  ["\\}"] = "\\}",
  ["\\lbrace"] = "\\{",
  ["\\rbrace"] = "\\}",
  ["\\|"] = "‖",
  ["\\Vert"] = "‖",
  ["\\lVert"] = "‖",
  ["\\rVert"] = "‖",
  ["\\vert"] = "|",
  ["\\lvert"] = "|",
  ["\\rvert"] = "|",
  ["\\langle"] = "chevron.l",
  ["\\rangle"] = "chevron.r",
  ["\\lfloor"] = "floor.l",
  ["\\rfloor"] = "floor.r",
  ["\\lceil"] = "ceil.l",
  ["\\rceil"] = "ceil.r",
}

--- Reads the delimiter that follows a `\big` command at position `i` of `s`.
--- Returns its Typst code ("" for the empty delimiter `.`) and the position
--- after it, or nil when it is not a delimiter of `BIG_DELIMITERS`.
local function big_delimiter(s, i)
  i = s:find("%S", i)
  if not i then
    return nil
  end
  if s:sub(i, i) == "." then
    return "", i + 1
  end
  local token = s:match("^\\%a+", i) or s:sub(i, i + (s:sub(i, i) == "\\" and 1 or 0))
  local code = BIG_DELIMITERS[token]
  if not code then
    return nil
  end
  return code, i + #token
end

--- Reads the brace group that starts at or after position `i` of `s`.
--- Returns its inner text and the position after the closing brace, or nil
--- when the next non-space character is not an opening brace.
local function brace_group(s, i)
  i = s:find("%S", i)
  if not i or s:sub(i, i) ~= "{" then
    return nil
  end
  local depth, j = 0, i
  while j <= #s do
    local c = s:sub(j, j)
    if c == "\\" then
      j = j + 2
    else
      if c == "{" then
        depth = depth + 1
      elseif c == "}" then
        depth = depth - 1
        if depth == 0 then
          return s:sub(i + 1, j - 1), j + 1
        end
      end
      j = j + 1
    end
  end
  error("typst-math.lua: unbalanced braces in math: " .. s)
end

--- Converts the argument of `\hspace` or `\mspace` to a Typst length, or nil.
local function length(command, arg)
  local value, unit = arg:match("^%s*(-?%d*%.?%d+)%s*(%a+)%s*$")
  if not value then
    return nil
  end
  if command == "mspace" then
    if unit ~= "mu" then
      return nil
    end
    return string.format("%.4fem", tonumber(value) / 18)
  end
  if not UNITS[unit] then
    return nil
  end
  return value .. unit
end

--- Rewrites the TeX of one formula. Returns the new TeX, the Typst code of each
--- placeholder, and every big operator in order with its limits mode.
local function rewrite(tex)
  local out, patches, ops = {}, {}, {}
  local function placeholder(code)
    patches[#patches + 1] = code
    return "\\text{" .. PLACEHOLDER .. #patches .. "}"
  end

  local i = 1
  while i <= #tex do
    local c = tex:sub(i, i)
    if c ~= "\\" then
      out[#out + 1] = c
      i = i + 1
    else
      local name = tex:match("^%a+", i + 1)
      if not name then
        local symbol = tex:sub(i + 1, i + 1)
        if symbol == ";" then
          out[#out + 1] = placeholder("#h(0.2778em)")
        elseif symbol == "!" then
          out[#out + 1] = placeholder("#h(-0.1667em)")
        elseif symbol == "|" then
          out[#out + 1] = "\\Vert "
        else
          out[#out + 1] = "\\" .. symbol
        end
        i = i + 2
      else
        local after = i + 1 + #name
        local starred = tex:sub(after, after) == "*"
        local arg_start = starred and after + 1 or after
        if name == "hspace" or name == "mspace" then
          local arg, next_i = brace_group(tex, arg_start)
          local h = arg and length(name, arg)
          if h then
            out[#out + 1] = placeholder("#h(" .. h .. ")")
            i = next_i
          else
            out[#out + 1] = "\\" .. name
            i = after
          end
        elseif BIG_SIZES[name:match("^(%a-)[lmr]?$") or ""] and big_delimiter(tex, after) then
          local size = BIG_SIZES[name:match("^(%a-)[lmr]?$")]
          local code, next_i = big_delimiter(tex, after)
          if code == "" then
            out[#out + 1] = placeholder("")
          else
            out[#out + 1] = placeholder("lr(" .. code .. ", size: #" .. size .. ")")
          end
          i = next_i
        elseif name == "operatorname" then
          local arg, next_i = brace_group(tex, arg_start)
          local text = arg and arg:gsub("\\[,;: ]", " ")
          if text and text:match("^[%w%-' ]+$") then
            local limits = starred and ", limits: #true" or ""
            out[#out + 1] = placeholder('op("' .. text .. '"' .. limits .. ")")
            i = next_i
          else
            out[#out + 1] = "\\" .. name
            i = after
          end
        else
          if OPERATORS[name] then
            local modifier = tex:match("^%s*\\(%a+)", after)
            local mode = false
            if modifier == "limits" then
              mode = "limits"
            elseif modifier == "nolimits" then
              mode = "scripts"
            end
            ops[#ops + 1] = { name = OPERATORS[name], mode = mode }
          end
          out[#out + 1] = "\\" .. name
          i = after
        end
      end
    end
  end
  return table.concat(out), patches, ops
end

--- Wraps each big operator that carried `\limits` or `\nolimits` in TeX.
--- The k-th operator in the Typst output is the k-th operator in the TeX.
local function wrap_operators(typ, ops, tex)
  local seen = 0
  local result = typ:gsub("[%a][%w%.]*[%w]", function(token)
    if not TYPST_OPERATORS[token] then
      return nil
    end
    seen = seen + 1
    local op = ops[seen]
    if op == nil or op.name ~= token then
      error("typst-math.lua: big operators of the TeX and the Typst do not match in: " .. tex)
    end
    if op.mode then
      return op.mode .. "(" .. token .. ")"
    end
    return nil
  end)
  if seen ~= #ops then
    error("typst-math.lua: big operators of the TeX and the Typst do not match in: " .. tex)
  end
  return result
end

local function to_typst(el, tex)
  local doc = pandoc.Pandoc({ pandoc.Plain({ pandoc.Math(el.mathtype, tex) }) })
  local typ = pandoc.write(doc, "typst", { wrap_text = "wrap-none" })
  return (typ:gsub("%s+$", ""))
end

return {
  {
    Math = function(el)
      local tex, patches, ops = rewrite(el.text)
      local limits = false
      for _, op in ipairs(ops) do
        if op.mode then
          limits = true
        end
      end
      if #patches == 0 and not limits then
        if tex == el.text then
          return nil
        end
        el.text = tex
        return el
      end

      local typ = to_typst(el, tex)
      if limits then
        typ = wrap_operators(typ, ops, el.text)
      end
      typ = typ:gsub('upright%("' .. PLACEHOLDER .. '(%d+)"%)', function(n)
        return patches[tonumber(n)]
      end)
      if typ:find(PLACEHOLDER, 1, true) then
        error("typst-math.lua: a placeholder survived the translation of: " .. el.text)
      end
      return pandoc.RawInline("typst", typ)
    end,
  },
}
