extends Button

enum { NORMAL, FOCUS, SELECTED, USED, BLOCKED, CONFLICT, READY, UNKNOWN }

const KEYS := ["ART_NORMAL", "ART_FOCUS", "ART_SELECTED", "ART_USED",
	"ART_BLOCKED", "ART_CONFLICT", "ART_READY", "ART_UNKNOWN"]
const SIGNS := ["", "›", "◆", "↻", "−", "!", "✓", "?"]
const RIMS := ["ad8051", "fff0cf", "efbb73", "7297ac", "938c80", "ef9078", "96cead", "abb6bd"]
const FILLS := ["161e23", "263239", "543923", "20394b", "292828", "642d27", "234839", "20262b"]

var _state := NORMAL
var _selected := false


func present(caption: String, image: Texture2D, state: int,
		reason := "", selected := false) -> void:
	_state = state
	add_theme_constant_override("icon_max_width", 48)
	_selected = selected and state == CONFLICT
	disabled = state == BLOCKED or state == UNKNOWN
	text = tr("ART_UNKNOWN") if state == UNKNOWN else caption
	icon = null if state == UNKNOWN else image
	if state == BLOCKED:
		text += "\n" + tr(reason if not reason.is_empty() else "ART_BLOCKED")
	var fill := Color(FILLS[state])
	for variant: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		var panel := StyleBoxFlat.new()
		panel.bg_color = fill
		panel.border_color = Color(RIMS[state])
		panel.set_border_width_all(2)
		panel.set_corner_radius_all(4)
		panel.set_content_margin_all(4)
		if variant == "focus":
			panel.draw_center = false
			panel.border_color = Color("fff0cf")
			panel.set_border_width_all(4)
		elif variant == "pressed":
			panel.bg_color = fill.lightened(0.18)
			panel.border_width_bottom = 6
		elif variant == "hover":
			panel.bg_color = fill.lightened(0.08)
		add_theme_stylebox_override(variant, panel)
		var prefix := "" if variant == "normal" else variant + "_"
		add_theme_color_override("font_" + prefix + "color", Color("f5dfb9"))
	queue_redraw()


func _draw() -> void:
	if _selected:
		draw_string(ThemeDB.fallback_font, Vector2(4, 19), SIGNS[SELECTED],
			HORIZONTAL_ALIGNMENT_CENTER, 22, 18, Color(RIMS[SELECTED]))
	if _state != NORMAL:
		draw_string(ThemeDB.fallback_font, Vector2(size.x - 26, 19), SIGNS[_state],
			HORIZONTAL_ALIGNMENT_CENTER, 22, 18, Color(RIMS[_state]))
