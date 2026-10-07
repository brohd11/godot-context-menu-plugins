#! remote
extends EditorContextMenuPlugin

const SLOT = EditorContextMenuPlugin.CONTEXT_SLOT_FILESYSTEM_CREATE

const PopupHelper = UtilR.Nodes.PopupMenus.PathHelper
const Params = PopupHelper.ParamKeys

var menu_items = {}

func _popup_menu(paths: PackedStringArray) -> void:
	menu_items.clear()
	var selected_files:Array = paths
	
	menu_items = _get_valid_items(selected_files)
	if menu_items.is_empty():
		return
	PopupWrapper.ContextPlugin.create_items(self, selected_files, menu_items, _callback)


func _callback(selected_files:Array, popup_path:String) -> void:
	var selected = menu_items.get(popup_path)
	if Params.CALLABLE in selected:
		var callable = selected.get(Params.CALLABLE)
		callable.call(selected_files)
	else:
		print("Could not find callable: %s" % popup_path)


func _get_valid_items(selected_files:Array) -> Dictionary:
	var valid_items = {}
	var context_scripts = [
		
	]
	
	for script in context_scripts:
		var script_items = script.get_valid_items(selected_files)
		if script_items is Dictionary:
			valid_items.merge(script_items)
	
	return valid_items
