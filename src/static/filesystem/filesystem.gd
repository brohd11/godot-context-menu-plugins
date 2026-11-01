extends "res://addons/_lib/popup_wrapper/src/context_menu.gd" #! ext PopupWrapper.ContextMenu

const SLOT = EditorContextMenuPlugin.CONTEXT_SLOT_FILESYSTEM

const PopupHelper = UtilR.Nodes.PopupMenus.PathHelper
const Params = PopupHelper.ParamKeys

var menu_items = {}

func _get_menu_options(data) -> void:
	menu_items.clear()
	var selected_files:Array = Array(PopupWrapper.Slots.selected_files(data))
	
	menu_items = _get_valid_items(selected_files)
	if menu_items.is_empty():
		return
	PopupWrapper.ContextPlugin.create_items(self, data, menu_items, _callback)


func _callback(data, popup_path:String) -> void:
	var selected_files:Array = Array(PopupWrapper.Slots.selected_files(data))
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
