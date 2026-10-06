
const PopupHelper = UtilR.Nodes.Popups.PathHelper
const Param = PopupHelper.ParamKeys
const UString = preload("res://addons/addon_lib/brohd/alib_runtime/utils/u_string.gd")
const Options = preload("res://addons/addon_lib/brohd/alib_runtime/popup_menu/popup_options.gd")
const UFile = preload("uid://bl33psa06nv1e") #! resolve ALibRuntime.Utils.UFile.Methods

const UID_TO_PATH = "File Path/UID to Path"
const UID_COMMENT = "File Path/Add #script.gd"
const PATH_TO_UID = "File Path/Path to UID"
const PATH_TO_UID_COM = "File Path/Path to UID + #"

const STD_META = {Param.PRIORITY: 30}

enum PathType {
	NONE,
	PATH,
	UID,
	BOTH
}

static func get_valid_items(script_editor) -> Dictionary:
	var sel = ContextMenuSingleton.get_script_editor_selection(script_editor)
	var line_data = sel.get_line_data()
	if line_data.is_empty():
		return {}
	
	var path_type = _check_for_paths(script_editor, line_data) as PathType
	if path_type == PathType.NONE:
		return {}
	
	var options = Options.new()
	if path_type == PathType.BOTH or path_type == PathType.UID:
		options.add_option(UID_TO_PATH, _uid_to_path.bind(line_data), null, STD_META)
		options.add_option(UID_COMMENT, _add_comments.bind(line_data), null, STD_META)
	elif path_type == PathType.BOTH or path_type == PathType.PATH:
		options.add_option(PATH_TO_UID, _path_to_uid.bind(line_data), null, STD_META)
		options.add_option(PATH_TO_UID_COM, _path_to_uid.bind(line_data, true), null, STD_META)
	
	return options.get_options()


static func _check_for_paths(_se:CodeEdit, line_data:Dictionary) -> PathType:
	var has_path = false
	var has_uid = false
	for line in line_data.values():
		var string_map = UString.get_string_map(line, UString.StringMap.Mode.STRING)
		var strings = string_map.get_strings()
		for s in strings:
			
			var path = _ensure_absolute_path(s)
			if UFile.file_exists(path):
				if path.begins_with("res://"):
					has_path = true
				elif path.begins_with(UFile._UID):
					has_uid = true
	
	if has_path and has_uid:
		return PathType.BOTH
	elif has_path:
		return PathType.PATH
	elif has_uid:
		return PathType.UID
	else:
		return PathType.NONE

static func _path_to_uid(se:CodeEdit, line_data:Dictionary, comment:bool=false):
	_process_strings(se, line_data, _convert_path_to_uid.bind(comment))

static func _convert_path_to_uid(line:String, string:String, comment:=false):
	var path = _ensure_absolute_path(string)
	if not path.begins_with("res://"):
		return line
	if UFile.file_exists(path):
		var uid = UFile.path_to_uid(path)
		if uid == UFile._UID_INVALID:
			return line
		line = line.replace(string, uid)
		if comment:
			line = _add_comment_to_line(line, path)
	return line


static func _uid_to_path(se:CodeEdit, line_data:Dictionary):
	_process_strings(se, line_data, _convert_uid_to_path)

static func _convert_uid_to_path(line:String, uid:String):
	if not uid.begins_with(UFile._UID):
		return line
	if UFile.file_exists(uid):
		var path = UFile.uid_to_path(uid)
		line = line.replace(uid, path)
	return line


static func _add_comments(se:CodeEdit, line_data:Dictionary):
	_process_strings(se, line_data, _add_comment)

static func _add_comment(line:String, string:String):
	if not string.begins_with(UFile._UID):
		return line
	if not UFile.file_exists(string):
		return line
	var path = UFile.uid_to_path(string)
	return _add_comment_to_line(line, path)
	

static func _add_comment_to_line(line:String, path:String):
	return line + " # %s" % path.get_file()


static func _process_strings(se:CodeEdit, line_data:Dictionary, action:Callable):
	var do_action = false
	for line_number in line_data.keys():
		var line = line_data[line_number]
		var string_map = UString.get_string_map(line, UString.StringMap.Mode.STRING)
		var strings = string_map.get_strings()
		for string in strings:
			var result = action.call(line, string)
			if result and result != line:
				if not do_action:
					do_action = true
					se.start_action(TextEdit.ACTION_TYPING)
				line = result
				se.set_line(line_number, line)
	
	if do_action:
		se.end_action()


static func _ensure_absolute_path(path:String):
	if path.is_absolute_path():
		return path
	var current_script = ScriptEditorRef.get_current_script()
	var script_path = current_script.resource_path
	var base_dir = script_path.get_base_dir()
	return base_dir.path_join(path)
