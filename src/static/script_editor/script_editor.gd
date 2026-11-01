extends "res://addons/_lib/popup_wrapper/src/context_menu.gd" #! ext PopupWrapper.ContextMenu

const SLOT = EditorContextMenuPlugin.CONTEXT_SLOT_SCRIPT_EDITOR

const PopupHelper = UtilR.Nodes.PopupMenus.PathHelper
const Params = PopupHelper.ParamKeys

var menu_items = {}

func _get_menu_options(data) -> void:
	menu_items.clear()
	if PopupWrapper.Slots.selected_resource(data) == null: # docs pages have no resource
		return
	var script_path:String = PopupWrapper.Slots.path(data)
	menu_items = _get_valid_items(script_path)
	if menu_items.is_empty():
		return
	PopupWrapper.ContextPlugin.create_items(self, data, menu_items, _callback)


func _callback(data, popup_path:String) -> void:
	var script = PopupWrapper.Slots.selected_resource(data)
	
	var selected = menu_items.get(popup_path)
	if Params.CALLABLE in selected:
		var callable = selected.get(Params.CALLABLE)
		callable.call(script)
	else:
		print("Could not find callable: %s" % popup_path)


func _get_valid_items(script_path:String) -> Dictionary:
	var valid_items = {}
	var context_scripts = [
		
	]
	
	for script in context_scripts:
		var script_items = script.get_valid_items(script_path)
		if script_items is Dictionary:
			valid_items.merge(script_items)
	
	return valid_items
