@tool
extends EditorPlugin

const Workspace = preload("workspace.gd")
var screen: Workspace
var filter := Exclude.new()


class Exclude extends EditorExportPlugin:
	func _get_name() -> String:
		return "LLLevels"

	func _export_file(path: String, _type: String, _features: PackedStringArray) -> void:
		if path.begins_with("res://addons/ll_levels/") or path.begins_with("res://solver/") \
				or path.begins_with("res://sim/maps/") or path.begins_with("res://data/maps/") \
				or path.begins_with("res://data/localization/editor/"):
			skip()


func _enter_tree() -> void:
	add_export_plugin(filter)
	screen = Workspace.new()
	screen.name = "LLLevels"
	EditorInterface.get_editor_main_screen().add_child(screen)
	screen.hide()


func _exit_tree() -> void:
	remove_export_plugin(filter)
	if is_instance_valid(screen):
		screen.queue_free()


func _has_main_screen() -> bool:
	return true


func _get_plugin_name() -> String:
	return "LL M1"


func _get_plugin_icon() -> Texture2D:
	return EditorInterface.get_editor_theme().get_icon("TileMapLayer", "EditorIcons")


func _make_visible(active: bool) -> void:
	if is_instance_valid(screen):
		screen.visible = active
