-- On PSP, menu-only images are registered here and loaded on first use
-- instead of at boot (saves RAM). Other platforms load them right away.
local function guiImage(key, path)
	if not psp.lazy(gui, key, path) then
		gui[key] = lgnewImage(path)
	end
end

function loaderAssets(l_timer)
	if not gui then
		gui = {}
	end

	--loading assets
	if l_timer == 96 then
		consolefont = lg.newFont('assets/fonts/F25_Bank_Printer.ttf',18)
		allerfont = lg.newFont('assets/fonts/Aller_Rg.ttf',23)
		lg.setFont(allerfont)

	elseif l_timer == 97 then
		sfx1 = love.audio.newSource('assets/audio/sfx/select'..audio_ext,'static')
		sfx2 = love.audio.newSource('assets/audio/sfx/hover'..audio_ext,'static')
		if not psp.lazy(gui, 'bg_m', "assets/images/gui/menu_bg_m.jpg") then
			menu_bg_m = lgnewImage("assets/images/gui/menu_bg_m.jpg")
		end
		guiImage('keysbox', "assets/images/gui/button/box.png")
		guiImage('mmenu', "assets/images/gui/overlay/main_menu.png")
		guiImage('gmenu', "assets/images/gui/overlay/game_menu.png")
		
	elseif l_timer == 98 then
		--splash, title screen, gui elements, sfx
		namebox = lgnewImage('assets/images/gui/namebox.png')
		textbox = lgnewImage('assets/images/gui/textbox.png')
		if g_system == 'PSP' then
			menu_bg = lgnewImage('assets/images/gui/menu_bg.png')
		else
			menu_bg = lgnewImage('assets/images/gui/menu_bg.jpg')
		end
		gui.check = lgnewImage('assets/images/gui/button/check_selected_foreground.png')
		guiImage('ctc', 'assets/images/gui/ctc.png')
		guiImage('skip', 'assets/images/gui/skip.png')
		gui.sidebar = lgnewImage('assets/images/gui/overlay/sidebar.png')
		guiImage('slothover', 'assets/images/gui/button/slot_hover_background.png')
		guiImage('scrbarh', 'assets/images/gui/scrollbar/horizontal_poem_bar.png')
		guiImage('scrhover', 'assets/images/gui/slider/horizontal_hover_thumb.png')
		
	elseif l_timer == 99 then
		dfnt = lg.newFont('assets/fonts/VerilySerifMono.ttf',23) --act 2 "edited" text font
		rifficfont = lg.newFont('assets/fonts/RifficFree-Bold.ttf',24) --charactername font
		m1 = lg.newFont('assets/fonts/m1.ttf',30) --monika poem font
		y1 = lg.newFont('assets/fonts/y1.ttf',33) --yuri poem font
		s1 = lg.newFont('assets/fonts/s1.ttf',35) --sayori poem font
		n1 = lg.newFont('assets/fonts/n1.ttf',24) --natsuki poem font
		
	elseif l_timer == 101 then
		psp.free(rawget(gui, 'mainbuttons'))
		gui.mainbuttons = lgnewImage("assets/images/gui/"..settings.lang.."/mainbuttons.png")
		guiImage('gamebuttons', "assets/images/gui/"..settings.lang.."/gamebuttons.png")
		guiImage('history', "assets/images/gui/"..settings.lang.."/history.png")
		guiImage('load', "assets/images/gui/"..settings.lang.."/load.png")
		guiImage('save', "assets/images/gui/"..settings.lang.."/save.png")
		guiImage('settings', "assets/images/gui/"..settings.lang.."/settings.png")
		guiImage('setbuttons', "assets/images/gui/"..settings.lang.."/setbuttons.png")
	end
end
