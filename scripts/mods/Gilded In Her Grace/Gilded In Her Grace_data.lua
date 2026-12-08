local mod = get_mod("Gilded In Her Grace")

return {
	name = mod:localize("mod_name"),
	description = mod:localize("mod_description"),
	is_togglable = true,
	allow_rehooking = true,
	options = {
		widgets = {
			{
				setting_id = "overhealth_style",
				type = "dropdown",
				default_value = "frame",
				options = {
					{ text = "overhealth_style_frame", value = "frame" },
					{ text = "overhealth_style_fill", value = "fill" },
				},
			},
		},
	},
}
