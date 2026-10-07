#! remote
extends EditorContextMenuPlugin

const SLOT = EditorContextMenuPlugin.CONTEXT_SLOT_SCENE_TABS

const PopupHelper = UtilR.Nodes.PopupMenus.PathHelper
const Params = PopupHelper.ParamKeys

var menu_items = {}

func _popup_menu(paths: PackedStringArray) -> void:
	menu_items.clear()
	var scene_paths_array:Array = paths
	
	menu_items = _get_valid_items(scene_paths_array)
	if menu_items.is_empty():
		return
	
	var scene_path:String = ""
	if not scene_paths_array.is_empty():
		scene_path = scene_paths_array[0]
	
	PopupWrapper.ContextPlugin.create_items(self, scene_path, menu_items, _callback)


func _callback(scene_path, popup_path:String) -> void:
	var selected = menu_items.get(popup_path)
	if Params.CALLABLE in selected:
		var callable = selected.get(Params.CALLABLE)
		callable.call(scene_path)
	else:
		print("Could not find callable: %s" % popup_path)


func _get_valid_items(scene_paths:Array) -> Dictionary:
	var valid_items = {}
	var context_scripts = [
		
	]
	
	for script in context_scripts:
		var script_items = script.get_valid_items(scene_paths)
		if script_items is Dictionary:
			valid_items.merge(script_items)
	
	return valid_items
