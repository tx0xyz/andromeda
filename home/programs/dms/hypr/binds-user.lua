-- DMS user keybind overrides (edit via Control Center or dms; do not remove this header)

hl.unbind("ALT + CTRL + Q")
hl.bind(
	"ALT + CTRL + Q",
	hl.dsp.exec_cmd("dms ipc call powermenu toggle"),
	{ description = "dms ipc call powermenu toggle" }
)
hl.unbind("SUPER + CTRL + Q")
hl.bind("SUPER + CTRL + Q", hl.dsp.exec_cmd("dms ipc call lock lock"), { description = "dms ipc call lock lock" })
hl.unbind("SUPER + Y")
hl.bind(
	"SUPER + Y",
	hl.dsp.exec_cmd("dms ipc wallpaperCarousel toggle"),
	{ description = "Open or close Wallpaper Carousel" }
)
hl.unbind("SUPER + RETURN")
hl.bind("SUPER + RETURN", hl.dsp.exec_cmd("kitty"), { description = "kitty" })
hl.unbind("SUPER + ALT + L")
hl.unbind("SUPER + Delete")
hl.unbind("SUPER + X")
hl.bind("SUPER + SHIFT + B", hl.dsp.exec_cmd("helium-browser"), { description = "Launch Helium Browser" })

if hl.plugin.hyprcapture then
	hl.unbind("SUPER + SHIFT + S")
	hl.bind("SUPER + SHIFT + S", hl.plugin.hyprcapture.open, { description = "Teke screenshot" })
end

if hl.plugin.hyprmission then
	hl.unbind("SUPER + TAB")
	hl.bind("SUPER + TAB", hl.plugin.hymission.toggle, { description = "Toggle HyprMission" })
end
