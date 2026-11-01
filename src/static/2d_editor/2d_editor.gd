extends "res://addons/_lib/popup_wrapper/src/context_menu.gd" #! ext PopupWrapper.ContextMenu

const SLOT = EditorContextMenuPlugin.CONTEXT_SLOT_2D_EDITOR

const PopupHelper = UtilR.Nodes.PopupMenus.PathHelper
const Params = PopupHelper.ParamKeys

var menu_items = {}

func _get_menu_options(data) -> void:
	menu_items.clear()
	#var canvas_item = Engine.get_main_loop().root.get_node(paths[0]); # Gets node in array
	var node_paths:Array = Array(PopupWrapper.Slots.hovered_node_paths(data))
	menu_items = _get_valid_items(node_paths)
	if menu_items.is_empty():
		return
	PopupWrapper.ContextPlugin.create_items(self, data, menu_items, _callback)


func _callback(data, popup_path:String) -> void:
	var nodes:Array = PopupWrapper.Slots.hovered_nodes(data)
	var final_array = []
	for node in nodes:
		if node is String:
			var node_ref = Engine.get_main_loop().root.get_node(node)
			final_array.append(node_ref)
		else:
			final_array.append(node)
	
	var selected = menu_items.get(popup_path)
	if Params.CALLABLE in selected:
		var callable = selected.get(Params.CALLABLE)
		callable.call(final_array)
	else:
		print("Could not find callable: %s" % popup_path)


func _get_valid_items(node_paths:Array) -> Dictionary:
	var valid_items = {}
	var context_scripts = [
		
	]
	
	for script in context_scripts:
		var script_items = script.get_valid_items(node_paths)
		if script_items is Dictionary:
			valid_items.merge(script_items)
	
	return valid_items
