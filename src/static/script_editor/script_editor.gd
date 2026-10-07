#! remote
extends EditorContextMenuPlugin

const SLOT = EditorContextMenuPlugin.CONTEXT_SLOT_SCRIPT_EDITOR

const PopupHelper = UtilR.Nodes.PopupMenus.PathHelper
const Params = PopupHelper.ParamKeys

var menu_items = {}

func _popup_menu(paths: PackedStringArray) -> void:
	menu_items.clear()
	if paths.is_empty():
		#print(paths)
		return
	var script_path:String = paths[0]
	menu_items = _get_valid_items(script_path)
	if menu_items.is_empty():
		return
	PopupWrapper.ContextPlugin.create_items(self, script_path, menu_items, _callback)


func _callback(script:Variant, popup_path:String) -> void:
	if script is String: # for script editor, convert path to script
		script = load(script)
	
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
