extends "res://addons/_lib/popup_wrapper/src/context_menu.gd" #! ext PopupWrapper.ContextMenu

const SLOT = EditorContextMenuPlugin.CONTEXT_SLOT_SCRIPT_EDITOR_CODE

const PopupHelper = UtilR.Nodes.PopupMenus.PathHelper

const EditorGDScriptParser = preload("uid://t2dewmuth0sy") #! resolve EditorParser.EditorGDScriptParser
const UString = preload("uid://cwootkivqiwq1") #! resolve ALibRuntime.Utils.UString
const MemberParse = preload("uid://ccgs5uvjcchb1") #! resolve GDScriptParser.MemberParse
const UFile = preload("uid://bl33psa06nv1e") #! resolve ALibRuntime.Utils.UFile.Methods
const UGDScript = preload("uid://dpa8eyss8m0xx") #! resolve ALibEditor.Utils.UGDScript
const Options = preload("uid://dxdxq2n3imf4q") #! resolve UtilR.Nodes.PopupMenus.Options
const NUCodeEdit = preload("uid://ionhj6gs6txf") #! resolve ALibRuntime.NodeUtils.NUCodeEdit
const StringParse = preload("uid://dy6347rrua78w") #! resolve NUCodeEdit.StringParse
const HLInfo = preload("uid://cfbf3hc1q2j3f") #! resolve SyntaxPlusSingleton.HLInfo

const PREFIX = "#!"
const TAG = "resolve"
const EXT_TAG = "ext"

const POPUP_MENU = "Resolve Tag/"

const ADD_TAG_PATH = POPUP_MENU + "Add Tag"
const ADD_TAG_UID_PATH = ADD_TAG_PATH + " [UID]"
const RESOLVE_PATH = POPUP_MENU + "Resolve Tagged Class"
const RESOLVE_UID_PATH = RESOLVE_PATH + " [UID]"

const EXT_POPUP_MENU = "Extends/"
const RESOLVE_EXT = EXT_POPUP_MENU + "Resolve"
const RESOLVE_EXT_AND_TAG = EXT_POPUP_MENU + "Resolve and Tag"

const STD_META = {PopupHelper.ParamKeys.PRIORITY: 15}

var code_completion:EditorCodeCompletion


func _init() -> void:
	SyntaxPlusSingleton.register_highlight_callable(PREFIX, TAG, _syntax_callable, SyntaxPlusSingleton.CallableLocation.END)
	SyntaxPlusSingleton.register_highlight_callable(PREFIX, EXT_TAG, _syntax_callable, SyntaxPlusSingleton.CallableLocation.END)
	EditorCodeCompletion.register_tag_static(PREFIX, TAG, EditorCodeCompletion.TagLocation.END)
	EditorCodeCompletion.register_tag_static(PREFIX, EXT_TAG, EditorCodeCompletion.TagLocation.END)
	code_completion = CodeCompletion.new()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		SyntaxPlusSingleton.unregister_highlight_callable(PREFIX, TAG)
		SyntaxPlusSingleton.unregister_highlight_callable(PREFIX, EXT_TAG)
		EditorCodeCompletion.unregister_tag_static(PREFIX, TAG, EditorCodeCompletion.TagLocation.END)
		EditorCodeCompletion.unregister_tag_static(PREFIX, EXT_TAG, EditorCodeCompletion.TagLocation.END)
		if is_instance_valid(code_completion):
			code_completion.clean_up()


func _syntax_callable(_script_editor:CodeEdit, current_line_text:String, line_idx:int, comment_tag_idx:int) -> Dictionary:
	var current_script = ScriptEditorRef.get_current_script()
	if not current_script:
		return {}
	
	var parser:GDScriptParser = EditorGDScriptParser.get_parser(current_script.resource_path)
	if not is_instance_valid(parser):
		return {}
	var current_class:String = parser.get_class_at_line(line_idx)
	var current_class_obj:Variant = parser.get_class_object(current_class)
	if not is_instance_valid(current_class_obj):
		return {}
	
	var hl_info:Dictionary = {}
	var comment:String = current_line_text.substr(comment_tag_idx)
	var tag:String = EXT_TAG if Utils.comment_begins_with_tag(comment, EXT_TAG) else TAG
	var tag_end_idx:int = HLInfo.get_tag_end_index(PREFIX, tag, comment)
	if tag_end_idx == -1:
		return hl_info
	hl_info.merge(HLInfo.highlight_prefix(PREFIX, comment))
	hl_info.merge(HLInfo.highlight_tag(tag, comment))
	
	var class_path_data:Dictionary = Utils.get_class_path_from_comment(comment, tag)
	
	var class_start_idx:int = class_path_data.get(Keys.START_IDX)
	var class_path:String = class_path_data.get(Keys.TEXT)
	var current_class_path:String = current_class_obj.get_script_class_path()
	if tag == EXT_TAG:
		current_class_path = Utils.uid_class_path_to_path(current_class_obj.extended)
	current_class_path = UString.unquote(current_class_path)
	hl_info.merge(HLInfo.check_const_path(class_path, current_class_path, class_start_idx))
	return hl_info


func _get_menu_options(data) -> void:
	var script_editor:CodeEdit = PopupWrapper.Slots.code_edit(data)
	
	var sel:ContextMenuSingleton.Selection = ContextMenuSingleton.get_script_editor_selection(script_editor)
	var line_data:Dictionary = sel.get_line_data()
	if line_data.is_empty():
		return
	
	var string_parse:StringParse = StringParse.new(script_editor)
	
	var has_const:bool = false
	var has_valid:bool = false
	var has_extends:bool = false
	var has_extends_target:bool = false

	var idxes = line_data.keys()
	if idxes.is_empty():
		return
	var is_first = true
	for line_idx:int in idxes:
		var line_text_data:Dictionary = string_parse.get_line_data(line_idx)
		var code:String = line_text_data.get("code", "")
		var comment:String = line_text_data.get("comment", "")
		if is_first:
			is_first = false
			if code.begins_with("class_name") or code.begins_with("extends"):
				has_extends = true
				has_extends_target = not Utils.get_extends_data(code).is_empty()
				if comment != "" and Utils.comment_begins_with_tag(comment, EXT_TAG):
					has_valid = true
				break

		if comment != "":
			if Utils.comment_begins_with_tag(comment):
				has_valid = true
				continue # continue to not register const
		
		var code_stripped:String = code.strip_edges()
		if code_stripped.begins_with("const"):
			var const_info:Variant = MemberParse.get_var_or_const_info(code_stripped, false)
			if const_info != null:
				var const_val:String = const_info[2]
				if not const_val.begins_with("preload"):
					has_const = true
		
		if has_const and has_valid:
			break
	
	if has_extends and not has_extends_target:
		return
	if not has_extends and not (has_valid or has_const):
		return
	
	var options:Options = Options.new()
	if has_extends:
		if has_valid:
			options.add_option(RESOLVE_EXT, null, null, STD_META)
		else:
			options.add_option(RESOLVE_EXT_AND_TAG, null, null, STD_META)
	else:
		if has_valid:
			options.add_option(RESOLVE_UID_PATH, null, null, STD_META)
			options.add_option(RESOLVE_PATH, null, null, STD_META)
		if has_const:
			options.add_option(ADD_TAG_UID_PATH, null, null, STD_META)
			options.add_option(ADD_TAG_PATH, null, null, STD_META)
		
	
	var final_options:Dictionary = options.get_options()
	if not final_options.is_empty():
		PopupWrapper.ContextPlugin.create_items(self, data, final_options, _callback.bind(line_data))


func _callback(data, option_path:String, line_data:Dictionary) -> void:
	var script_editor:CodeEdit = PopupWrapper.Slots.code_edit(data)
	if option_path == (RESOLVE_EXT):
		_resolve_extends_tag(script_editor, line_data)
	elif option_path == (RESOLVE_EXT_AND_TAG):
		_add_extends_tag(script_editor, line_data)
	elif option_path.begins_with(RESOLVE_PATH):
		_resolve_tag(script_editor, line_data, option_path.ends_with("[UID]"))
	elif option_path.begins_with(ADD_TAG_PATH):
		_add_tag(script_editor, line_data, option_path.ends_with("[UID]"))


func _resolve_tag(script_editor:CodeEdit, line_data:Dictionary, uid:bool) -> void:
	var current_parser:GDScriptParser = EditorGDScriptParser.get_parser()
	var action_started:bool = false
	var string_parse:StringParse = StringParse.new(script_editor)
	for line_idx:int in line_data.keys():
		var line_text_data:Dictionary = string_parse.get_line_data(line_idx)
		var comment:String = line_text_data.get("comment", "")
		if comment == "":
			continue
		if not Utils.comment_begins_with_tag(comment):
			continue
		var class_path_data:Dictionary = Utils.get_class_path_from_comment(comment)
		if class_path_data.is_empty():
			continue
		
		var code:String = line_text_data.get("code")
		var eq_idx:int = code.find("=")
		if eq_idx == -1:
			continue
		
		var class_path:String = class_path_data.get(Keys.TEXT)
		var resolved_class_path:String = current_parser.resolve_expression_to_type(class_path, line_idx)
		if not MemberParse.is_absolute_path(resolved_class_path):
			continue
		
		var preload_str:String = _get_preload_string(resolved_class_path, uid)
		
		var declaration_symbol:String = code.substr(0, eq_idx).strip_edges(false)
		var new_text:String = declaration_symbol + " = " + preload_str + " " + comment
		if not action_started:
			action_started = true
			script_editor.start_action(TextEdit.ACTION_TYPING)
		
		script_editor.set_line(line_idx, new_text)
	
	if action_started:
		script_editor.end_action()


func _add_tag(script_editor:CodeEdit, line_data:Dictionary, uid:bool) -> void:
	var current_parser:GDScriptParser = EditorGDScriptParser.get_parser()
	var string_parse:StringParse = StringParse.new(script_editor)
	var action_started:bool = false
	for line_idx:int in line_data.keys():
		var line_text_data:Dictionary = string_parse.get_line_data(line_idx)
		var comment:String = line_text_data.get("comment", "")
		if Utils.comment_begins_with_tag(comment):
			continue
		
		var code:String = line_text_data.get("code")
		var indent_str:String = code.substr(0, code.find("const "))
		var code_stripped:String = code.strip_edges()
		
		var const_info:Variant = MemberParse.get_var_or_const_info(code_stripped, false)
		if const_info == null:
			continue
		var const_name:String = const_info[0] # name
		var const_dec_text:String = const_info[2] # assignment
		var resolved_val:String = current_parser.resolve_expression_to_type(const_name, line_idx)
		if not MemberParse.is_absolute_path(resolved_val):
			continue
		
		var preload_str:String = _get_preload_string(resolved_val, uid)
		var new_text:String = indent_str + "const " + const_name + " = " + preload_str
		new_text = new_text + " " + " ".join([PREFIX, TAG, const_dec_text, comment]).strip_edges(false)
		
		if not action_started:
			action_started = true
			script_editor.start_action(TextEdit.ACTION_TYPING)
		
		script_editor.set_line(line_idx, new_text)
	
	if action_started:
		script_editor.end_action()
#region Extends

func _resolve_extends_tag(script_editor:CodeEdit, line_data:Dictionary) -> void:
	var line_idx:int = line_data.keys()[0]
	var line_text_data:Dictionary = StringParse.new(script_editor).get_line_data(line_idx)
	var comment:String = line_text_data.get("comment", "")
	var class_path_data:Dictionary = Utils.get_class_path_from_comment(comment, EXT_TAG)
	if class_path_data.is_empty():
		return

	var extends_data:Dictionary = Utils.get_extends_data(line_text_data.get("code", ""))
	if extends_data.is_empty():
		return
	var current_parser:GDScriptParser = EditorGDScriptParser.get_parser()
	if not is_instance_valid(current_parser):
		return
	var class_path:String = class_path_data.get(Keys.TEXT)
	var resolved_class_path:String = current_parser.resolve_expression_to_type(class_path, line_idx)
	if not MemberParse.is_absolute_path(resolved_class_path):
		return

	var declaration:String = extends_data.get(Keys.DECLARATION)
	var new_text:String = declaration + " " + _get_extends_string(resolved_class_path)
	new_text += " " + comment
	if new_text == script_editor.get_line(line_idx):
		return
	script_editor.start_action(TextEdit.ACTION_TYPING)
	script_editor.set_line(line_idx, new_text)
	script_editor.end_action()


func _add_extends_tag(script_editor:CodeEdit, line_data:Dictionary) -> void:
	var line_idx:int = line_data.keys()[0]
	var line_text_data:Dictionary = StringParse.new(script_editor).get_line_data(line_idx)
	var comment:String = line_text_data.get("comment", "")
	if Utils.comment_begins_with_tag(comment, EXT_TAG):
		return

	var extends_data:Dictionary = Utils.get_extends_data(line_text_data.get("code", ""))
	if extends_data.is_empty():
		return
	var current_parser:GDScriptParser = EditorGDScriptParser.get_parser()
	if not is_instance_valid(current_parser):
		return
	var class_path:String = extends_data.get(Keys.TEXT)
	var resolved_class_path:String = current_parser.resolve_expression_to_type(class_path, line_idx)
	if not MemberParse.is_absolute_path(resolved_class_path):
		return

	var declaration:String = extends_data.get(Keys.DECLARATION)
	var new_text:String = declaration + " " + _get_extends_string(resolved_class_path)
	new_text += " " + " ".join([PREFIX, EXT_TAG, class_path, comment]).strip_edges(false)
	script_editor.start_action(TextEdit.ACTION_TYPING)
	script_editor.set_line(line_idx, new_text)
	script_editor.end_action()


func _get_preload_string(full_script_path:String, uid:bool) -> String:
	var script_path_data:Array[String] = UString.get_script_path_and_suffix(full_script_path)
	var main_script:String = script_path_data[0]
	if uid:
		main_script = UFile.path_to_uid(main_script)
	var class_access:String = script_path_data[1]
	var preload_str:String = 'preload("%s")' % main_script
	if class_access != "":
		preload_str += "." + class_access
	return preload_str


func _get_extends_string(full_script_path:String) -> String:
	var script_path_data:Array[String] = UString.get_script_path_and_suffix(full_script_path)
	#var main_script:String = UFile.path_to_uid(script_path_data[0])
	var main_script = script_path_data[0]
	var extends_str:String = '"%s"' % main_script
	var class_access:String = script_path_data[1]
	if class_access != "":
		extends_str += "." + class_access
	return extends_str

#endregion


class CodeCompletion extends EditorCodeCompletion:
	func _on_code_completion_requested(_script_editor:CodeEdit) -> bool:
		var caret_context:CaretContext = get_caret_context()
		if not caret_context.token_state == TokenState.COMMENT:
			return false
		var comment:String = caret_context.get_comment()
		var class_path_data:Dictionary = Utils.get_class_path_from_comment(comment)
		if class_path_data.is_empty():
			class_path_data = Utils.get_class_path_from_comment(comment, EXT_TAG)
		if class_path_data.is_empty():
			return false
		
		var class_path:String = class_path_data.get(Keys.TEXT)
		Helpers.class_completion(self, class_path)
		return true


class Utils:
	static func selection_begins_with_extends(script_editor:CodeEdit, line_data:Dictionary) -> bool:
		if line_data.is_empty():
			return false
		var line_idx:int = line_data.keys()[0]
		var code:String = StringParse.new(script_editor).get_line_data(line_idx).get("code", "")
		return code.begins_with("class_name") or code.begins_with("extends")

	static func get_extends_data(code:String) -> Dictionary:
		var extends_idx:int = 0
		if code.begins_with("class_name"):
			extends_idx = code.find(" extends ")
			if extends_idx == -1:
				return {}
			extends_idx += 1
		elif not code.begins_with("extends"):
			return {}

		var expression_idx:int = extends_idx + "extends".length()
		var expression:String = code.substr(expression_idx).strip_edges()
		if expression == "":
			return {}
		var declaration:String = code.substr(0, expression_idx).strip_edges(false)
		return {Keys.DECLARATION: declaration, Keys.TEXT: expression}

	static func uid_class_path_to_path(class_path:String) -> String:
		if not class_path.begins_with("uid://"):
			return class_path
		var suffix_idx:int = class_path.find(".")
		var uid_path:String = class_path
		var suffix:String = ""
		if suffix_idx != -1:
			uid_path = class_path.substr(0, suffix_idx)
			suffix = class_path.substr(suffix_idx)
		return UFile.uid_to_path(uid_path) + suffix

	static func comment_begins_with_tag(comment:String, tag:=TAG) -> bool:
		return HLInfo.get_tag_end_index(PREFIX, tag, comment) > -1
	
	static func get_class_path_from_comment(comment:String, tag:=TAG) -> Dictionary:
		var tag_end_idx:int = HLInfo.get_tag_end_index(PREFIX, tag, comment)
		if tag_end_idx == -1:
			return {}
		var class_start_idx:int = tag_end_idx
		while class_start_idx < comment.length() - 1:
			var _char:String = comment[class_start_idx]
			if _char in UString.INDENTIFIER_CHARS:
				break
			class_start_idx += 1
		var class_path_text:String = comment.substr(class_start_idx).get_slice(" ", 0).strip_edges(false)
		return {Keys.START_IDX: class_start_idx, Keys.TEXT: class_path_text}


class Keys:
	const DECLARATION = &"declaration"
	const START_IDX = &"start_idx"
	const TEXT = &"text"
