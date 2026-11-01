extends "res://addons/_lib/popup_wrapper/src/context_menu.gd" #! ext PopupWrapper.ContextMenu

const SLOT = EditorContextMenuPlugin.CONTEXT_SLOT_SCRIPT_EDITOR_CODE

const PopupHelper = UtilR.Nodes.PopupMenus.PathHelper
const Params = PopupHelper.ParamKeys

const Generate = preload("uid://ctkgimab2nciy") # generate.gd
const PathUid = preload("uid://duajinoatt0af") # path_uid.gd
const Snippets = preload("uid://d0bj4y16jdp24") # snippets.gd
const Resolve = preload("uid://bg41435ppjo5j") # resolve.gd
const Strings = preload("uid://d27gcyq5k0p0k") # string.gd
const Colors = preload("uid://jgeu27xj8ewy") # colors.gd

var menu_items = {}

func _get_menu_options(data) -> void:
	menu_items.clear()
	var script_edit:CodeEdit = PopupWrapper.Slots.code_edit(data)
	menu_items = _get_valid_items(script_edit)
	if menu_items.is_empty():
		return
	PopupWrapper.ContextPlugin.create_items(self, data, menu_items, _callback)


func _callback(data, popup_path:String) -> void:
	var script_editor:CodeEdit = PopupWrapper.Slots.code_edit(data)
	var selected:Dictionary = menu_items.get(popup_path, {})
	if Params.CALLABLE in selected:
		var callable = selected.get(Params.CALLABLE) as Callable
		callable.call(script_editor)
	else:
		#print("Could not find callable: %s" % popup_path)
		pass # this could be null if multiple signals hooked up


func _get_valid_items(script_editor:CodeEdit) -> Dictionary:
	var valid_items:Dictionary = {}
	var context_scripts:Array = [
		Generate,
		PathUid,
		Snippets,
		Resolve,
		Strings,
		Colors,
	]
	
	for script in context_scripts:
		var script_items = script.get_valid_items(script_editor)
		if script_items is Dictionary:
			valid_items.merge(script_items)
	
	return valid_items
