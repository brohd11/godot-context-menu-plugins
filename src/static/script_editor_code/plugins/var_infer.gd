
const Param = PopupWrapper.ItemParams
const Options = preload("res://addons/addon_lib/brohd/alib_runtime/popup_menu/popup_options.gd")

const EditorGDScriptParser = preload("uid://t2dewmuth0sy") #! resolve ALibEditor.Singleton.EditorGDScriptParser
const GDScriptParser = EditorGDScriptParser.GDScriptParser
const VarInsertType = preload("uid://ci11vn1timw1r") #! resolve ALibEditor.Utils.UGDScript.VarInsertType

static var type_hint_regex:RegEx

static func get_valid_items(script_editor:CodeEdit) -> Dictionary:
	var sel:ContextMenuSingleton.Selection = ContextMenuSingleton.get_script_editor_selection(script_editor)
	var line_data:Dictionary = sel.get_line_data()
	if line_data.is_empty():
		return {}
	
	var parser = EditorGDScriptParser.get_parser()
	var code_edit_parser = parser.get_code_edit_parser()
	var untyped_line_data:Dictionary = {}
	var line_idxes:Array = line_data.keys()
	for i:int in line_idxes:
		var line_type_data = VarInsertType.check_type_in_line(code_edit_parser, i)
		if line_type_data:
			untyped_line_data[i] = line_type_data
	
	#print(untyped_line_data)
	var options:Options = Options.new()
	if not untyped_line_data.is_empty():
		options.add_option("Infer Type", _infer_type.bind(untyped_line_data))
	
	return options.get_options()


static func _infer_type(script_editor:CodeEdit, untyped_line_data:Dictionary):
	var parser:GDScriptParser = EditorGDScriptParser.get_parser()
	VarInsertType.insert_types(parser, script_editor, untyped_line_data)
	
