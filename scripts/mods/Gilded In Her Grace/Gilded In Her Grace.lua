--[[
	Name: Gilded In Her Grace
	Author: Wobin
	Date: 06/12/2026
	Repository: https://github.com/Wobin/Gilded-In-Her-Grace
]]--

local mod = get_mod("Gilded In Her Grace")
mod.version = mod.get_metadata and mod:get_metadata("version") or "unknown"

local pairs = pairs
local tonumber = tonumber
local tostring = tostring
local setmetatable = setmetatable

local PREFIX = "Gilded In Her Grace/scripts/mods/Gilded In Her Grace/"
local GILDED_CAP = 100
local UI_WIDGET = "scripts/managers/ui/ui_widget"
local PANEL_CLASSES = {
	"scripts/ui/hud/elements/team_player_panel/hud_element_team_player_panel",
	"scripts/ui/hud/elements/personal_player_panel/hud_element_personal_player_panel",
}

local Geometry = mod:io_dofile(PREFIX .. "modules/Geometry")
local Bar = mod:io_dofile(PREFIX .. "modules/Bar")

local UIWidget = nil
local fill_overhealth = false
local test_amount = nil
local test_corruption = nil
local test_health = nil
local gilded_panels = setmetatable({}, { __mode = "k" })
local faked_panels = setmetatable({}, { __mode = "k" })

local function refresh_settings()
	fill_overhealth = mod:get("overhealth_style") == "fill"
end

local function gilded_amount(panel)
	if test_amount then
		return test_amount
	end

	local real = panel._golden_health

	if real and real > 0 then
		return real
	end

	return nil
end

local function fake_bar(panel)
	local max_fraction = panel._health_max_fraction or 1

	if test_corruption then
		max_fraction = 1 - test_corruption
	end

	local health = test_health or panel._health_fraction or 1

	if health > max_fraction then
		health = max_fraction
	end

	if panel._gihg_fake_health ~= health or panel._gihg_fake_max ~= max_fraction then
		panel._gihg_fake_health = health
		panel._gihg_fake_max = max_fraction
		panel._draw_health_segments = true
	end

	panel._health_fraction = health
	panel._health_max_fraction = max_fraction

	faked_panels[panel] = true
end

local function release_fake(panel)
	faked_panels[panel] = nil
	panel._gihg_fake_health = nil
	panel._gihg_fake_max = nil
	panel._draw_health_segments = true
end

local function clear_all()
	for panel in pairs(gilded_panels) do
		Bar.clear(panel)

		gilded_panels[panel] = nil
	end

	for panel in pairs(faked_panels) do
		release_fake(panel)
	end
end

local function draw_health_bar(func, self, dt, t, ui_renderer)
	if test_corruption or test_health then
		fake_bar(self)
	elseif faked_panels[self] then
		release_fake(self)
	end

	local amount = gilded_amount(self)

	if amount or gilded_panels[self] then
		UIWidget = UIWidget or require(UI_WIDGET)

		if Bar.ensure(self, ui_renderer, UIWidget) then
			Bar.apply(self, amount, Geometry, fill_overhealth)

			gilded_panels[self] = amount and true or nil
		end
	end

	local real = self._golden_health

	if real and real > 0 then
		self._golden_health = 0

		local result = func(self, dt, t, ui_renderer)

		self._golden_health = real

		return result
	end

	return func(self, dt, t, ui_renderer)
end

for i = 1, #PANEL_CLASSES do
	mod:hook_require(PANEL_CLASSES[i], function(instance)
		mod:hook(instance, "_draw_health_bar", draw_health_bar)
	end)
end

mod.on_all_mods_loaded = function()
	mod:info("Gilded In Her Grace " .. tostring(mod.version) .. " loaded")

	refresh_settings()
end

mod.on_setting_changed = function()
	refresh_settings()
end

mod.on_settings_reset = mod.on_setting_changed

mod.on_disabled = function()
	clear_all()
end

mod.on_unload = function()
	clear_all()
end

mod:command("gihg_test", mod:localize("gihg_test_description"), function(amount, corruption, health)
	local value = tonumber(amount)
	local percent = tonumber(corruption)
	local health_percent = tonumber(health)

	if value and value > 0 then
		if value > GILDED_CAP then
			value = GILDED_CAP
		end

		test_amount = value

		local message = mod:localize("gihg_test_on") .. " " .. tostring(value)

		if percent and percent > 0 then
			if percent > 100 then
				percent = 100
			end

			test_corruption = percent / 100
			message = message .. ". " .. mod:localize("gihg_test_corruption") .. " " .. tostring(percent)
		else
			test_corruption = nil
		end

		if health_percent and health_percent >= 0 and health_percent < 100 then
			test_health = health_percent / 100
			message = message .. ". " .. mod:localize("gihg_test_health") .. " " .. tostring(health_percent)
		else
			test_health = nil
		end

		mod:echo(message)
	else
		test_amount = nil
		test_corruption = nil
		test_health = nil

		mod:echo(mod:localize("gihg_test_off"))
	end
end)
