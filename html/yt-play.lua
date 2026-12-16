-- yt-play.lua
--
-- An empty span with class yt-play becomes a small inline play button that
-- plays a YouTube video's audio (in a mini-player docked bottom-right):
--
--   A.D.D. by System of a Down []{.yt-play yt="1vXHbJJYwb0" title="A.D.D."}
--
-- Attributes: yt (video id, required), title (for the label), start (seconds).
-- Behaviour lives in yt-play.js, inlined once per page that uses it.

local used = false

local function esc(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local ICON_PLAY = '<svg class="yt-icon-play" viewBox="0 0 16 16" aria-hidden="true"><path d="M5 3.5v9l7.5-4.5z"/></svg>'
local ICON_PAUSE = '<svg class="yt-icon-pause" viewBox="0 0 16 16" aria-hidden="true"><path d="M4.5 3.5h2.5v9H4.5zM9 3.5h2.5v9H9z"/></svg>'

function Span(span)
  if not span.classes:includes("yt-play") then return nil end
  if not quarto.doc.is_format("html") then return {} end
  local id = span.attributes.yt
  if not id then return nil end
  used = true
  local title = span.attributes.title or "song"
  return pandoc.RawInline("html", string.format(
    '<button type="button" class="yt-play" data-yt="%s" data-start="%s" data-title="%s" aria-label="Play %s" title="Play %s">%s%s</button>',
    esc(id), esc(span.attributes.start or "0"), esc(title), esc(title), esc(title), ICON_PLAY, ICON_PAUSE))
end

function Pandoc(doc)
  if not used then return nil end
  local dir = PANDOC_SCRIPT_FILE:match("(.*[/\\])") or ""
  local f = assert(io.open(dir .. "yt-play.js", "r"))
  local js = f:read("a")
  f:close()
  doc.blocks:insert(pandoc.RawBlock("html", "<script>\n" .. js .. "</script>"))
  return doc
end
