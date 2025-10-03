#! remote
extends EditorContextMenuPlugin

const SLOT = EditorContextMenuPlugin.CONTEXT_SLOT_2D_EDITOR

const Params = PopupWrapper.ItemParams

var menu_items = {}

func _popup_menu(paths: PackedStringArray) -> void:
	menu_items.clear()
	#var canvas_item = Engine.get_main_loop().root.get_node(paths[0]); # Gets node in array
	var node_paths:Array = paths
	menu_items = _get_valid_items(node_paths)
	if menu_items.is_empty():
		return
	PopupWrapper.create_context_plugin_items(self, node_paths, menu_items, _callback)


func _callback(nodes:Array, popup_path:String) -> void:
	var final_array = []
	for node in nodes:
		if node is String:
			var node_ref = Engine.get_main_loop().root.get_node(node)
			final_array.append(node_ref)
		else:
			final_array.append(node)
	
	var selected = menu_items.get(popup_path)
	if Params.CALLABLE_KEY in selected:
		var callable = selected.get(Params.CALLABLE_KEY)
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
