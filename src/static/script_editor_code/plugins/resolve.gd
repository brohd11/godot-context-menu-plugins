const PopupHelper = UtilR.Nodes.Popups.PathHelper
const Param = PopupHelper.ParamKeys
const Options = preload("res://addons/addon_lib/brohd/alib_runtime/popup_menu/popup_options.gd")

const UString = preload("res://addons/addon_lib/brohd/alib_runtime/utils/u_string.gd")
const MemberParse = preload("uid://ccgs5uvjcchb1") #! resolve GDScriptParser.MemberParse
const UFile = preload("uid://bl33psa06nv1e") #! resolve ALibRuntime.Utils.UFile.Methods
const UClassDetail = preload("res://addons/addon_lib/brohd/alib_editor/utils/src/u_class_detail.gd")
const UGDScript = preload("res://addons/addon_lib/brohd/alib_editor/utils/src/u_gdscript.gd")

const USE_SIMPLE_TOKENS = false
const MAX_LINES = 500

const PRIORITY = 25

enum AliasMode {
	NONE,
	SCRIPT,
	DEEP
}

static func get_valid_items(script_editor:CodeEdit) -> Dictionary:
	var sel = ContextMenuSingleton.get_script_editor_selection(script_editor)
	var line_data = sel.get_line_data()
	if line_data.is_empty():
		return {}
	
	var lines = line_data.values()
	var options = Options.new()
	var has_global = _has_global(script_editor, lines)
	if has_global:
		options.add_option("Resolve/Find Const in Script", _resolve_class.bind(line_data, AliasMode.SCRIPT), null, {Param.PRIORITY: PRIORITY})
		options.add_option("Resolve/To Preload", _resolve_class.bind(line_data, AliasMode.NONE), null, {Param.PRIORITY: PRIORITY})
		options.add_option("Resolve/Search Classes For Const", _resolve_class.bind(line_data, AliasMode.DEEP), null, {Param.PRIORITY: PRIORITY})
	
	if _has_const(script_editor, lines):
		if has_global:
			options.add_separator("Const", "Resolve", PRIORITY + 1)
		options.add_option("Resolve/Const to Value", _resolve_const.bind(line_data), null, {Param.PRIORITY: PRIORITY + 2})
	
	return options.get_options()


static func _has_const(_script_editor:CodeEdit, lines:Array):
	for line in lines:
		var stripped = line.strip_edges()
		if not stripped.begins_with("const"):
			continue
		var const_data = MemberParse.get_var_or_const_info(stripped)
		if const_data == null:
			continue
		#if UFile.file_exists(const_data[1]):
			#continue
		return true
	return false

static func _has_global(_script_editor:CodeEdit, lines:Array):
	for line in lines:
		if USE_SIMPLE_TOKENS:
			var words = UString.Token.strip_symbols(line)
			for word in words:
				if UClassDetail.get_global_class_path(word) == "":
					continue
				return true
		else:
			var current_script = ContextMenuSingleton.get_current_script()
			var script_preloads = UClassDetail.script_get_preloads(current_script)
			var code = line.get_slice("#", 0)
			var tokens = ContextMenuSingleton.get_tokens(code)
			for tok in tokens.tokens:
				var front = UString.get_member_access_front(tok)
				if UClassDetail.get_global_class_path(front) == "" and not front in script_preloads:
					continue
				return true
	return false


static func _resolve_const(script_editor:CodeEdit, line_data):
	for line_number in line_data.keys():
		var line = line_data[line_number]
		var stripped = line.strip_edges()
		stripped = UString.strip_comment(stripped)
		if not stripped.begins_with("const"):
			continue
		var const_data = MemberParse.get_var_or_const_info(stripped)
		if const_data == null:
			continue
		var type_path = const_data[2]
		if not UFile.file_exists(type_path):
			var value_string = _get_const_value_string(type_path)
			if value_string is String:
				if value_string == "":
					continue
				var new_line = line.replace(type_path, value_string)
				script_editor.set_line(line_number, new_line)
		elif type_path.ends_with(".gd"):
			var script = load(type_path)
			
			var code_lines = script.source_code.split("\n")
			script_editor.start_action(TextEdit.ACTION_TYPING)
			script_editor.insert_line_at(line_number, "# resolved const -> class")
			line_number += 1
			script_editor.set_line(line_number, "#" + line)
			#script_editor.insert_line_at(script_editor.get_line_count() - 1, "")
			line_number += 1
			#script_editor.insert_line_at(line, "")
			script_editor.insert_line_at(line_number, "class %s:" % const_data[0])
			line_number += 1
			var has_valid_code = false
			for i in range(code_lines.size()):
				var code_line = code_lines[i]
				if not has_valid_code and UString.strip_comment(code_line).strip_edges() != "":
					has_valid_code = true
				script_editor.insert_line_at(line_number, "\t" + code_line)
				line_number += 1
			script_editor.end_action()
			
			if line_data.size() > 1:
				print("Can only resolve one class at a time.")
			return
			
			#var code_lines = script.source_code.split("\n")
			#script_editor.start_action(TextEdit.ACTION_TYPING)
			#script_editor.set_line(line_number, "#" + line)
			##script_editor.insert_line_at(script_editor.get_line_count() - 1, "")
			#script_editor.insert_line_at(script_editor.get_line_count() - 1, "# resolved const -> class")
			##script_editor.insert_line_at(script_editor.get_line_count() - 1, "")
			#script_editor.insert_line_at(script_editor.get_line_count() - 1, "class %s:" % const_data[0])
			#var has_valid_code = false
			#for i in range(code_lines.size()):
				#var code_line = code_lines[i]
				#if not has_valid_code and UString.strip_comment(code_line).strip_edges() != "":
					#has_valid_code = true
				#script_editor.insert_line_at(script_editor.get_line_count() - 1, "\t" + code_line)
			#script_editor.end_action()


static func _resolve_class(script_editor:CodeEdit, line_data:Dictionary, alias_mode:AliasMode):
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
		
		var current_line_const:String = ""
		var const_data = MemberParse.get_var_or_const_info(code.strip_edges())
		if const_data != null:
			current_line_const = const_data[0]
		
		if current_line_const != "": #^c if is const, sanitize
			code = code.replace( "const " + current_line_const, "__PLACEHOLDER__")
		
		var tokens = ContextMenuSingleton.get_tokens(code)
		var current_script = ContextMenuSingleton.get_current_script()
		var script_preloads = UClassDetail.script_get_preloads(current_script)
		var preload_scripts = script_preloads.values()
		var global_in_line = UGDScript.get_scripts_in_line(current_script, code, tokens)
		for tok in global_in_line.keys():
			var new_line = code
			var new_path:String = ""
			var suffix:String = ""
			
			if alias_mode != AliasMode.NONE:
				var script_data = UGDScript.get_access_path_scripts(current_script, tok)
				var script_paths = script_data.keys()
				script_paths.reverse()
				for script_path in script_paths:
					var script = load(script_path)
					if script in preload_scripts:
						var const_name = script_preloads.find_key(script)
						if const_name == null: continue
						if const_name == current_line_const: # if trying to resolve this constant and script matches, skip to next part for alias
							#break # break will stop
							continue
						new_path = const_name
						suffix = script_data[script_path].get("suffix", "")
						break
					else: # check if the script is nested in somewhere in the current script. This could be problematic.
						if alias_mode == AliasMode.SCRIPT:
							continue
						var alias = UClassDetail.script_get_member_by_value(current_script, script, true)
						if alias != null:
							new_path = alias
							suffix = script_data[script_path].get("suffix", "")
							break
			
			var data = global_in_line[tok]
			if new_path == "":
				new_path = data.get("preload_path") # this includes the suffix. If context can be included, choose this or string path?
			
			if suffix != "":
				new_path += "." + suffix
			
			new_line = new_line.replace(tok, new_path)
			if new_line != code:
				if not do_action:
					do_action = true
					script_editor.start_action(TextEdit.ACTION_TYPING)
				code = new_line
		
		# tokens done
		if current_line_const != "":
			code = code.replace("__PLACEHOLDER__", "const " + current_line_const)
		
		if do_action:
			line = code + comment
			script_editor.set_line(line_number, line)
	
	if do_action:
		script_editor.end_action()


static func _get_const_value_string(member_access_path:String):
	var current_script = EditorInterface.get_script_editor().get_current_script()
	var value = UClassDetail.get_member_info_by_path(current_script, member_access_path)
	if value == null:
		return ""
	if value is GDScript:
		return value
		#return UGDScript.resolve_global_script(member_access_path)
	if value is String:
		return '"%s"' % value
	return str(value)
