#! remote
extends EditorContextMenuPlugin

const SLOT = EditorContextMenuPlugin.CONTEXT_SLOT_SCRIPT_EDITOR_CODE

const Params = PopupWrapper.ItemParams

const Generate = preload("res://addons/context_menu_plugins/script_editor_code/plugins/generate.gd")
const PathUid = preload("res://addons/context_menu_plugins/script_editor_code/plugins/path_uid.gd")

var menu_items = {}

func _popup_menu(paths: PackedStringArray) -> void:
	menu_items.clear()
	var script_edit:CodeEdit = Engine.get_main_loop().root.get_node(paths[0]);
	menu_items = _get_valid_items(script_edit)
	if menu_items.is_empty():
		return
	PopupWrapper.create_context_plugin_items(self, script_edit, menu_items, _callback)


func _callback(script_editor:CodeEdit, popup_path:String) -> void:
	var selected = menu_items.get(popup_path)
	if Params.CALLABLE_KEY in selected:
		var callable = selected.get(Params.CALLABLE_KEY)
		callable.call(script_editor)
	else:
		print("Could not find callable: %s" % popup_path)


func _get_valid_items(script_editor:CodeEdit) -> Dictionary:
	var valid_items = {}
	var context_scripts = [
		Generate,
		PathUid
	]
	
	for script in context_scripts:
		var script_items = script.get_valid_items(script_editor)
		if script_items is Dictionary:
			valid_items.merge(script_items)
	
	return valid_items
