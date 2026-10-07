
const PopupHelper = UtilR.Nodes.PopupMenus.PathHelper

static func get_valid_items(script_editor:CodeEdit):
	var selected_text = script_editor.get_selected_text()
	if not selected_text.is_valid_ascii_identifier():
		return {}
	
	var current_script = EditorInterface.get_script_editor().get_current_script()
	var methods = current_script.get_script_method_list()
	for data in methods:
		var _name = data.get("name")
		if _name == selected_text:
			return {}
	
	return {"Generate/Func": {PopupHelper.ParamKeys.CALLABLE: _generate_func}}

static func _generate_func(script_editor:CodeEdit):
	
	var func_text = "\nfunc %s() -> void:\n\tpass" % script_editor.get_selected_text()
	script_editor.insert_text(func_text, script_editor.get_line_count() - 1, 0)
