
--   ██████                        ██████
--   ██████                        ██████
--   ██████                        ██████
--         ██████            ██████
--         ██████            ██████        fixwery
--         ██████            ██████          and
--         ██████████████████         'good coding skills'
--         ██████████████████        (yall know what it means)
--         ██████████████████

-- FixText
-- Just a regular localchat for a figura avatar but made for a deafult perms
--
-- Installation:
--   1. Place this file in your Figura avatar folder.
--   2. Require it from your main script if needed: `require("local")`
--   3. Adjust the CFG table below to fit your avatar.
--
-- Usage:
--   - Messages you send in chat are shown as bubbles automatically (see hookChat).
--   - Use /bubble <text> to show a bubble without sending chat (configurable).
--   - Prefix a message with "~" to show a silent bubble (configurable).
--
-- API:
--   ChatBubble.say(text, opts)          -- Show a bubble manually
--   ChatBubble.clear()                  -- Remove all bubbles
--   ChatBubble.setSilent(true/false)    -- Toggle silent mode
--   ChatBubble.setIcon(name|false)      -- Set/disable icon texture
--   ChatBubble.setSpeakIcon(name|false) -- Set/disable speaking icon texture

local CFG = {
  hookChat     = true,
  syncPing     = true,
  maxBubbles   = 2,
  maxWords     = 40,
  maxChars     = 200,
  -- Per-tier limits (clamped by viewer permissions)
  -- merge: word count above which a message collapses into one billboard
  tierLimits   = {
    [1] = { chars = 48,  words = 10, bubbles = 1, merge = 4  }, -- DEFAULT / LOW
    [2] = { chars = 96,  words = 20, bubbles = 3, merge = 8  }, -- NORMAL
    [3] = { chars = 160, words = 32, bubbles = 3, merge = 14 }, -- HIGH / MAX
  },
  maxWidth     = 110,
  lineHeight   = 9,      -- Keep at 9 for vanilla font alignment
  padding      = { x = 6, y = 4 },
  scale        = 0.45,
  offset       = vec(0, 2.45, 0),
  stackGap     = 0.08,
  cullDistance = 48,
  fullBright   = true,
  hideInFirstPerson = true, -- hide your own bubbles while in first person

  silent = {
    prefix       = "~",
    command      = "/bubble",
    alwaysSilent = false,
    toggleKey    = "key.keyboard.right.alt",
    notify       = true,
  },

  lookAtCamera = true,
  faceOffset   = 180,
  mirrorX      = true,
  fullBillboard= true,
  pitchSign    = 1,
  layerGap     = 0.02,

  background = { enabled = false, color = vec(0, 0, 0, 0.35) },

  text = {
    bold = false, italic = true, underlined = false,
    strikethrough = false, obfuscated = false,
    font = nil, shadow = false,
    outline = true, outlineColor = "#2d2b2d",
  },

  -- Per-word spawn animation
  appear = {
    speed = 16, wobble = 34, wobble2 = 61, burst = 100,
    stretch = 2.2, overshoot = 1.1, bounce = 2.5,
    settle = 0.5,
    rise = 2.5,        -- Initial upward offset (0 = off)
    riseSpeed = 14,
    fadeIn = 0.12,     -- Word fade-in duration in seconds (0 = off)
    punct = { ["!"] = 0.8, ["?"] = 0.4 },  -- Extra spawn energy by punctuation
  },
  -- Bubble intro animation
  intro = { enabled = true, time = 0.32, from = 0.15, overshoot = 1.6 },
  idle = {
    amplitude = 1.4, speed = 2.4,        -- vertical bob
    -- Side-to-side sway
    sway = {
      enabled = true,
      x    = 2.5,    -- Horizontal drift
      roll = 4,      -- Roll angle (degrees)
      yaw  = 6,      -- Yaw angle (degrees)
      speed = 1.5,   -- Sway speed (radians/sec)
      typingGain = 0.35,  -- Sway strength while typing (1 = full)
    },
  },
  -- Per-word idle motion (newest message only; older messages ease to rest).
  -- Merged billboards float as a single block.
  textIdle = { enabled = true, x = 0.45, y = 0.65, rot = 3.0, speed = 1.7, blockScale = 0.6 },
  fade = { time = 0.6, squash = 0.88, widen = 0.38, wobble = 0.09, opacity = true },
  hold = { base = 3.4, perChar = 0.045 },

  -- Merge animation for long messages

  merge = { time = 0.45, punch = 0.05, flashTime = 0.18, flashPunch = 0.15 },

  perf = {
    auto = true, forceTier = 0, budgetUse = 0.65, skipUpdates = true,
    -- Merged/long messages use "lite" mode to reduce render cost:
    -- disables gradient wave, per-word drift, text outline, and word-zoom kicks.
    -- Icon outline/shadow are baked into the texture.

    -- Per tier: { LOW, NORMAL, HIGH }
    liteWords    = { 4, 8, 14 },
    liteCharFrac = 0.8,  -- ...or when the text fills this share of the tier cap
    -- Prevent long messages from stacking

    longSolo     = true,
  },

  typing = {
    wordDelay = 0.10,    -- Seconds between words
    perChar   = 0.012,   -- Extra delay per character
    pauses = {
      [","] = 0.14, ["."] = 0.30, ["!"] = 0.30, ["?"] = 0.30,
      [";"] = 0.20, [":"] = 0.20, ["-"] = 0.10, ["…"] = 0.35,
    },
  },

  textColor = "#ffffff",
  -- Gradient across message words
  gradient = {
    enabled = true, colors = { "#ffffff", "#a8d8ff" },
    steps = 32,           -- Palette resolution
    wave = {
      enabled = true,
      speed = 0.2,        -- Wave cycles per second
      length = 0.8,       -- Wave cycles across the message
      latestOnly = true,  -- Animate only the newest message
      fps = { 8, 12, 20 },        -- Max updates per second per word
      perTick = { 4, 8, 16 },     -- Words recolored per tick
      budgetUse = 0.4,            -- Tick instruction budget share
      maxDistance = 24,           -- Disable wave updates beyond this distance
    },
  },

  -- Per-word style overrides (key is lowercase word without punctuation).
  -- Supported fields: color, rainbow, scale, shake, wave, bold, italic,
  -- underlined, strikethrough, obfuscated, font.
  -- Example:
  -- words = {
  --   hello = { color = "#ff3b3b", shake = 0.8 },
  --   wow   = { rainbow = true, wave = 1.2 },
  -- },
  words = {},

  sound = {
    enabled = true,
    mode    = "random",   -- "single" | "alternate" | "random" | "all"
    everyN  = 1,          -- Play every Nth word
    volume  = 0.4,
    voices = {
      { id = "minecraft:block.note_block.hat",  pitch = { 1.3, 1.7 } },
      { id = "minecraft:block.note_block.bell", pitch = { 1.6, 2.0 } },
      { id = "minecraft:entity.item.pickup",    pitch = { 1.1, 1.5 } },
    },
  },

  image = {
    enabled = false,
    texture = false,           -- Avatar texture name, or false to disable
    speakTexture = false,      -- Texture while typing; "" for built-in, false to disable
    size = 10, width = nil, height = nil,
    brightness = 1.0,
    renderType = "EMISSIVE",
    pos = "left", spacing = 5,
    animate = true, delay = 0,

    -- Outline/shadow are baked into the icon texture for performance.

    outline = { enabled = true, color = "#2d2b2d", thickness = 1.0, sides = 8,
                opacity = 1 },

    shadow  = { enabled = false, color = "#000000", opacity = 0.45,
                offset = { 1.0, -1.0 } },

    -- Icon bounce when a word appears
    wordZoom = { enabled = true, kick = 5.5, stiffness = 260, damping = 13,
                 hop = 6, jelly = 0.5 },
    -- Subtle breathing while speaking icon is active
    talk = { enabled = true, amount = 0.035, speed = 15 },
  },

  follow = {
    enabled = false,
    -- Return the model part the bubble should follow (adjust to your avatar).
    part    = function() return models.model.root.Head end,
    offset  = vec(0, 0.7, 0),
    speed   = 8,
  },
}

------------------------------------------------------------------
-- INTERNALS
------------------------------------------------------------------
ChatBubble = { config = CFG, silentMode = CFG.silent.alwaysSilent }

local floor, ceil, sin, cos, exp, max, min = math.floor, math.ceil, math.sin, math.cos, math.exp, math.max, math.min
local abs, pi = math.abs, math.pi
local TAU = pi * 2
local CHAR = "[%z\1-\127\194-\244][\128-\191]*"
local EMPTY = {}
local function hexVec(h) return vectors.hexToRGB(h) end

local root     = models:newPart("ChatBubbleRoot", "World")
local pixel    = textures:newTexture("chatbubble_px", 1, 1):setPixel(0, 0, vec(1, 1, 1, 1)):update()
local bubbles  = {}
local anchor   = nil
local lastTime = client.getSystemTime() / 1000
local idCounter, voiceIdx = 0, 0
local IS_HOST = false
do local ok, h = pcall(function() return host:isHost() end); IS_HOST = ok and h == true end

-- permission tier ------------------------------------------------
local TIER = 1
local maxRender, maxCx = 0, 0
pcall(function() maxRender = avatar:getMaxRenderCount() or 0 end)
pcall(function() maxCx = avatar:getMaxComplexity() or 0 end)
if maxRender <= 0 then
  local ok, lvl = pcall(function() return avatar:getPermissionLevel() end)
  if ok and lvl then
    lvl = tostring(lvl):upper()
    if lvl:find("MAX") or lvl:find("HIGH") then maxRender = 32768
    elseif lvl:find("NORMAL") or lvl:find("MEDIUM") then maxRender = 8192 end
  end
end
if CFG.perf.auto then
  if maxRender >= 32768 then TIER = 3 elseif maxRender >= 8192 then TIER = 2 else TIER = 1 end
else
  TIER = CFG.perf.forceTier or 1
end
TIER = max(1, min(3, TIER))

local HAS_INSTR = pcall(function() return avatar:getCurrentInstructions() end)
local TICK_LIMIT = 0
pcall(function() TICK_LIMIT = avatar:getMaxTickCount() or 0 end)
local function tickOver(frac)
  return HAS_INSTR and TICK_LIMIT > 0 and avatar:getCurrentInstructions() > TICK_LIMIT * frac
end
local renderBudget = maxRender > 0 and maxRender * CFG.perf.budgetUse or math.huge
local function hot() return HAS_INSTR and avatar:getCurrentInstructions() > renderBudget end

local HAS_FIRSTPERSON = pcall(function() return renderer:isFirstPerson() end)

local function clamp01(v) return v < 0 and 0 or (v > 1 and 1 or v) end
local function X(lx) return CFG.mirrorX and -lx or lx end

-- utf8 helpers ---------------------------------------------------
local function utf8len(s) return (select(2, s:gsub("[^\128-\191]", ""))) end
-- cap to n BYTES without cutting a multibyte character
local function utf8cap(s, n)
  if #s <= n then return s end
  local i = n
  while i > 0 do
    local c = s:byte(i + 1)
    if c and c >= 128 and c < 192 then i = i - 1 else break end
  end
  return s:sub(1, i)
end

local function budgetCharCap(bubbleCap)
  local n = max(bubbleCap, 1)
  if maxCx > 0 then return floor(maxCx * 0.45 / 2 / n) end
  if maxRender > 0 then return floor(maxRender * 0.03 / n) end
  return math.huge
end

------------------------------------------------------------------
-- TEXTURES / ICONS
------------------------------------------------------------------
local builtins, iconCache, iconOverride, speakOverride = {}, {}, nil, nil
local brightCache, brightIdx = {}, 0

local function findTexture(name)
  if type(name) ~= "string" or name == "" then return nil end
  local ok, t = pcall(function() return textures:get(name) end)
  if ok and t then return t end
  ok, t = pcall(function() return textures[name] end)
  if ok and t then return t end
  -- tolerant lookup (case / ".png" / "model.Name"), done once per name
  local want = name:lower():gsub("%.png$", "")
  local ok2, list = pcall(function() return textures:getTextures() end)
  if ok2 and list then
    for _, tx in pairs(list) do
      local okn, n = pcall(function() return tx:getName() end)
      if okn and type(n) == "string" then
        n = n:lower():gsub("%.png$", "")
        if n == want or n:sub(-#want - 1) == "." .. want then return tx end
      end
    end
  end
  return nil
end

local function rect(t, x, y, w, h, col)
  local ok = pcall(function() t:fill(x, y, w, h, col) end)
  if not ok then
    for yy = y, y + h - 1 do for xx = x, x + w - 1 do t:setPixel(xx, yy, col) end end
  end
end

-- built-in 16x16 icon, drawn with a few fill() calls (cheap)
local function builtInIcon(speaking)
  local key = speaking and "speak" or "idle"
  if builtins[key] then return builtins[key] end
  local name = speaking and "chatbubble_auto_speak_icon" or "chatbubble_auto_icon"
  local ok, tex = pcall(function()
    local t = textures:get(name)
    if t then return t end
    t = textures:newTexture(name, 16, 16)
    local white, dark = vec(1, 1, 1, 1), vec(0.18, 0.17, 0.18, 1)
    rect(t, 1, 1, 14, 11, white)
    for k = 0, 3 do rect(t, 3 + k, 9 + k, 6 - 2 * k, 1, white) end
    if speaking then
      rect(t, 6, 3, 4, 7, dark); rect(t, 5, 4, 6, 5, dark)
    else
      rect(t, 5, 6, 1, 1, dark); rect(t, 8, 6, 1, 1, dark); rect(t, 11, 6, 1, 1, dark)
    end
    t:update()
    return t
  end)
  if ok then builtins[key] = tex end
  return builtins[key]
end

-- Brighten a custom icon texture once and cache it.

local function brightIconTexture(tex, factor)
  if not tex or not factor or factor <= 1 then return tex end
  local okName, name = pcall(function() return tex:getName() end)
  if not okName or type(name) ~= "string" or name == "" then name = "tex" end
  local okDim, d = pcall(function() return tex:getDimensions() end)
  if not okDim or not d then return tex end
  local w, h = tonumber(d.x) or 0, tonumber(d.y) or 0
  if w <= 0 or h <= 0 then return tex end

  local ck = name .. "|" .. w .. "x" .. h .. "|" .. tostring(factor)
  if brightCache[ck] then return brightCache[ck] end

  local ok, out = pcall(function()
    brightIdx = brightIdx + 1
    local t = textures:copy("chatbubble_bright_" .. brightIdx, tex)
    t:applyFunc(0, 0, w, h, function(c)
      return vec(min(1, c.x * factor), min(1, c.y * factor), min(1, c.z * factor), c.w)
    end):update()
    return t
  end)
  if ok and out then brightCache[ck] = out; return out end
  return tex
end

-- Bake icon outline and shadow into a single texture.
-- Baking is spread across ticks to avoid spikes on low permissions.
local decoCache, decoJobs, decoIdx = {}, {}, 0
local DECO_PX = ({ 12, 64, 256 })[TIER] or 12     -- canvas pixels baked per tick

local function decoSig()
  local I = CFG.image
  local O, Sh = I.outline, I.shadow
  local t = {}
  if Sh and Sh.enabled then
    local off = Sh.offset or EMPTY
    t[#t + 1] = "s" .. tostring(Sh.color) .. tostring(Sh.opacity) .. tostring(off[1]) .. tostring(off[2])
  end
  if O and O.enabled then
    t[#t + 1] = "o" .. tostring(O.color) .. tostring(O.thickness) .. tostring(O.sides) .. tostring(O.opacity)
  end
  return table.concat(t, ";")
end

-- kx / ky = bubble units per texture pixel
local function decoParams(kx, ky)
  local I = CFG.image
  local O, Sh = I.outline, I.shadow
  local useO, useS = O and O.enabled, Sh and Sh.enabled
  if not useO and not useS then return nil end
  local p = { useO = useO and true or false, useS = useS and true or false }
  local pl, pr, pt, pb = 0, 0, 0, 0
  if p.useS then
    local off = Sh.offset or { 1, -1 }
    p.sx = floor((off[1] or 1) / kx + 0.5)
    p.sy = floor(-(off[2] or -1) / ky + 0.5)       -- screen pixels, + = down
    if p.sx == 0 and p.sy == 0 then p.sx, p.sy = 1, 1 end
    p.sc, p.sa = hexVec(Sh.color or "#000000"), Sh.opacity or 0.5
    pl, pr = max(0, -p.sx), max(0, p.sx)
    pt, pb = max(0, -p.sy), max(0, p.sy)
  end
  if p.useO then
    local th = O.thickness or 1
    local rx, ry = max(1, floor(th / kx + 0.5)), max(1, floor(th / ky + 0.5))
    local sides = max(4, floor(O.sides or 8))
    if TIER == 1 then sides = 4 end
    local ring = {}
    for i = 0, sides - 1 do
      local a = i * TAU / sides
      ring[#ring + 1] = { floor(cos(a) * rx + 0.5), floor(sin(a) * ry + 0.5) }
    end
    p.ring = ring
    p.oc, p.oa = hexVec(O.color or "#2d2b2d"), O.opacity or 1
    pl, pr, pt, pb = max(pl, rx), max(pr, rx), max(pt, ry), max(pb, ry)
  end
  p.pl, p.pr, p.pt, p.pb = pl, pr, pt, pb
  return p
end

local function sample(d, x, y)
  if x < 0 or y < 0 or x >= d.tw or y >= d.th then return nil end
  local k = y * d.tw + x
  local c = d.mem[k]
  if c == nil then c = d.src:getPixel(x, y) or false; d.mem[k] = c end
  return c or nil
end

local function over(tr, tg, tb, ta, br, bg, bb, ba)
  local k = ba * (1 - ta)
  local oa = ta + k
  if oa <= 0 then return 0, 0, 0, 0 end
  return (tr * ta + br * k) / oa, (tg * ta + bg * k) / oa, (tb * ta + bb * k) / oa, oa
end

-- final pixel = icon over outline over shadow
local function bakePixel(d, cx, cy)
  local p = d.p
  local x, y = cx - p.pl, cy - p.pt
  local c = sample(d, x, y)
  local ia = c and c.w or 0
  if ia >= 0.999 then d.out:setPixel(cx, cy, c); return end
  local r, g, b, a = 0, 0, 0, 0
  if p.useS then
    local sp = sample(d, x - p.sx, y - p.sy)
    if sp and sp.w > 0 then r, g, b, a = p.sc.x, p.sc.y, p.sc.z, sp.w * p.sa end
  end
  if p.useO then
    local m, ring = 0, p.ring
    for i = 1, #ring do
      local o = ring[i]
      local sp = sample(d, x + o[1], y + o[2])
      if sp and sp.w > m then m = sp.w end
    end
    if m > 0 then r, g, b, a = over(p.oc.x, p.oc.y, p.oc.z, m * p.oa, r, g, b, a) end
  end
  if ia > 0 then r, g, b, a = over(c.x, c.y, c.z, ia, r, g, b, a) end
  -- Initialize every pixel to avoid artifacts on some renderers.

  d.out:setPixel(cx, cy, vec(r, g, b, a))
end

local function decoFor(tex, tw, th, kx, ky)
  local p = decoParams(kx, ky)
  if not p then return nil end
  local okN, name = pcall(function() return tex:getName() end)
  local key = table.concat({ okN and tostring(name) or "tex", tw, th, kx, ky, decoSig(), TIER }, "|")
  local d = decoCache[key]
  if d then return d end
  d = { p = p, src = tex, tw = tw, th = th, W = tw + p.pl + p.pr, H = th + p.pt + p.pb,
        n = 0, mem = {}, ready = false, failed = false }
  local ok, out = pcall(function()
    decoIdx = decoIdx + 1
    return textures:newTexture("chatbubble_deco_" .. decoIdx, d.W, d.H)
  end)
  if ok and out then d.out = out; decoJobs[#decoJobs + 1] = d else d.failed = true end
  decoCache[key] = d
  return d
end

events.TICK:register(function()
  local d = decoJobs[1]
  if not d or tickOver(0.35) then return end
  local W, total = d.W, d.W * d.H
  local ok = pcall(function()
    local n = 0
    while d.n < total and n < DECO_PX do
      if n > 0 and n % 4 == 0 and tickOver(0.35) then break end
      local i = d.n
      bakePixel(d, i % W, floor(i / W))
      d.n, n = i + 1, n + 1
    end
    if d.n >= total then d.out:update(); d.ready = true; d.mem = nil end
  end)
  if not ok then d.failed = true end
  if d.ready or d.failed then table.remove(decoJobs, 1) end
end)

local function resolveIcon(name, sizeOpt, widthOpt, heightOpt, speaking)
  local ck = table.concat({ tostring(name), tostring(speaking), tostring(sizeOpt),
                            tostring(widthOpt), tostring(heightOpt), tostring(CFG.image.brightness),
                            decoSig() }, "|")
  if iconCache[ck] then return iconCache[ck] end
  local custom = findTexture(name)
  local tex = custom or builtInIcon(speaking)
  if not tex then return nil end
  if custom then tex = brightIconTexture(tex, CFG.image.brightness) end
  local tw, th = 16, 16
  local ok, d = pcall(function() return tex:getDimensions() end)
  if ok and d then
    local w, h = tonumber(d.x), tonumber(d.y)
    if w and h and w > 0 and h > 0 then tw, th = w, h end
  end
  local iw, ih = tw, th
  local s = tonumber(sizeOpt)
  if s and s > 0 then
    local k = s / max(tw, th); iw, ih = tw * k, th * k
  else
    local w, h = tonumber(widthOpt), tonumber(heightOpt)
    if w and w > 0 then iw, ih = w, w * th / tw
    elseif h and h > 0 then iw, ih = h * tw / th, h end
  end
  -- sw/sh = size of the drawn sprite, pl/pt = padding left/top (baked decor)
  local r = { tex = tex, tw = tw, th = th, w = iw, h = ih, sw = iw, sh = ih, pl = 0, pt = 0 }
  local kx, ky = iw / tw, ih / th
  local dc = decoFor(tex, tw, th, kx, ky)
  if dc then
    if dc.ready then
      r = { tex = dc.out, tw = dc.W, th = dc.H, w = iw, h = ih,
            sw = dc.W * kx, sh = dc.H * ky, pl = dc.p.pl * kx, pt = dc.p.pt * ky }
    elseif not dc.failed then
      return r   -- still baking: plain icon for now (not cached, retried next time)
    end
  end
  iconCache[ck] = r
  return r
end

-- Pre-bake configured icons
do
  local I = CFG.image
  if I.enabled then
    pcall(resolveIcon, I.texture, I.size, I.width, I.height)
    local sn = I.speakTexture
    if sn ~= nil and sn ~= false then
      pcall(resolveIcon, type(sn) == "string" and sn or "", I.size, I.width, I.height, true)
    end
  end
end

------------------------------------------------------------------
-- COLOURS / STYLE
------------------------------------------------------------------
local gradVecs = {}
for i, c in ipairs(CFG.gradient.colors) do gradVecs[i] = hexVec(c) end
local baseColor = hexVec(CFG.textColor)

local function gradientHex(t)
  local n = #gradVecs
  local col
  if n == 1 then col = gradVecs[1]
  else
    local s = clamp01(t) * (n - 1)
    local i = min(floor(s), n - 2)
    col = gradVecs[i + 1] + (gradVecs[i + 2] - gradVecs[i + 1]) * (s - i)
  end
  return "#" .. vectors.rgbToHex(col)
end

-- Gradient lookup tables
-- Precompute per-word gradient data; wave updates use integer lookups.

local WV = CFG.gradient.wave
local GSTEPS = max(2, floor(CFG.gradient.steps or 32))
local PSTEPS = 96                        -- wave phase resolution
local gradLUT = {}
for i = 0, GSTEPS do gradLUT[i] = gradientHex(i / GSTEPS) end
local palIdx = {}                        -- phase step -> palette index
for k = 0, PSTEPS - 1 do
  palIdx[k] = floor(clamp01(0.5 + 0.5 * sin(TAU * k / PSTEPS)) * GSTEPS + 0.5)
end
local function tierValue(v, fallback)
  if type(v) == "table" then return v[TIER] or v[#v] or fallback end
  return v or fallback
end
local GFPS    = tierValue(WV.fps, 12)
local GBUDGET = tierValue(WV.perTick, 8)   -- WORDS recoloured per tick
local GINT    = 1 / max(GFPS, 1)
local GMAXD2  = (WV.maxDistance or 24) ^ 2
local gStep   = 0 -- integer wave phase, refreshed every frame and every tick

local JESC = { ['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }
local function jsonStr(str) return (str:gsub('[%c"\\]', function(c) return JESC[c] or "" end)) end
local STYLE_KEYS = { "bold", "italic", "underlined", "strikethrough", "obfuscated" }

-- Precompute static word data
local function prepWord(w)
  if w.esc then return end
  local N1 = max(w.N - 1, 1)
  local pp = (w.g0 + (w.len - 1) * 0.5) / N1          -- word centre, 0..1
  w.off  = floor(pp * WV.length * PSTEPS + 0.5)
  w.sidx = floor(clamp01(pp) * GSTEPS + 0.5)
  w.esc  = jsonStr(w.raw)
  local st, t = w.st, {}
  for _, key in ipairs(STYLE_KEYS) do
    if st[key] ~= nil then t[#t + 1] = ',"' .. key .. '":' .. tostring(st[key]) end
  end
  if st.font then t[#t + 1] = ',"font":"' .. jsonStr(tostring(st.font)) .. '"' end
  w.sty = table.concat(t)
end

-- Palette index for current wave step
local function wordIdx(w)
  if WV.enabled then return palIdx[(w.off - gStep) % PSTEPS] end
  return w.sidx
end

local function wordPiece(w, idx)
  return '{"text":"' .. w.esc .. '","color":"' .. gradLUT[idx] .. '"' .. w.sty .. "}"
end

local function gradWordJson(w)
  prepWord(w)
  local idx = wordIdx(w)
  w.cidx = idx
  return wordPiece(w, idx)
end

local function pick(a, b, c)
  if a ~= nil then return a end
  if b ~= nil then return b end
  return c
end

local function styled(text, color, st)
  return {
    text = text, color = color,
    bold = st.bold, italic = st.italic, underlined = st.underlined,
    strikethrough = st.strikethrough, obfuscated = st.obfuscated, font = st.font,
  }
end

-- JSON for one word (rainbow = one color per character)
local function wordJson(w, white)
  if white then return styled(w.raw, "#ffffff", w.st) end
  if w.rainbow then
    local arr, i = { "" }, 0
    for c in w.raw:gmatch(CHAR) do
      i = i + 1
      arr[#arr + 1] = styled(c, "#" .. vectors.rgbToHex(vectors.hsvToRGB((i * 0.13) % 1, 0.85, 1)), w.st)
    end
    return arr
  end
  return styled(w.raw, w.color, w.st)
end

-- JSON for the full message (merged billboard)
local function mergedJson(b, white)
  local parts, n = { '""' }, 1
  for li, line in ipairs(b.lines) do
    for k, w in ipairs(line.words) do
      local prefix = (k == 1 and li > 1) and "\\n" or (k > 1 and " " or "")
      if prefix ~= "" then n = n + 1; parts[n] = '{"text":"' .. prefix .. '"}' end
      if w.grad and not white then
        prepWord(w)
        local idx = wordIdx(w)
        w.cidx = idx
        n = n + 1; parts[n] = wordPiece(w, idx)
      else
        local js
        if white then js = toJson(wordJson(w, true))
        else
          js = w.sj
          if not js then js = toJson(wordJson(w, false)); w.sj = js end
        end
        n = n + 1; parts[n] = js
      end
    end
  end
  return "[" .. table.concat(parts, ",") .. "]"
end

-- Easing helpers
local function easeInOutCubic(t)
  return t < 0.5 and 4 * t * t * t or 1 - ((-2 * t + 2) ^ 3) * 0.5
end
local function easeOutBack(t, amount)
  local c1 = 1.70158 * (amount or 1)
  local c3, u = c1 + 1, t - 1
  return 1 + c3 * u * u * u + c1 * u * u
end

-- Spawn wobble helper
local A = CFG.appear
local settle = max(A.settle, 0.05)
local function pop(ct, energy)
  local back = easeOutBack(clamp01(ct / settle), A.overshoot)
  local decay = exp(-A.speed * ct)
  local burst = exp(-A.burst * ct)
  local wob = 0.6 * cos(A.wobble * ct) + 0.4 * cos(A.wobble2 * ct)
  local k = A.stretch * energy * decay
  local csx = back + k * (wob + 0.5 * burst * sin(A.wobble * ct))
  local csy = back + k * (0.9 * cos(A.wobble * ct - 1.9) + 0.7 * burst)
  return max(0.08, csx), max(0.08, csy), A.bounce * decay * sin(A.wobble2 * ct)
end

-- Sound
local function validPos(pos)
  if pos == nil then return false end
  local ok, x, y, z = pcall(function() return pos.x, pos.y, pos.z end)
  if not ok or type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then return false end
  return x == x and y == y and z == z
end

local function playVoice(x, y, z)
  local S = CFG.sound
  if not S.enabled or #S.voices == 0 then return end
  local pos = vec(x, y, z)
  if not validPos(pos) then return end
  local list
  if S.mode == "single" then list = { S.voices[1] }
  elseif S.mode == "all" then list = S.voices
  elseif S.mode == "random" then list = { S.voices[math.random(#S.voices)] }
  else voiceIdx = voiceIdx % #S.voices + 1; list = { S.voices[voiceIdx] } end
  for _, v in ipairs(list) do
    local p = v.pitch or { 1, 1 }
    pcall(sounds.playSound, sounds, v.id, pos, S.volume, p[1] + (p[2] - p[1]) * math.random())
  end
end

------------------------------------------------------------------
-- TASK BUILDERS
------------------------------------------------------------------
local function newText(b, name, lite)
  local T = CFG.text
  local tk = b.part:newText(name)
  tk:setShadow(T.shadow):setBackground(false):setAlignment("CENTER")
  -- Skip outline for merged/long billboards (expensive to render)
  if T.outline and not lite then tk:setOutline(true):setOutlineColor(hexVec(T.outlineColor)) end
  if CFG.fullBright then tk:setLight(15, 15) end
  return tk
end

local function newLayer(b, name, tex, ic, x, y, z, col, renderType)
  local sp = b.part:newSprite(name)
  sp:setTexture(tex, ic.tw, ic.th):setSize(ic.sw, ic.sh):setPos(x, y, z):setColor(col)
  local list = type(renderType) == "table" and renderType or { renderType or "EMISSIVE" }
  local okAny = false
  for _, rt in ipairs(list) do
    if pcall(function() sp:setRenderType(rt) end) then okAny = true; break end
  end
  if not okAny then pcall(function() sp:setRenderType("TRANSLUCENT") end) end
  sp:setLight(15, 15) -- always full light for the icon, regardless of fullBright
  sp:setVisible(false)
  return sp
end

-- An icon group is a single sprite (outline/shadow baked into texture).

local function newIconGroup(b, name, ic, left, top, z)
  local col = vec(1, 1, 1, 1)
  local sp = newLayer(b, name, ic.tex, ic, X(left - ic.pl), top + ic.pt, z, col, CFG.image.renderType)
  return { layers = { { sp = sp, col = col } }, ic = ic }
end

local TI = CFG.textIdle
local random = math.random
local function smooth(t) return t * t * (3 - 2 * t) end

-- Smooth random floating motion
local function seedIdle(t)
  t.p1, t.p2, t.p3, t.p4, t.p5 =
    random() * TAU, random() * TAU, random() * TAU, random() * TAU, random() * TAU
  t.f1, t.f2, t.f3 = 0.75 + 0.5 * random(), 0.75 + 0.5 * random(), 0.75 + 0.5 * random()
end

local function idleOffset(t, now, k)
  local sp = TI.speed
  local a, c = now * sp * t.f1, now * sp * t.f2
  local dx  = TI.x * (0.65 * sin(a + t.p1) + 0.35 * sin(a * 1.7 + t.p2))
  local dy  = TI.y * (0.65 * sin(c + t.p3) + 0.35 * sin(c * 1.3 + t.p4))
  local rot = TI.rot * sin(now * sp * 0.8 * t.f3 + t.p5)
  return dx * k, dy * k, rot * k
end

local function addWord(b, w, animate)
  local tk = newText(b, "w" .. w.i, b.lite)
  local js = w.grad and gradWordJson(w) or toJson(wordJson(w, false))
  w.gt = lastTime
  tk:setText(js):setPos(w.x, w.fy, b.textZ):setScale(w.scale, w.scale, 1)
  w.task, w.born = tk, b.age
  if animate then
    local csx, csy, oy = pop(0, w.energy)
    oy = oy - A.rise
    local sy = csy * w.scale
    tk:setPos(w.x, w.y - CFG.lineHeight * 0.5 * (1 - sy) + oy, b.textZ):setScale(csx * w.scale, sy, 1)
    if A.fadeIn > 0 then tk:setOpacity(0) end
  else
    w.opaque = true
  end
end

-- Animate a word during spawn
local function animateWord(b, w, now)
  local ct = b.age - w.born
  local csx, csy, oy = pop(ct, w.energy)
  if A.rise ~= 0 then oy = oy - A.rise * exp(-A.riseSpeed * ct) end
  local sy = csy * w.scale
  local dx, rot = 0, nil
  local ik = (TI.enabled and not b.idleDone) and (b.idleK * b.mk * min(1, ct / settle)) or 0
  if ik > 0.001 then
    local ox, oy2
    ox, oy2, rot = idleOffset(w, now, ik)
    dx, oy = ox, oy + oy2
  end
  w.task:setPos(w.x + dx, w.y - CFG.lineHeight * 0.5 * (1 - sy) + oy, b.textZ)
        :setScale(csx * w.scale, sy, 1)
  if rot then w.task:setRot(0, 0, rot); w.rotSet = true
  elseif w.rotSet then w.task:setRot(0, 0, 0); w.rotSet = false end
  if A.fadeIn > 0 and not w.opaque then
    if ct >= A.fadeIn then w.task:setOpacity(1); w.opaque = true
    else w.task:setOpacity(ct / A.fadeIn) end
  end
end

-- Idle animation for a settled word
local function idleWord(b, w, now, ik)
  local dx, dy, rot = idleOffset(w, now, ik)
  w.task:setPos(w.x + dx, w.fy + dy, b.textZ):setRot(0, 0, rot)
  w.rotSet = true
end

-- Reset bubble content to resting position
local function restBubble(b)
  if b.merged then
    if b.textTask then b.textTask:setPos(b.textX, b.textY, b.textZm):setRot(0, 0, 0) end
  else
    for k = 1, b.settled do
      local w = b.words[k]
      if w.task then w.task:setPos(w.x, w.fy, b.textZ):setRot(0, 0, 0); w.rotSet = false end
    end
  end
end

local function removeWordTasks(b)
  for _, w in ipairs(b.words) do
    if w.task then b.part:removeTask("w" .. w.i); w.task = nil end
  end
end

-- Instantly merge into a single billboard
local function mergeInstant(b)
  if b.merged then return end
  if b.textTask then
    b.textTask:setOpacity(1)
  else
    local tk = newText(b, "text", b.lite)
    tk:setText(mergedJson(b, false)):setPos(b.textX, b.textY, b.textZm):setScale(1, 1, 1)
    b.textTask = tk
  end
  removeWordTasks(b)
  b.merged, b.merging, b.mk, b.mk2, b.mergeU = true, false, 0, 0, 0
end

-- Begin merge: create hidden billboard over words
local function beginMerge(b)
  local tk = newText(b, "text", b.lite)
  tk:setText(mergedJson(b, false)):setPos(b.textX, b.textY, b.textZm):setScale(1, 1, 1):setOpacity(0)
  b.textTask = tk
  b.merging, b.mergeStart, b.mergeU = true, b.age, 0
end

-- Step merge: cross-fade words into billboard

local function stepMerge(b)
  local u = clamp01((b.age - b.mergeStart) / max(CFG.merge.time, 0.05))
  b.mergeU = u
  b.mk = 1 - smooth(clamp01(u / 0.6))
  b.textTask:setOpacity(smooth(clamp01((u - 0.2) / 0.8)))
  if u >= 1 then
    removeWordTasks(b)
    b.textTask:setOpacity(1)
    b.merged, b.merging, b.mk, b.mk2, b.mergeU = true, false, 0, 0, 0
    -- Brief flash on merge completion

    if (CFG.merge.flashTime or 0) > 0 then
      b.flashStart = b.age
      b.textTask:setText(mergedJson(b, true))
    end
  end
end

------------------------------------------------------------------
-- SPAWN
------------------------------------------------------------------
local function spawn(text, opts)
  opts = opts or {}

  local lim = CFG.tierLimits[TIER] or EMPTY
  local bubbleCap = min(lim.bubbles or CFG.maxBubbles, CFG.maxBubbles)
  local charCap = min(lim.chars or CFG.maxChars, CFG.maxChars, budgetCharCap(bubbleCap))
  local hotNow = hot()
  if hotNow then charCap = floor(charCap * 0.6) end
  charCap = max(charCap, 1)
  local wordCap = min(lim.words or CFG.maxWords, CFG.maxWords, max(1, floor(charCap / 3)))

  -- Split text into words
  local words, total = {}, 0
  for raw in text:gmatch("%S+") do
    if #words >= wordCap then break end
    local room = charCap - total - (#words > 0 and 1 or 0)
    if room <= 0 then break end
    if utf8len(raw) > room then raw = utf8cap(raw, room) end
    if raw == "" then break end
    local len = utf8len(raw)
    words[#words + 1] = { raw = raw, len = len }
    total = total + len + (#words > 1 and 1 or 0)
  end
  if #words == 0 then return end

  if #bubbles == 0 then lastTime = client.getSystemTime() / 1000 end
  idCounter = idCounter + 1
  local b = {
    id = idCounter, age = 0, stackY = 0, vis = false,
    fading = false, fadeStart = 0, fadeOpacity = 1,
    words = words, shown = 0, settled = 0, merged = false, sg = 0,
    pauses = {}, pauseIdx = 1, useSpeak = false, total = total, gcur = 1,
    idleK = 1, mk = 1, mk2 = 0, mergeU = 0, lite = false,
  }
  -- base = billboard transform, part = content (idle sway)
  b.base = root:newPart("b" .. b.id)
  b.base:setVisible(false) -- the update loop positions it first, then shows it
  b.part = b.base:newPart("c")

  -- Layout
  local LH = CFG.lineHeight
  local spaceW = client.getTextWidth(" ")
  local lines, line = {}, { w = 0, n = 0, words = {} }
  for i, w in ipairs(words) do
    w.i = i
    w.w = client.getTextWidth(w.raw)
    if line.n > 0 and line.w + spaceW + w.w > CFG.maxWidth then
      lines[#lines + 1] = line
      line = { w = 0, n = 0, words = {} }
    end
    w.line = #lines + 1
    w.off = line.n > 0 and (line.w + spaceW) or 0
    line.w = w.off + w.w
    line.n = line.n + 1
    line.words[line.n] = w
  end
  lines[#lines + 1] = line
  b.lines = lines
  local textW = 1
  for _, l in ipairs(lines) do textW = max(textW, l.w) end
  local textH = #lines * LH

  -- Per-word style/color
  local T, n = CFG.text, #words
  local letters = 0
  for _, w in ipairs(words) do w.g0 = letters; letters = letters + w.len end
  for _, w in ipairs(words) do w.N = letters end
  b.letters = letters
  for _, w in ipairs(words) do seedIdle(w) end
  seedIdle(b)
  for i, w in ipairs(words) do
    local key = (w.raw:lower():gsub("%p", ""))
    local fx = CFG.words[key] or EMPTY
    w.st = {
      bold = pick(fx.bold, opts.bold, T.bold), italic = pick(fx.italic, opts.italic, T.italic),
      underlined = pick(fx.underlined, opts.underlined, T.underlined),
      strikethrough = pick(fx.strikethrough, opts.strikethrough, T.strikethrough),
      obfuscated = pick(fx.obfuscated, opts.obfuscated, T.obfuscated),
      font = fx.font or opts.font or T.font,
    }
    local c = fx.color or opts.color
    w.grad = false
    if not c then
      if CFG.gradient.enabled then
        w.grad = not fx.rainbow  -- per-letter gradient (animated by the wave)
        c = gradientHex(n > 1 and (i - 1) / (n - 1) or 0) -- flat fallback
      else c = "#" .. vectors.rgbToHex(baseColor) end
    end
    w.color, w.rainbow = c, fx.rainbow
    w.scale = fx.scale or 1
    local lastCh = w.raw:match(CHAR .. "$") or ""
    w.energy = 1 + 0.5 * ((fx.shake or 0) + (fx.wave or 0)) + (A.punct and A.punct[lastCh] or 0)
  end

  -- Typing timeline
  local t, TY = 0, CFG.typing
  for _, w in ipairs(words) do
    w.t = t
    t = t + TY.wordDelay + TY.perChar * w.len
    local pz = TY.pauses[w.raw:match(CHAR .. "$") or ""]
    if pz and pz > 0 then b.pauses[#b.pauses + 1] = { t, t + pz }; t = t + pz end
  end
  b.typeEnd = t
  b.life = t + CFG.hold.base + CFG.hold.perChar * total
  b.long = n > (lim.merge or 6)
  if b.long then
    b.mergeAt = t + settle + 0.05
    b.life = max(b.life, b.mergeAt + CFG.merge.time + 0.5)
  end

  -- Use lite mode for long/heavy messages to stay within instruction budgets.

  local liteAt = (CFG.perf.liteWords and CFG.perf.liteWords[TIER]) or (lim.merge or 6)
  local liteChars = max(1, floor((lim.chars or CFG.maxChars) * (CFG.perf.liteCharFrac or 0.8)))
  b.lite = hotNow or b.long or n > liteAt or total >= liteChars
  if b.lite then
    for _, w in ipairs(words) do w.grad = false end
  end

  -- Icon
  local I = CFG.image
  local useImage = opts.image
  if useImage == nil then
    if iconOverride == false then useImage = false
    else useImage = I.enabled or iconOverride ~= nil end
  end
  local icon, speakIcon
  if useImage ~= false then
    local imgName = type(useImage) == "string" and useImage or (iconOverride or I.texture)
    if imgName ~= false then
      icon = resolveIcon(imgName, opts.imageSize or I.size, opts.imageWidth or I.width, opts.imageHeight or I.height)
    end
  end
  if icon then
    local sn = opts.imageSpeaking
    if sn == nil then sn = speakOverride end
    if sn == nil then sn = I.speakTexture end
    if sn ~= nil and sn ~= false then
      if type(sn) ~= "string" then sn = "" end
      speakIcon = resolveIcon(sn, opts.imageSize or I.size, opts.imageWidth or I.width,
                              opts.imageHeight or I.height, true)
    end
  end

  local ipos = opts.imagePos or I.pos
  local iw, ih = icon and icon.w or 0, icon and icon.h or 0
  local G, px, py = I.spacing, CFG.padding.x, CFG.padding.y
  local W, H, textCX, textTop, imgLeft, imgTop

  if icon and (ipos == "left" or ipos == "right") then
    W, H = textW + iw + G + px * 2, max(textH, ih) + py * 2
    textTop = H / 2 + textH / 2
    if ipos == "right" then
      textCX = -W / 2 + px + textW / 2;  imgLeft = W / 2 - px - iw
    else
      textCX = W / 2 - px - textW / 2;   imgLeft = -W / 2 + px
    end
    imgTop = H / 2 + ih / 2
  elseif icon then
    W, H = max(textW, iw) + px * 2, textH + ih + G + py * 2
    textCX, imgLeft = 0, -iw / 2
    if ipos == "top" then imgTop = H - py; textTop = H - py - ih - G
    else textTop = H - py; imgTop = H - py - textH - G end
  else
    W, H = textW + px * 2, textH + py * 2
    textCX, textTop = 0, H - py
  end
  b.W, b.H = W, H
  b.part:setPivot(0, H * 0.5, 0)   -- sway rotates around the bubble centre

  -- Text anchor is the center of the text block (CENTER alignment).

  local gap = CFG.layerGap
  b.textX, b.textY, b.textZ = X(textCX), textTop, -gap * 2
  b.textZm = b.textZ - gap * 0.25 -- merged billboard sits just in front of the words
  for _, w in ipairs(words) do
    w.x = X(textCX - lines[w.line].w / 2 + w.off + w.w / 2)
    w.y = textTop - (w.line - 1) * LH
    w.fy = w.y - LH * 0.5 * (1 - w.scale)
  end

  -- Background and icon
  if CFG.background.enabled then
    local bg = b.part:newSprite("bg")
    bg:setTexture(pixel, 1, 1):setSize(W, H):setColor(CFG.background.color)
      :setRenderType("TRANSLUCENT"):setPos(X(-W / 2), H, gap + 1)
    if CFG.fullBright then bg:setLight(15, 15) end
    b.bg, b.bgColor = bg, CFG.background.color
  end

  if icon then
    -- Use two sprites (idle/speaking) and toggle visibility.

    local ia = {
      left = imgLeft, top = imgTop, w = iw, h = ih, z = -gap,
      idle = newIconGroup(b, "img", icon, imgLeft, imgTop, -gap),
      revealed = false, live = false, born = 0,
      csx = 1, csy = 1, oy = 0,      -- current applied scale / hop
      zz = 0, zv = 0, talkG = 0,     -- word-zoom spring + talk gain
    }
    if speakIcon then
      ia.speak = newIconGroup(b, "imgSpeak", speakIcon, imgLeft, imgTop, -gap)
    end
    ia.active = ia.idle
    b.icon = ia
  end

  -- Bubble limit
  table.insert(bubbles, 1, b)
  -- Keep long/lite messages from stacking with others.

  if CFG.perf.longSolo ~= false then
    for i = #bubbles, 2, -1 do
      local o = bubbles[i]
      if b.lite or o.lite then
        o.base:remove()
        table.remove(bubbles, i)
      end
    end
  end
  if TIER == 1 then
    for i = #bubbles, bubbleCap + 1, -1 do
      bubbles[i].base:remove(); table.remove(bubbles, i)
    end
  else
    for i = bubbleCap + 1, #bubbles do
      local o = bubbles[i]
      if not o.fading then o.fading = true; o.fadeStart = o.age end
    end
  end
  return b
end

------------------------------------------------------------------
-- Public API
------------------------------------------------------------------
function pings.chatBubbleSay(text) spawn(text) end

function ChatBubble.say(text, opts)
  if not text or text == "" then return end
  if CFG.syncPing and IS_HOST and not opts then
    pcall(function() pings.chatBubbleSay(text) end)
  else
    spawn(text, opts)
  end
end

function ChatBubble.clear()
  for i = #bubbles, 1, -1 do bubbles[i].base:remove(); bubbles[i] = nil end
end

function ChatBubble.setIcon(name)
  if name == false then iconOverride = false
  elseif type(name) == "string" and name ~= "" then iconOverride = name
  else iconOverride = "" end
end

function ChatBubble.setSpeakIcon(name)
  if name == false then speakOverride = false
  elseif type(name) == "string" and name ~= "" then speakOverride = name
  else speakOverride = "" end
end

-- affect NEW bubbles. color = "#rrggbb"
function ChatBubble.setIconOutline(enabled, color, thickness)
  local O = CFG.image.outline
  O.enabled = enabled and true or false
  if color then O.color = color end
  if thickness then O.thickness = thickness end
end

function ChatBubble.setIconShadow(enabled, color, offX, offY, opacity)
  local S = CFG.image.shadow
  S.enabled = enabled and true or false
  if color then S.color = color end
  if offX or offY then S.offset = { offX or S.offset[1], offY or S.offset[2] } end
  if opacity then S.opacity = opacity end
end

function ChatBubble.setSilent(state)
  ChatBubble.silentMode = state and true or false
  if CFG.silent.notify and IS_HOST then
    pcall(function()
      host:setActionbar(ChatBubble.silentMode and "Chat bubbles: SILENT (not sent to chat)"
                                               or "Chat bubbles: normal chat")
    end)
  end
end

------------------------------------------------------------------
-- Chat hook
------------------------------------------------------------------
local function trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

if CFG.hookChat then
  events.CHAT_SEND_MESSAGE:register(function(msg)
    if not msg or msg == "" then return msg end
    local S = CFG.silent
    if S.command ~= "" and (msg == S.command or msg:sub(1, #S.command + 1) == S.command .. " ") then
      ChatBubble.say(trim(msg:sub(#S.command + 1)))
      return nil
    end
    if msg:sub(1, 1) == "/" then return msg end
    if S.prefix ~= "" and msg:sub(1, #S.prefix) == S.prefix then
      ChatBubble.say(trim(msg:sub(#S.prefix + 1)))
      return nil
    end
    if ChatBubble.silentMode then ChatBubble.say(msg); return nil end
    ChatBubble.say(msg)
    return msg
  end)
end

if CFG.silent.toggleKey ~= "" then
  pcall(function()
    local kb = keybinds:newKeybind("Toggle silent bubbles", CFG.silent.toggleKey)
    kb.press = function() ChatBubble.setSilent(not ChatBubble.silentMode); return true end
  end)
end

------------------------------------------------------------------
-- Update loop
------------------------------------------------------------------
local lastFrameMS = -1
local F = CFG.fade
local SW = CFG.idle.sway or { enabled = false }

-- Position/scale icon sprite around its visual center
local function applyIcon(ia, g, csx, csy, oy)
  ia.csx, ia.csy, ia.oy = csx, csy, oy
  local ic = g.ic
  local hx, hy = ia.w * (1 - csx) * 0.5, ia.h * (1 - csy) * 0.5
  g.layers[1].sp:setPos(X(ia.left + hx - ic.pl * csx), ia.top - hy + ic.pt * csy + oy, ia.z)
                 :setSize(ic.sw * csx, ic.sh * csy)
end

local function groupVisible(g, v)
  local L = g.layers
  for i = 1, #L do L[i].sp:setVisible(v) end
end

local function groupOpacity(g, op)
  local L = g.layers
  for i = 1, #L do
    local c = L[i].col
    L[i].sp:setColor(vec(c.x, c.y, c.z, (c.w or 1) * op))
  end
end

-- Switch fading icons to TRANSLUCENT so opacity works
local function groupRenderType(g, rt)
  local L = g.layers
  for i = 1, #L do pcall(function() L[i].sp:setRenderType(rt) end) end
end

-- Icon animation: entrance pop, word bounce spring, and speaking breath.

local function iconStep(b, ia, now, dt)
  local I = CFG.image
  local WZ, TK = I.wordZoom, I.talk
  local ct = b.age - ia.born
  local csx, csy, oy = 1, 1, 0
  local entering = ct < settle
  if entering then csx, csy, oy = pop(ct, 1) end

  local zz = 0
  if WZ.enabled then
    local v, z = ia.zv, ia.zz
    local n = max(1, min(6, ceil(dt / 0.016)))
    local h = dt / n
    for _ = 1, n do
      v = v + (-WZ.stiffness * z - WZ.damping * v) * h
      z = z + v * h
    end
    z = max(-0.6, min(1.2, z))
    ia.zv, ia.zz, zz = v, z, z
    csx = csx * (1 + zz * (1 - WZ.jelly))
    csy = csy * (1 + zz * (1 + WZ.jelly))
    oy = oy + zz * WZ.hop
  end

  if TK.enabled then
    local tg = ia.talkG + ((b.useSpeak and 1 or 0) - ia.talkG) * (1 - exp(-10 * dt))
    ia.talkG = tg
    if tg > 0.003 then
      local br = TK.amount * tg * sin(now * TK.speed)
      csx, csy = csx * (1 + br), csy * (1 + br)
    end
  end

  local talking = TK.enabled and b.useSpeak
  if not entering and not talking and abs(zz) < 0.002 and abs(ia.zv) < 0.03 and ia.talkG < 0.003 then
    ia.live, ia.zz, ia.zv, ia.talkG = false, 0, 0, 0
    applyIcon(ia, ia.active, 1, 1, 0)
    return
  end
  applyIcon(ia, ia.active, csx, csy, oy)
end

-- Gradient wave update (runs in TICK).

local function tickBusy()
  return tickOver(WV.budgetUse or 0.4)
end

local function updateGradient(b, now, budget)
  if b.lite or b.flashStart then return 0 end
  if b.merged then
    if not b.textTask or now - (b.gt or 0) < GINT * 2 then return 0 end
    local changed = false
    for _, w in ipairs(b.words) do
      if w.grad then
        prepWord(w)
        if wordIdx(w) ~= w.cidx then changed = true; break end
      end
    end
    if not changed then return 0 end
    -- only pay for the instruction query once something actually changed
    if tickBusy() then return 0 end
    b.gt = now
    b.textTask:setText(mergedJson(b, false))
    return #b.words
  end
  local ws, shown = b.words, b.shown
  if shown == 0 then return 0 end
  local used, tried = 0, 0
  while used < budget and tried < shown do
    tried = tried + 1
    local k = b.gcur
    if k > shown then k = 1 end
    b.gcur = k + 1
    local w = ws[k]
    if w.grad and w.task then
      prepWord(w)
      local idx = wordIdx(w)
      if idx ~= w.cidx and now - w.gt >= GINT then
        if tickBusy() then break end
        w.gt, w.cidx = now, idx
        w.task:setText(wordPiece(w, idx))
        used = used + 1
      end
    end
  end
  return used
end

local function setVis(b, v)
  if b.vis ~= v then b.vis = v; b.base:setVisible(v) end
end

local function update(delta)
  if #bubbles == 0 then return end

  local ms = client.getSystemTime()
  if ms == lastFrameMS then return end
  lastFrameMS = ms
  local now = ms / 1000
  local dt = min(now - lastTime, 0.1); lastTime = now
  gStep = floor(((now * WV.speed) % 1) * PSTEPS)

  if not player:isLoaded() then return end
  local pp = player:getPos(delta)
  local isHot = hot()  -- one instruction query per frame, not per bubble

  if CFG.follow.enabled then
    local ok, p = pcall(function() return CFG.follow.part():partToWorldMatrix():apply(0, 0, 0) end)
    local target = (ok and validPos(p)) and (p + CFG.follow.offset) or (pp + CFG.offset)
    anchor = anchor and (anchor + (target - anchor) * (1 - exp(-CFG.follow.speed * dt))) or target
  else
    anchor = pp + CFG.offset
  end

  local cam = client:getCameraPos()
  local ax, ay, az = anchor.x, anchor.y, anchor.z
  local hide = CFG.hideInFirstPerson and IS_HOST and HAS_FIRSTPERSON and renderer:isFirstPerson()
  local S = CFG.scale
  local I = CFG.image
  local stack = 0
  local i = 1

  while i <= #bubbles do
    local b = bubbles[i]
    b.age = b.age + dt

    if not b.fading and b.age > b.life then
      b.fading, b.fadeStart = true, b.age
      if b.merging or isHot then mergeInstant(b) end -- otherwise the words fade one by one
    end

    local sx, sy = 1, 1
    local removed = false
    if b.fading then
      local f = clamp01((b.age - b.fadeStart) / F.time)
      if f >= 1 then
        removed = true
      else
        local p = easeInOutCubic(f)
        sy = max(0.02, 1 - F.squash * p + F.wobble * sin(f * 22) * (1 - f))
        sx = 1 + F.widen * sin(math.pi * p)
        b.fadeOpacity = F.opacity and (1 - p) or 1
      end
    end

    if removed then
      b.base:remove(); table.remove(bubbles, i)
    else
      b.stackY = b.stackY + (stack - b.stackY) * (1 - exp(-10 * dt))
      local bx, by, bz = ax, ay + b.stackY, az
      local dx, dy, dz = cam.x - bx, cam.y - by, cam.z - bz
      local dist2 = dx * dx + dy * dy + dz * dz
      local quiet = CFG.perf.skipUpdates and dist2 > CFG.cullDistance * CFG.cullDistance
      stack = stack + b.H * S / 16 * sy + CFG.stackGap

      if hide or quiet then
        b.wantWave = false
        setVis(b, false)
      else
        setVis(b, true)
        local animate = not isHot

        -- Placement: face camera + idle bob
        local yaw, pitch = 0, 0
        if CFG.lookAtCamera then
          yaw = math.deg(math.atan2(dx, dz))
          if CFG.fullBillboard then
            pitch = CFG.pitchSign * math.deg(math.atan2(dy, (dx * dx + dz * dz) ^ 0.5))
          end
        end
        local bob = animate and sin(now * CFG.idle.speed + b.id) * CFG.idle.amplitude * S or 0
        local ik = 1
        local IN = CFG.intro
        if IN.enabled and b.age < IN.time then
          ik = IN.from + (1 - IN.from) * easeOutBack(b.age / IN.time, IN.overshoot)
        end
        if b.merging then ik = ik * (1 + CFG.merge.punch * sin(pi * b.mergeU)) end
        b.base:setPos(bx * 16, by * 16 + bob, bz * 16)
              :setRot(pitch, CFG.faceOffset + yaw, 0)
              :setScale(sx * S * ik, sy * S * ik, S * ik)

        -- Idle sway

        if SW.enabled and animate then
          local target = b.fading and 0 or ((b.age < b.typeEnd) and SW.typingGain or 1)
          b.sg = b.sg + (target - b.sg) * (1 - exp(-3 * dt))
          local g = b.sg
          if g > 0.003 then
            local ph = now * SW.speed + b.id * 1.7
            b.part:setPos(sin(ph) * SW.x * g, 0, 0)
                  :setRot(0, sin(ph * 0.5 + 1.3) * SW.yaw * g, sin(ph - 0.9) * SW.roll * g)
            b.swayLive = true
          elseif b.swayLive then
            b.part:setPos(0, 0, 0):setRot(0, 0, 0)
            b.swayLive = false
          end
        end

        -- Text idle motion
        local idleOn = TI.enabled and not b.lite
        if idleOn then
          local target = (i == 1 and not b.fading) and 1 or 0
          b.idleK = b.idleK + (target - b.idleK) * (1 - exp(-3 * dt))
          if target == 0 and b.idleK < 0.01 then
            if not b.idleDone then b.idleDone = true; restBubble(b) end
          else
            b.idleDone = false
          end
          idleOn = not b.idleDone
        end

        -- Word reveal
        if not b.merged then
          local ws, made = b.words, 0
          while b.shown < #ws and made < 2 and b.age >= ws[b.shown + 1].t do
            b.shown = b.shown + 1; made = made + 1
            local w = ws[b.shown]
            addWord(b, w, animate)
            b.kickPending = (b.kickPending or 0) + 1
            if b.shown % max(CFG.sound.everyN, 1) == 0 then playVoice(bx, by, bz) end
          end
          -- Mark settled words
          while b.settled < b.shown and b.age - ws[b.settled + 1].born >= settle do
            b.settled = b.settled + 1
            local w = ws[b.settled]
            w.task:setPos(w.x, w.fy, b.textZ):setScale(w.scale, w.scale, 1)
            if A.fadeIn > 0 and not w.opaque then w.task:setOpacity(1); w.opaque = true end
          end
          if animate then
            for k = b.settled + 1, b.shown do animateWord(b, ws[k], now) end
            if idleOn then
              local ik = b.idleK * b.mk
              if ik > 0.001 then
                for k = 1, b.settled do idleWord(b, ws[k], now, ik) end
              end
            end
          end
          -- Long message: cross-fade into a single billboard
          if b.long then
            if not b.merging and b.shown == #ws and b.settled == #ws and b.age >= b.mergeAt then
              beginMerge(b)
            end
            if b.merging then stepMerge(b) end
          end
        elseif b.flashStart then
          -- Merge flash: brief highlight, then restore colors
          local ft = b.age - b.flashStart
          local fl = CFG.merge.flashTime or 0
          if ft < fl then
            if animate then
              local s = 1 + (CFG.merge.flashPunch or 0) * (1 - ft / fl)
              local lift = b.H > 0 and CFG.lineHeight * #b.lines * 0.5 * (1 - s) or 0
              b.textTask:setPos(b.textX, b.textY - lift, b.textZm):setScale(s, s, 1)
            end
          else
            b.flashStart = nil
            b.textTask:setText(mergedJson(b, false))
                      :setPos(b.textX, b.textY, b.textZm):setScale(1, 1, 1)
          end
        elseif idleOn and animate and b.textTask then
          -- Float merged billboard as one block
          b.mk2 = b.mk2 + (1 - b.mk2) * (1 - exp(-3 * dt))
          local ik = b.idleK * b.mk2 * TI.blockScale
          if ik > 0.001 then
            local dx, dy, rot = idleOffset(b, now, ik)
            b.textTask:setPos(b.textX + dx, b.textY + dy, b.textZm):setRot(0, 0, rot)
          end
        end

        -- Gradient wave (throttled)
        b.wantWave = animate and not b.lite and dist2 <= GMAXD2
                     and (i == 1 or not WV.latestOnly)  -- read by the TICK worker

        -- Icon
        local ia = b.icon
        if ia then
          if not ia.revealed and b.age >= (I.delay or 0) then
            ia.revealed, ia.born = true, b.age
            ia.live = I.animate and true or false
            groupVisible(ia.active, true)
          end
          if ia.revealed then
            -- speaking state follows the typing timeline (pauses included)
            local pz = b.pauses
            while pz[b.pauseIdx] and b.age >= pz[b.pauseIdx][2] do b.pauseIdx = b.pauseIdx + 1 end
            local speaking = b.age < b.typeEnd
              and not (pz[b.pauseIdx] and b.age >= pz[b.pauseIdx][1])
            if speaking ~= b.useSpeak then
              b.useSpeak = speaking
              if I.animate then ia.live = true end
              local nxt = (speaking and ia.speak) or ia.idle
              if nxt ~= ia.active then
                groupVisible(ia.active, false)
                ia.active = nxt
                applyIcon(ia, nxt, ia.csx, ia.csy, ia.oy)
                groupVisible(nxt, true)
              end
            end
            -- Trigger icon bounce per spawned word
            if b.kickPending then
              local WZ = I.wordZoom
              if not b.lite and WZ.enabled and I.animate and animate then
                ia.zv = ia.zv + WZ.kick * min(b.kickPending, 2)
                ia.live = true
              end
              b.kickPending = nil
            end
            if animate and ia.live then iconStep(b, ia, now, dt) end
          end
        end

        -- Fade-out opacity
        if b.fading and F.opacity then
          if b.textTask then b.textTask:setOpacity(b.fadeOpacity) end
          if not b.merged then
            for k = 1, b.shown do
              local w = b.words[k]
              if w.task then w.task:setOpacity(b.fadeOpacity) end
            end
          end
          if b.bg then
            local c = b.bgColor
            b.bg:setColor(vec(c.x, c.y, c.z, (c.w or 1) * b.fadeOpacity))
          end
          if ia and ia.revealed then
            if not ia.fadeRT then
              ia.fadeRT = true
              groupRenderType(ia.active, "TRANSLUCENT")
            end
            groupOpacity(ia.active, b.fadeOpacity)
          end
        end
      end

      i = i + 1
    end
  end
end

events.RENDER:register(update)

-- Gradient wave worker
events.TICK:register(function()
  if #bubbles == 0 or not (CFG.gradient.enabled and WV.enabled) then return end
  local now = client.getSystemTime() / 1000
  gStep = floor(((now * WV.speed) % 1) * PSTEPS)
  local budget = GBUDGET
  for i = 1, #bubbles do
    local b = bubbles[i]
    if budget <= 0 then break end
    if b.wantWave and not b.fading then
      budget = budget - updateGradient(b, now, budget)
    end
  end
end)
