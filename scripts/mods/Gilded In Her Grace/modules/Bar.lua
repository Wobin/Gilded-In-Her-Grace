local math_min = math.min

local MAIN = "gilded_main"
local WRAP = "gilded_wrap_fill"
local OVER = "gilded_over"
local LAP = "gilded_lap"
local SPACING = 4
local BORDER = 2
local BORDER_TALL = 3
local TALL_HEIGHT = 12
local SHADOW = 1
local SHADOW_COLOR = { 200, 0, 0, 0 }
local FILL_LAYER = 6
local SHADOW_LAYER = 7
local BORDER_LAYER = 9
local LIGHT_LAYER = 10
local CORNER_LAYER = 11
local MATERIAL = "content/ui/materials/backgrounds/default_square"

local function frame_ids(prefix)
	return {
		prefix .. "_top",
		prefix .. "_bottom",
		prefix .. "_left",
		prefix .. "_right",
		prefix .. "_drop_top",
		prefix .. "_drop_bottom",
		prefix .. "_drop_left",
		prefix .. "_drop_right",
	}
end

local function corner_ids(prefix)
	local ids = { tr_gold = {}, tr_dark = {}, bl_gold = {}, bl_dark = {} }

	for r = 1, BORDER_TALL do
		ids.tr_gold[r] = prefix .. "_tr_gold_" .. r
		ids.tr_dark[r] = prefix .. "_tr_dark_" .. r
		ids.bl_gold[r] = prefix .. "_bl_gold_" .. r
		ids.bl_dark[r] = prefix .. "_bl_dark_" .. r
	end

	return ids
end

local OVER_IDS = frame_ids(OVER)
local LAP_IDS = frame_ids(LAP)
local OVER_CORNERS = corner_ids(OVER)
local LAP_CORNERS = corner_ids(LAP)
local LAST_OVER = OVER_IDS[8]
local LAST_LAP = LAP_IDS[8]
local FIRST_CORNER = OVER_CORNERS.tr_gold[1]
local LAST_CORNER = LAP_CORNERS.bl_gold[1]

local GOLD = { 255, 255, 176, 0 }
local LIGHT = { 255, 255, 222, 120 }
local DARK = { 255, 168, 104, 0 }
local STATIC_STAMP = table.concat({
	BORDER,
	BORDER_TALL,
	TALL_HEIGHT,
	SHADOW,
	FILL_LAYER,
	SHADOW_LAYER,
	BORDER_LAYER,
	LIGHT_LAYER,
	CORNER_LAYER,
	table.concat(SHADOW_COLOR, ","),
	table.concat(GOLD, ","),
	table.concat(LIGHT, ","),
	table.concat(DARK, ","),
	"hidden",
}, ":")

local Bar = {
	MAIN = MAIN,
	WRAP = WRAP,
	OVER = OVER,
	LAP = LAP,
	SPACING = SPACING,
	BORDER = BORDER,
	BORDER_TALL = BORDER_TALL,
	TALL_HEIGHT = TALL_HEIGHT,
	SHADOW = SHADOW,
	COLOR = GOLD,
	LIGHT = LIGHT,
	DARK = DARK,
}

local function gold_pass(style_id, layer, height, vertical_alignment)
	return {
		pass_type = "texture",
		style_id = style_id,
		value = MATERIAL,
		style = {
			horizontal_alignment = "left",
			vertical_alignment = vertical_alignment,
			offset = { 0, 0, layer },
			size = { 0, height },
			color = { GOLD[1], GOLD[2], GOLD[3], GOLD[4] },
			visible = false,
		},
	}
end

local function shadow_pass(style_id, height, vertical_alignment)
	return {
		pass_type = "texture",
		style_id = style_id,
		value = MATERIAL,
		style = {
			horizontal_alignment = "left",
			vertical_alignment = vertical_alignment,
			offset = { 0, SHADOW, SHADOW_LAYER },
			size = { 0, height },
			color = { SHADOW_COLOR[1], SHADOW_COLOR[2], SHADOW_COLOR[3], SHADOW_COLOR[4] },
			visible = false,
		},
	}
end

local function has_passes(style)
	return style and style[MAIN] and style[WRAP] and style[LAST_OVER] and style[LAST_LAP] and style[FIRST_CORNER] and style[LAST_CORNER] and true or false
end

local function strip_height(definition)
	return definition.size[2]
end

local function border_for(height)
	return height >= TALL_HEIGHT and BORDER_TALL or BORDER
end

local function add_missing_frame(definition, UIWidget, ids, height)
	local style = definition.style
	local border = border_for(height)

	if not style[ids[1]] then
		UIWidget.add_definition_pass(definition, gold_pass(ids[1], BORDER_LAYER, border, "top"))
	end

	if not style[ids[2]] then
		UIWidget.add_definition_pass(definition, gold_pass(ids[2], BORDER_LAYER, border, "bottom"))
	end

	if not style[ids[3]] then
		UIWidget.add_definition_pass(definition, gold_pass(ids[3], BORDER_LAYER, height, "center"))
	end

	if not style[ids[4]] then
		UIWidget.add_definition_pass(definition, gold_pass(ids[4], BORDER_LAYER, height, "center"))
	end

	if not style[ids[5]] then
		UIWidget.add_definition_pass(definition, shadow_pass(ids[5], border, "top"))
	end

	if not style[ids[6]] then
		UIWidget.add_definition_pass(definition, shadow_pass(ids[6], border, "bottom"))
	end

	if not style[ids[7]] then
		UIWidget.add_definition_pass(definition, shadow_pass(ids[7], height, "center"))
	end

	if not style[ids[8]] then
		UIWidget.add_definition_pass(definition, shadow_pass(ids[8], height, "center"))
	end
end

local function add_missing_corner(definition, UIWidget, id, vertical_alignment)
	if not definition.style[id] then
		UIWidget.add_definition_pass(definition, gold_pass(id, CORNER_LAYER, 1, vertical_alignment))
	end
end

local function add_missing_corners(definition, UIWidget, corners, border)
	for r = 1, border do
		add_missing_corner(definition, UIWidget, corners.tr_gold[r], "top")
		add_missing_corner(definition, UIWidget, corners.bl_gold[r], "bottom")
	end

	for k = 1, border - 1 do
		add_missing_corner(definition, UIWidget, corners.tr_dark[k], "top")
		add_missing_corner(definition, UIWidget, corners.bl_dark[k], "bottom")
	end
end

local function add_missing_passes(definition, UIWidget)
	local height = strip_height(definition)
	local style = definition.style

	if not (style and style[MAIN]) then
		UIWidget.add_definition_pass(definition, gold_pass(MAIN, FILL_LAYER, height, "center"))
	end

	if not definition.style[WRAP] then
		UIWidget.add_definition_pass(definition, gold_pass(WRAP, FILL_LAYER, height, "center"))
	end

	add_missing_frame(definition, UIWidget, OVER_IDS, height)
	add_missing_frame(definition, UIWidget, LAP_IDS, height)
	add_missing_corners(definition, UIWidget, OVER_CORNERS, border_for(height))
	add_missing_corners(definition, UIWidget, LAP_CORNERS, border_for(height))
end

local function set_static(pass_style, height, y, layer, vertical_alignment, color)
	local pass_color = pass_style.color

	pass_style.size[2] = height
	pass_style.offset[2] = y
	pass_style.offset[3] = layer
	pass_style.horizontal_alignment = "left"
	pass_style.vertical_alignment = vertical_alignment
	pass_color[1] = color[1]
	pass_color[2] = color[2]
	pass_color[3] = color[3]
	pass_color[4] = color[4]
	pass_style.visible = pass_style.size[1] > 0
end

local function set_span(pass_style, x, length)
	pass_style.offset[1] = x
	pass_style.size[1] = length
	pass_style.visible = length > 0
end

local function sync_frame(style, ids, border, height)
	set_static(style[ids[1]], border, 0, LIGHT_LAYER, "top", LIGHT)
	set_static(style[ids[2]], border, 0, BORDER_LAYER, "bottom", DARK)
	set_static(style[ids[3]], height, 0, LIGHT_LAYER, "center", LIGHT)
	set_static(style[ids[4]], height, 0, BORDER_LAYER, "center", DARK)
	set_static(style[ids[5]], border, SHADOW, SHADOW_LAYER, "top", SHADOW_COLOR)
	set_static(style[ids[6]], border, SHADOW, SHADOW_LAYER, "bottom", SHADOW_COLOR)
	set_static(style[ids[7]], height, SHADOW, SHADOW_LAYER, "center", SHADOW_COLOR)
	set_static(style[ids[8]], height, SHADOW, SHADOW_LAYER, "center", SHADOW_COLOR)
end

local function sync_corners(style, corners, border)
	for r = 1, border do
		set_static(style[corners.tr_gold[r]], 1, r - 1, CORNER_LAYER, "top", GOLD)
		set_static(style[corners.bl_gold[r]], 1, 1 - r, CORNER_LAYER, "bottom", GOLD)
	end

	for k = 1, border - 1 do
		set_static(style[corners.tr_dark[k]], 1, k, CORNER_LAYER, "top", DARK)
		set_static(style[corners.bl_dark[k]], 1, 1 - k, CORNER_LAYER, "bottom", DARK)
	end
end

local function sync_static(style, height)
	local border = border_for(height)

	sync_corners(style, OVER_CORNERS, border)
	sync_corners(style, LAP_CORNERS, border)

	set_static(style[MAIN], height, 0, FILL_LAYER, "center", GOLD)
	set_static(style[WRAP], height, 0, FILL_LAYER, "center", GOLD)
	sync_frame(style, OVER_IDS, border, height)
	sync_frame(style, LAP_IDS, border, height)
end

local function set_corners(style, corners, x, length, border)
	local show = length >= 2 * border

	for r = 1, border do
		local r0 = r - 1

		set_span(style[corners.tr_gold[r]], x + length - 1 - r0, show and 1 or 0)
		set_span(style[corners.bl_gold[r]], x + r0, show and 1 or 0)
	end

	for k = 1, border - 1 do
		set_span(style[corners.tr_dark[k]], x + length - k, show and k or 0)
		set_span(style[corners.bl_dark[k]], x + k, show and border - k or 0)
	end
end

local function set_outline(style, ids, corners, x, length)
	local top = style[ids[1]]
	local cap = math_min(top.size[2], length)

	set_corners(style, corners, x, length, top.size[2])

	set_span(top, x, length)
	set_span(style[ids[2]], x, length)
	set_span(style[ids[3]], x, cap)
	set_span(style[ids[4]], x + length - cap, cap)

	local shadow_x = x + SHADOW

	set_span(style[ids[5]], shadow_x, length)
	set_span(style[ids[6]], shadow_x, length)
	set_span(style[ids[7]], shadow_x, cap)
	set_span(style[ids[8]], x + length - cap + SHADOW, cap)
end

local function set_strips(style, main_x, main_length, wrap_fill_length, wrap_frame_length, over_x, over_length)
	set_span(style[MAIN], main_x, main_length)
	set_span(style[WRAP], 0, wrap_fill_length)

	set_outline(style, OVER_IDS, OVER_CORNERS, over_x, over_length)
	set_outline(style, LAP_IDS, LAP_CORNERS, 0, wrap_frame_length)
end

local function empty_strips(widgets)
	for i = 1, #widgets do
		local style = widgets[i].style

		if has_passes(style) then
			set_strips(style, 0, 0, 0, 0, 0, 0)
		end
	end
end

Bar.ensure = function(panel, ui_renderer, UIWidget)
	local widgets = panel._health_bar_segment_widgets
	local definitions = panel._definitions
	local definition = definitions and definitions.health_bar_segment_definition
	local first = widgets and widgets[1]

	if not first or not definition then
		return false
	end

	if not has_passes(definition.style) then
		add_missing_passes(definition, UIWidget)
	end

	local height = strip_height(definition)

	if definition._gihg_static ~= STATIC_STAMP then
		sync_static(definition.style, height)

		definition._gihg_static = STATIC_STAMP
	end

	if not has_passes(first.style) then
		for i = 1, #widgets do
			local old = widgets[i]

			UIWidget.destroy(ui_renderer, old)

			local widget = panel:_create_widget(old.name, definition)

			widget._gihg_static = STATIC_STAMP
			widgets[i] = widget
		end

		panel._gihg = nil
		panel._draw_health_segments = true
	elseif first._gihg_static ~= STATIC_STAMP then
		for i = 1, #widgets do
			local widget = widgets[i]

			sync_static(widget.style, height)

			widget._gihg_static = STATIC_STAMP
			widget.dirty = true
		end

		panel._gihg = nil
		panel._draw_health_segments = true
	end

	return true
end

Bar.apply = function(panel, gilded_amount, Geometry, fill_overhealth)
	local widgets = panel._health_bar_segment_widgets
	local n = (panel._dead or panel._hogtied) and 0 or panel._health_max_wounds or 1
	local max_health = panel._max_health
	local reduced = panel._health_reduced_fraction or 0
	local G = 0

	if reduced < 0 or reduced ~= reduced then
		reduced = 0
	end

	if gilded_amount and gilded_amount > 0 and max_health and max_health > 0 and reduced < 1 and n > 0 and not panel._knocked_down then
		G = gilded_amount * (1 - reduced) / max_health
	end

	local H = panel._health_fraction or 1
	local C = 1 - (panel._health_max_fraction or 1)
	local fill_wrap = fill_overhealth and true or false
	local state = panel._gihg

	if not state then
		state = { G = 0 }
		panel._gihg = state

		if G == 0 then
			return
		end
	elseif state.G == G and (G == 0 or (state.H == H and state.C == C and state.n == n and state.fill_wrap == fill_wrap)) then
		return
	end

	state.G = G
	state.H = H
	state.C = C
	state.n = n
	state.fill_wrap = fill_wrap

	if G == 0 then
		empty_strips(widgets)
	else
		local fill_from, fill_to, frame_to, wrap_to = Geometry.regions(H, G, C)
		local frame_from = fill_to
		local bar_width = panel:scenegraph_size("bar")[1]
		local segment_width = (bar_width - (n - 1) * SPACING) / n
		local cut = Geometry.cut

		for i = 1, #widgets do
			local style = widgets[i].style

			if i <= n then
				local main_start, main_length = cut(fill_from, fill_to, i, n)
				local over_start, over_length = cut(frame_from, frame_to, i, n)
				local _, wrap_length = cut(0, wrap_to, i, n)

				wrap_length = wrap_length * segment_width

				set_strips(style, main_start * segment_width, main_length * segment_width, fill_wrap and wrap_length or 0, wrap_length, over_start * segment_width, over_length * segment_width)
			else
				set_strips(style, 0, 0, 0, 0, 0, 0)
			end
		end
	end

	panel._draw_health_segments = true
end

Bar.clear = function(panel)
	local widgets = panel._health_bar_segment_widgets

	if not widgets then
		return
	end

	empty_strips(widgets)

	panel._gihg = nil
	panel._draw_health_segments = true
end

return Bar
