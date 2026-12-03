-- Run from the skin directory: lua tests/fast_slow.lua
local options, numbers = {}, {}
package.loaded.main_state = {
	option = function(id) return options[id] or false end,
	number = function(id) return numbers[id] or 0 end,
	offset = function() return { w = 0 } end,
}
local header = dofile("play7main.luaskin")
skin_config = { option = {}, get_path = function(path) return path end }
local layouts = {}
for _, property in ipairs(header.property) do
	skin_config.option[property.name] = property.item[1].op
	if property.name == "Fast/Slow Type" then layouts = property.item end
end
assert(#layouts == 4)

for _, layout in ipairs(layouts) do
	skin_config.option["Fast/Slow Type"] = layout.op
	local callbacks = {}
	for _, dst in ipairs(dofile("play7main.luaskin").destination) do
		callbacks[dst.id] = dst.draw
	end
	for _, case in ipairs({
		-- PGREAT, 19170, signed ms, legacy option, expected sign, show ms
		{true,  0,  17,    0, "",     false}, -- Auto or missing beatoraja ref
		{true,  0,   0,    0, "",     false},
		{true,  1,   0,    0, "fast", false},
		{true,  2,   0,    0, "slow", false},
		{true,  1,  17,    0, "fast", true},
		{true,  2, -17,    0, "slow", true},
		{false, 0,   1, 1242, "fast", true},
		{false, 0,  -1, 1243, "slow", true},
	}) do
		options = { [241] = case[1], [case[4]] = true }
		numbers = { [19170] = case[2], [525] = case[3] }
		if layout.name:find("Sign", 1, true) then
			for _, sign in ipairs({"fast", "slow"}) do
				assert(callbacks[sign]() == (case[5] == sign), layout.name .. " " .. sign)
			end
		elseif layout.name:find("Center", 1, true) then
			assert(callbacks["fsms-num"]() == case[6], layout.name)
		else
			assert(callbacks["fast-ms-num"]() == case[6], layout.name)
			assert(callbacks["slow-ms-num"]() == case[6], layout.name)
		end
	end
end
