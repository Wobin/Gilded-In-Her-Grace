return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`Gilded In Her Grace` encountered an error loading the Darktide Mod Framework.")

		new_mod("Gilded In Her Grace", {
			mod_script       = "Gilded In Her Grace/scripts/mods/Gilded In Her Grace/Gilded In Her Grace",
			mod_data         = "Gilded In Her Grace/scripts/mods/Gilded In Her Grace/Gilded In Her Grace_data",
			mod_localization = "Gilded In Her Grace/scripts/mods/Gilded In Her Grace/Gilded In Her Grace_localization",
		})
	end,
	packages = {},
}
