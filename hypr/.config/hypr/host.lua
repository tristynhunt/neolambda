-- anything that differs per machine like monitors, gpu vars or touchpad goes in hosts/<hostname>.lua
-- without one every screen just gets its preferred mode and auto scale
-- see hosts/example.lua for a starting point
hl.env("GDK_SCALE", "2")

local f = io.open("/etc/hostname")
local host = f and f:read("l") or ""
if f then
	f:close()
end

local ok, err = pcall(require, "hosts." .. host)
if not ok then
	if not tostring(err):match("^module '[^']+' not found") then
		error(err) -- the host file is there but broken so say so instead of hiding it
	end
	hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
end
