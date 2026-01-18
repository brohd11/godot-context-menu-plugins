const Param = PopupWrapper.ItemParams
const Options = preload("res://addons/addon_lib/brohd/alib_runtime/popup_menu/popup_options.gd")

const UString = ALibRuntime.Utils.UString
const UFile = ALibRuntime.Utils.UFile
const UClassDetail = ALibEditor.Utils.UClassDetail
const UGDScript = ALibEditor.Utils.UGDScript

const USE_SIMPLE_TOKENS = false
const MAX_LINES = 500

static func get_valid_items(script_editor:CodeEdit) -> Dictionary:
	var sel = ContextMenuSingleton.get_script_editor_selection(script_editor)
	var line_data = sel.get_line_data()
	if line_data.is_empty():
		return {}
	
	var lines = line_data.values()
	var options = Options.new()
	if _has_global(script_editor, lines):
		options.add_option("Resolve/Global", _resolve_global.bind(line_data))
	
	if _has_const(script_editor, lines):
		options.add_option("Resolve/Const", _resolve_const.bind(line_data))
	
	return options.get_options()


static func _has_const(script_editor:CodeEdit, lines:Array):
	for line in lines:
		var stripped = line.strip_edges()
		if not stripped.begins_with("const"):
			continue
		var const_data = UString.get_const_name_and_type_in_line(stripped)
		if const_data == null:
			continue
		if UFile.file_exists(const_data[1]):
			continue
		return true
	return false

static func _has_global(script_editor:CodeEdit, lines:Array):
	for line in lines:
		if USE_SIMPLE_TOKENS:
			var words = UString.Token.strip_symbols(line)
			for word in words:
				if UClassDetail.get_global_class_path(word) == "":
					continue
				return true
		else:
			var code = line.get_slice("#", 0)
			var tokens = ContextMenuSingleton.get_tokens(code)
			for tok in tokens.tokens:
				var front = UString.get_member_access_front(tok)
				if UClassDetail.get_global_class_path(front) == "":
					continue
				return true
	return false

static func _resolve_const(script_editor:CodeEdit, line_data):
	for line_number in line_data.keys():
		var line = line_data[line_number]
		var stripped = line.strip_edges()
		if not stripped.begins_with("const"):
			continue
		var const_data = UString.get_const_name_and_type_in_line(stripped)
		if const_data == null:
			continue
		var type_path = const_data[1]
		if UFile.file_exists(type_path):
			continue
		var value_string = _get_const_value_string(type_path)
		if value_string == "":
			continue
		var new_line = line.replace(type_path, value_string)
		script_editor.set_line(line_number, new_line)


static func _resolve_global(script_editor:CodeEdit, line_data:Dictionary):
	var do_action = false
	for line_number in line_data.keys():
		var line = line_data[line_number]
		var string_map = UString.get_string_map(line, UString.StringMap.Mode.STRING)
		var comment_idx = string_map.get_comment_index()
		var code = line
		var comment = ""
		if comment_idx > -1:
			code = line.substr(0, comment_idx)
			comment = line.substr(comment_idx)
		
		var tokens = ContextMenuSingleton.get_tokens(code)
		var line_check = UGDScript.resolve_global_script(code, tokens)
		if line_check != "" and line_check != code:
			if not do_action:
				do_action = true
				script_editor.start_action(TextEdit.ACTION_TYPING)
			line = line_check + comment
			script_editor.set_line(line_number, line)
	
	if do_action:
		script_editor.end_action()


static func _get_const_value_string(member_access_path:String):
	var current_script = EditorInterface.get_script_editor().get_current_script()
	var value = UClassDetail.get_member_info_by_path(current_script, member_access_path)
	if value == null:
		return ""
	if value is GDScript:
		return UGDScript.resolve_global_script(member_access_path)
	if value is String:
		return '"%s"' % value
	return str(value)
