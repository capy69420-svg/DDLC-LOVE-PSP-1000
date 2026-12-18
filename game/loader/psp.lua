-- PSP-1000 (32 MB RAM) memory helpers.
-- Loaded first from main.lua. Everything here is a no-op on other platforms,
-- except psp.hud() and psp.requireChapter(), which behave like plain
-- cl-printing / require().

psp = {}
psp.enabled = (g_system == 'PSP')

-- Low-memory mode: free the old background/CG *before* loading the new one
-- instead of cross-fading (which holds two full-screen images at once).
-- Set to false if you prefer the fade and have the RAM (PSP-2000+).
psp.lowmem = psp.enabled

psp.stats = {loaded = 0, freed = 0, live_raw = 0, live_pad = 0}

-- Breadcrumb log for finding crashes. Each step is appended to boot.log in the
-- game folder AND to ms0:/ddlc-boot.log (root of the Memory Stick), and the
-- files are closed straight away so the last line survives a hard freeze.
-- Set psp.debuglog = false once the game starts fine.
psp.debuglog = psp.enabled
local log_paths = {'boot.log', 'ms0:/ddlc-boot.log'}

function psp.log(msg)
	if not psp.debuglog then return end
	pcall(function()
		if not (io and io.open) then return end
		local line = msg..'  [heap '..math.floor(collectgarbage('count'))..'KB]\n'
		for i = 1, #log_paths do
			local f = io.open(log_paths[i], 'a')
			if f then
				f:write(line)
				f:close()
			end
		end
	end)
end

local released = setmetatable({}, {__mode = 'k'})
local names = setmetatable({}, {__mode = 'k'})
local seen = setmetatable({}, {__mode = 'k'})
local rotated = setmetatable({}, {__mode = 'k'})
local last_tick = {}
local sizes = setmetatable({}, {__mode = 'k'})

local function p2(n)
	local p = 1
	while p < n do p = p * 2 end
	return p
end

local function kb(n)
	return math.floor(n / 1024)
end

-- Called after every image load: records the size and logs it. The PSP GPU
-- wants power-of-two textures, so 'padded' is a closer guess to real RAM use.
function psp.imageLoaded(img, name)
	if not psp.enabled or not img then return end
	psp.stats.loaded = psp.stats.loaded + 1
	local w, h = 0, 0
	if image and image.getrealw and image.getrealh then
		local ok1, rw = pcall(image.getrealw, img)
		local ok2, rh = pcall(image.getrealh, img)
		if ok1 and ok2 and type(rw) == 'number' and type(rh) == 'number' then
			w, h = rw, rh
		end
	end
	local raw, pad = w * h * 4, p2(w) * p2(h) * 4
	local t = type(img)
	if t == 'table' or t == 'userdata' then
		sizes[img] = {raw, pad}
		if psp.debuglog then names[img] = name end
	end
	psp.stats.live_raw = psp.stats.live_raw + raw
	psp.stats.live_pad = psp.stats.live_pad + pad
	psp.log('loaded '..name..' '..w..'x'..h..' raw='..kb(raw)..'KB padded='..kb(pad)
		..'KB live='..kb(psp.stats.live_raw)..'/'..kb(psp.stats.live_pad)..'KB')
end

-- Menu-only images: register a path now, load on first use (PSP only).
-- Returns false on other platforms so the caller loads normally.
local lazy_reg = setmetatable({}, {__mode = 'k'})

function psp.lazy(tbl, key, path)
	if not psp.enabled then return false end
	local reg = lazy_reg[tbl]
	if not reg then
		reg = {}
		lazy_reg[tbl] = reg
		setmetatable(tbl, {__index = function(t, k)
			local p = reg[k]
			if p then
				local img = lgnewImage(p) or false
				rawset(t, k, img)
				return img
			end
		end})
	end
	local old = rawget(tbl, key)
	if old then psp.free(old) end
	rawset(tbl, key, nil)
	reg[key] = path
	return true
end

function psp.nameImage(img, name)
	if psp.debuglog and img then names[img] = name end
end

-- Log the first time each image is drawn (which image, where, with what scale).
function psp.logDraw(img, x, y, r, sx, sy)
	if not psp.debuglog or seen[img] then return end
	seen[img] = true
	psp.log('first draw '..tostring(names[img] or '?')..' x='..tostring(x)..' y='..tostring(y)
		..' r='..tostring(r)..' sx='..tostring(sx)..' sy='..tostring(sy))
end

-- The PSP wrapper calls image.rotate() on every draw that has a rotation
-- argument, even 0. Skip the useless rotate(0), but still pass 0 once to undo
-- an earlier real rotation of the same image.
function psp.rotation(img, r)
	if r == nil then return nil end
	if r == 0 then
		if rotated[img] then
			rotated[img] = nil
			return 0
		end
		return nil
	end
	rotated[img] = true
	return r
end

-- Log the first update/draw frame of each game state.
function psp.stateTick(kind, st)
	if psp.debuglog and last_tick[kind] ~= st then
		last_tick[kind] = st
		psp.log('first '..kind..' in state '..tostring(st))
	end
end

-- Is this value an image handle that should be released explicitly?
-- Vita (lpp-vita) hands out numbers; PSP (OneLua) hands out objects.
function psp.isimg(img)
	if g_system == 'Vita' then
		return type(img) == 'number'
	elseif psp.enabled then
		return img ~= nil and img ~= false
	end
	return false
end

-- Release an image right now (PSP only). Safe to call with nil, safe to call
-- twice on the same object, and does nothing if the runtime has no image.free.
function psp.free(img)
	if not psp.enabled or not img then return end
	local t = type(img)
	if t == 'table' or t == 'userdata' then
		if released[img] then return end
		released[img] = true
	end
	psp.stats.freed = psp.stats.freed + 1
	local sz = sizes[img]
	if sz then
		psp.stats.live_raw = psp.stats.live_raw - sz[1]
		psp.stats.live_pad = psp.stats.live_pad - sz[2]
		sizes[img] = nil
	end
	if image and type(image.free) == 'function' then
		pcall(image.free, img)
	end
end

function psp.gc()
	collectgarbage()
	collectgarbage()
end

-- Text for the Test-mode overlay: script line, Lua heap, images loaded/freed.
function psp.hud()
	local heap = math.floor(collectgarbage('count'))
	return (cl or 0)..'  lua '..heap..'KB  img +'..psp.stats.loaded..'/-'..psp.stats.freed
		..'  live ~'..math.floor(psp.stats.live_pad / 1024)..'KB'
end

-- Chapter scripts stay in memory once required (a chapter is 10-100 KB of
-- source). On PSP, drop the previous chapter's script when a new one loads.
local loaded_chapters = {}

function psp.requireChapter(modname, chap)
	if psp.enabled and package and package.loaded then
		for name, c in pairs(loaded_chapters) do
			if name ~= modname then
				_G['ch'..c..'script'] = nil
				package.loaded[name] = nil
				package.loaded['game/'..name] = nil
				loaded_chapters[name] = nil
			end
		end
		loaded_chapters[modname] = chap
		psp.gc()
	end
	return require(modname)
end

-- Title-screen character art is only needed on the title screen (and by one
-- act 1 event, which reloads it itself).
local menu_art_names = {'menu_art_s', 'menu_art_s_break', 'menu_art_m', 'menu_art_n', 'menu_art_y'}

function psp.releaseMenuArt()
	if not psp.enabled then return end
	for i = 1, #menu_art_names do
		local n = menu_art_names[i]
		if _G[n] then
			psp.free(_G[n])
			_G[n] = nil
		end
	end
end

function psp.ensureMenuArt()
	if not psp.enabled then return end
	if not menu_art_n then menu_art_n = lgnewImage('assets/images/gui/menu_art_n.png') end
	if not menu_art_m then menu_art_m = lgnewImage('assets/images/gui/menu_art_m.png') end
	if not menu_art_y then menu_art_y = lgnewImage('assets/images/gui/menu_art_y.png') end
end
