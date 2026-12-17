-- footnote-boxes.lua
--
-- Renders Markdown footnotes ([^1]) as collapsible boxes placed directly under
-- the paragraph that references them, open by default, instead of collecting
-- them in the margin or at the end of the document.

local notes = {}

-- Pass 1: number every footnote in document order and swap it for a marker.
local function number_notes(doc)
  local n = 0
  return doc:walk({
    Note = function(note)
      n = n + 1
      notes[n] = note.content
      return pandoc.Span({}, pandoc.Attr("", { "fn-box-pending" }, { { "n", tostring(n) } }))
    end,
  })
end

local function ref_link(n)
  return pandoc.RawInline("html", string.format(
    '<a href="#fnbox-%s" data-footnote-href="#fnbox-%s-body" id="fnboxref-%s" class="fn-box-ref" role="doc-noteref" aria-label="Footnote %s"><sup>%s</sup></a>',
    n, n, n, n, n))
end

local function note_box(n)
  local blocks = pandoc.List({
    pandoc.RawBlock("html", string.format(
      '<details class="fn-box" id="fnbox-%s" open role="doc-footnote">' ..
      '<summary><span class="fn-box-label">Footnote %s</span></summary>' ..
      '<div class="fn-box-body" id="fnbox-%s-body">', n, n, n)),
  })
  blocks:extend(notes[tonumber(n)])
  blocks:insert(pandoc.RawBlock("html",
    -- fn-box-end is an empty marker the stylesheet uses to spot footnote popups
    '<span class="fn-box-end" hidden></span></div></details>'))
  return blocks
end

-- The hover popup (Quarto's footnotes-hover) reads data-footnote-href, so it
-- shows only the note body, not the box header. The <sup> goes inside the
-- link: the popup attaches to the link's parent, and Bootstrap makes <sup>
-- position: relative, which would squeeze the popup to the width of a digit.

-- Pass 2: in every block list, put the boxes right after the block that cites them.
local function place_boxes(blocks)
  local out = pandoc.List()
  for _, block in ipairs(blocks) do
    local found = pandoc.List()
    if block.t == "Para" or block.t == "Plain" or block.t == "LineBlock" then
      block = block:walk({
        Span = function(span)
          if span.classes:includes("fn-box-pending") then
            found:insert(span.attributes.n)
            return ref_link(span.attributes.n)
          end
        end,
      })
    end
    out:insert(block)
    for _, n in ipairs(found) do
      out:extend(note_box(n))
    end
  end
  return out
end

function Pandoc(doc)
  if not quarto.doc.is_format("html") then return nil end
  doc = number_notes(doc)
  return doc:walk({ Blocks = place_boxes })
end
