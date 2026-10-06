
const PopupHelper = UtilR.Nodes.Popups.PathHelper
const Param = PopupHelper.ParamKeys
const Options = preload("res://addons/addon_lib/brohd/alib_runtime/popup_menu/popup_options.gd")

const URegex = preload("res://addons/addon_lib/brohd/alib_runtime/utils/u_regex.gd")
const UString = preload("res://addons/addon_lib/brohd/alib_runtime/utils/u_string.gd")

static func get_valid_items(script_editor:CodeEdit) -> Dictionary:
	var options = Options.new()
	
	var is_string = _is_string(script_editor)
	var is_raw_string = _is_raw_string(script_editor)
	
	if is_string:
		options.add_option("String/White Space/Escape", _convert_string)
		options.add_option("String/White Space/Un-Escape", _unconvert_string)
		options.add_option("String/Regex/Escape", _regex_escape)
	
	if not is_raw_string:
		options.add_option("String/Regex/To Raw", _escape_to_raw)
	
	return options.get_options()

static func _is_raw_string(script_editor:CodeEdit):
	var selection = ContextMenuSingleton.get_script_editor_selection(script_editor)
	var sel_line = script_editor.get_line(selection.begin_line)
	if selection.begin_col > 0:
		var prev_char = sel_line[selection.begin_col - 1]
		if prev_char == "r":
			return true
	return false

static func _is_string(script_editor:CodeEdit):
	var selected = script_editor.get_selected_text()
	if selected.is_empty():
		return false
	var len = selected.length() - 1
	if selected[0] == "'":
		if selected[len] == "'":
			return true
	if selected[0] == '"':
		if selected[len] == '"':
			return true
	return false

static func _convert_string(script_editor:CodeEdit):
	var selected = script_editor.get_selected_text()
	var formatted = selected.replace("\n", "\\n").replace("\t", "\\t")
	script_editor.insert_text_at_caret(formatted)

static func _unconvert_string(script_editor:CodeEdit):
	var selected = script_editor.get_selected_text()
	var formatted = selected.replace("\\n", "\n").replace("\\t", "\t")
	script_editor.insert_text_at_caret(formatted)

static func _regex_escape(script_editor:CodeEdit):
	var selection = ContextMenuSingleton.get_script_editor_selection(script_editor)
	var sel_line = script_editor.get_line(selection.begin_line)
	var is_raw_string = false
	if selection.begin_col > 0:
		var prev_char = sel_line[selection.begin_col - 1]
		if prev_char == "r":
			is_raw_string = true
	var selected = script_editor.get_selected_text()
	var formatted = URegex.escape_regex_meta_characters(selected)
	if is_raw_string:
		script_editor.select(selection.begin_line, selection.begin_col - 1, selection.end_line, selection.end_col)
	script_editor.insert_text_at_caret(formatted)

static func _escape_to_raw(script_editor:CodeEdit):
	var selection = ContextMenuSingleton.get_script_editor_selection(script_editor)
	var selected = selection.selected_text
	
	var formatted = UString.unescape(selected)
	formatted = "r" + formatted
	script_editor.insert_text_at_caret(formatted)


const ARAW_STRING = r"my/t/\t\t\\\tc"

const _RAW_STRING = r"my/t/\t\t\\\tc"
