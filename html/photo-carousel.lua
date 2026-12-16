-- photo-carousel.lua
--
-- Two or more images written on consecutive lines (no blank line between them)
-- become a Bootstrap carousel, with each image's caption shown beneath it:
--
--   ![Caption one](a.jpg)
--   ![Caption two](b.jpg)
--
-- An image on its own paragraph is left alone and renders as a normal figure.

local count = 0

local function esc(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function caption_html(inlines)
  local html = pandoc.write(pandoc.Pandoc({ pandoc.Plain(inlines) }), "html")
  return (html:gsub("%s+$", ""))
end

local function images_only(para)
  local imgs = pandoc.List()
  for _, el in ipairs(para.content) do
    if el.t == "Image" then
      imgs:insert(el)
    elseif el.t ~= "Space" and el.t ~= "SoftBreak" and el.t ~= "LineBreak" then
      return nil
    end
  end
  return #imgs >= 2 and imgs or nil
end

function Para(para)
  if not quarto.doc.is_format("html") then return nil end
  local imgs = images_only(para)
  if not imgs then return nil end

  count = count + 1
  local id = "photo-carousel-" .. count
  local n = #imgs
  local out = {}
  local function add(s) out[#out + 1] = s end

  add(string.format(
    '<div id="%s" class="carousel slide photo-carousel" data-bs-interval="false" data-bs-touch="true" data-bs-keyboard="true" role="region" aria-roledescription="carousel" aria-label="Photo carousel">',
    id))
  add('<div class="carousel-inner">')
  for i, img in ipairs(imgs) do
    local alt = esc(pandoc.utils.stringify(img.caption))
    add(string.format('<div class="carousel-item%s" aria-roledescription="slide" aria-label="%d of %d">',
      i == 1 and " active" or "", i, n))
    add(string.format('<div class="pc-frame"><img src="%s" alt="%s"></div>', esc(img.src), alt))
    add(string.format('<div class="pc-caption"><span class="pc-count">%d / %d</span>%s</div>',
      i, n, caption_html(img.caption)))
    add('</div>')
  end
  add('</div>')
  add(string.format(
    '<button class="carousel-control-prev" type="button" data-bs-target="#%s" data-bs-slide="prev">' ..
    '<span class="carousel-control-prev-icon" aria-hidden="true"></span><span class="visually-hidden">Previous photo</span></button>', id))
  add(string.format(
    '<button class="carousel-control-next" type="button" data-bs-target="#%s" data-bs-slide="next">' ..
    '<span class="carousel-control-next-icon" aria-hidden="true"></span><span class="visually-hidden">Next photo</span></button>', id))
  add('</div>')

  return pandoc.RawBlock("html", table.concat(out, "\n"))
end
