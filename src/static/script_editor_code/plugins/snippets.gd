
const PopupHelper = UtilR.Nodes.Popups.PathHelper
const Param = PopupHelper.ParamKeys
const Options = preload("res://addons/addon_lib/brohd/alib_runtime/popup_menu/popup_options.gd")

const SNIPPETS = "Snippets"

const ICON_STRING = "!icon"

enum TextMode {
	INSERT,
	LINE,
	REPLACE
}

static func get_valid_items(script_editor) -> Dictionary:
	var valid_items = {}
	
	var snippets = get_snippets()
	valid_items = snippets
	#for _name in snippets:
		#valid_items[_name] = {Param.CALLABLE: _on_snippet_pressed.bind(_name)}
	
	return valid_items

static func _on_snippet_pressed(script_editor:CodeEdit, _name:String, _snippet_dict:Dictionary):
	var data = _snippet_dict[_name]
	var string = data.get("string")
	var line = data.get("line", script_editor.get_caret_line())
	if string:
		var callable = data.get("callable")
		if callable:
			callable.call(script_editor, line, string)
		else:
			script_editor.insert_text_at_caret(string)
			

static func get_snippets():
	var script_editor = ScriptEditorRef.get_current_code_edit()
	var current_script = ScriptEditorRef.get_current_script()
	var line = script_editor.get_caret_line()
	var current_line_text = script_editor.get_line(line)
	var stripped = current_line_text.strip_edges()
	var empty_line = stripped == ""
	
	var editor_theme = EditorInterface.get_editor_theme()
	
	
	var snippets = {}
	var selected = script_editor.get_selected_text()
	
	var drop_data_str = ""
	if selected != "":
		drop_data_str = "_on_" + selected
	
	if empty_line or stripped.begins_with(selected):
		_add_snippet_entry(snippets, _get_menu_path("Drop Data"), _DROP_DATA % [drop_data_str, drop_data_str, drop_data_str])
	var tf_name = "t"
	var icon_name = "Get Editor Icon"
	if selected == "":
		_add_snippet_entry(snippets, _get_menu_path(icon_name), _ICON_STRING % selected)
	elif selected.is_valid_ascii_identifier():
		tf_name = selected
		icon_name = "Get Editor Icon: %s" % selected
		_add_snippet_entry(snippets, _get_menu_path(icon_name), _ICON_STRING % selected)
	
	
	if stripped == "":
		var tf_string = "var %s = ALibRuntime.Utils.UProfile.TimeFunction.new()" % tf_name
		_add_snippet_entry(snippets, _get_menu_path("Time/TimeFunction"), tf_string)
	
	
	var show_icons = false
	var icon_callable = null
	if selected == "icon":
		show_icons = true
	elif current_line_text.find("icon") > -1:
		var icon_indexes = get_icon_indexes(script_editor, line)
		if not icon_indexes.is_empty():
			show_icons = true
			icon_callable = replace_icon
	if show_icons:
		var icons = editor_theme.get_icon_list("EditorIcons")
		icons.sort()
		for _name in icons:
			var icon = EditorInterface.get_editor_theme().get_icon(_name, "EditorIcons")
			_add_snippet_entry(snippets, _get_menu_path("Icon/" + _name), _ICON_STRING % _name, [icon], icon_callable)
	
	
	if empty_line and is_instance_valid(current_script):
		_add_snippet_entry(snippets, _get_menu_path("Script/Self Preload"), 'const SELF = preload("%s")' % current_script.resource_path)
		_add_snippet_entry(snippets, _get_menu_path("Script/Self Path"), '"%s"' % current_script.resource_path)
		
	return snippets


static func _get_menu_path(string:String):
	return SNIPPETS.path_join(string)

static func _add_snippet_entry(snippet_dict, menu_path, text:String, icons=null, callable=null):
	snippet_dict[menu_path] = {
		Param.CALLABLE: _on_snippet_pressed.bind(menu_path, snippet_dict),
		"string":text,
		"callable":callable,
	}
	if icons != null:
		snippet_dict[menu_path][Param.ICON] = icons


static func get_icon_indexes(script_editor, line:int):
	var current_line_text = script_editor.get_line(line)
	var idxs = []
	var icon_regex = RegEx.new()
	icon_regex.compile(ICON_STRING+"\\b")
	var show_icons = false
	var _matches = icon_regex.search_all(current_line_text)
	for _match in _matches:
		var i = _match.get_start()
		if script_editor.is_in_string(line, i) == -1:
				idxs.append(i)
	return idxs

static func replace_icon(script_editor:CodeEdit, line:int, replace_with):
	var current_line_text = script_editor.get_line(line)
	var icon_indexes = get_icon_indexes(script_editor, line)
	icon_indexes.reverse()
	for i in icon_indexes:
		if script_editor.is_in_string(line, i) != -1:
			continue
		var front = current_line_text.substr(0, i)
		var back = current_line_text.substr(i + ICON_STRING.length())
		var new_line = front + replace_with + back
		script_editor.set_line(line, new_line)
		break

const _ICON_STRING = 'EditorInterface.get_editor_theme().get_icon(&"%s", &"EditorIcons")'

const _DROP_DATA = \
"func %s_can_drop_data(at_position: Vector2, data: Variant) -> bool:
	return false

func %s_drop_data(at_position: Vector2, data: Variant) -> void:
	pass

func %s_get_drag_data(at_position: Vector2) -> Variant:
	var data = {}
	return data"
