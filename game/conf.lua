-- PSP crash-finding breadcrumb: runs before anything else in the game.
if lv1lua and lv1lua.isPSP then
	pcall(function()
		local paths = {'boot.log', 'ms0:/ddlc-boot.log'}
		for i = 1, #paths do
			local f = io.open(paths[i], 'w')
			if f then
				f:write('conf.lua reached\n')
				f:close()
			end
		end
	end)
end

function love.conf(t)
	t.identity = 'DDLC-LOVE'
end

lv1luaconf = {
	keyconf = "SE",
	imgscale = false,
	resscale = true
}
