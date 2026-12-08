local math_min = math.min
local math_max = math.max

local Geometry = {}

local function clamp01(value)
	return math_max(0, math_min(1, value))
end

Geometry.strips = function(H, G)
	if not H or H ~= H or not G or G ~= G or G <= 0 then
		return 0, 0, 0
	end

	H = clamp01(H)
	G = math_min(G, 1)

	local main_len = math_max(0, math_min(1 - H, G))

	return H, H + main_len, G - main_len
end

Geometry.regions = function(H, G, C)
	local main_from, main_to, wrap_to = Geometry.strips(H, G)

	if main_to <= main_from then
		return main_from, main_to, main_to, wrap_to
	end

	C = C and C == C and clamp01(C) or 0

	local fill_to = math_min(main_to, math_max(main_from, 1 - C))

	return main_from, fill_to, main_to, wrap_to
end

Geometry.cut = function(from, to, index, num_segments)
	if not num_segments or num_segments < 1 then
		return 0, 0
	end

	local step = 1 / num_segments
	local segment_start = (index - 1) * step
	local a = clamp01((from - segment_start) / step)
	local b = clamp01((to - segment_start) / step)

	return a, math_max(0, b - a)
end

return Geometry
