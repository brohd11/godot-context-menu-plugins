extends RefCounted

const PopupHelper = UtilR.Nodes.Popups.PathHelper
const Param = PopupHelper.ParamKeys
const Options = preload("res://addons/addon_lib/brohd/alib_runtime/popup_menu/popup_options.gd")
const UString = preload("res://addons/addon_lib/brohd/alib_runtime/utils/u_string.gd")


const CONVERT_TO_HTML = "Color/To HTML"
const CONVERT_TO_COLOR = "Color/To Color"

enum ColorType {
	NONE,
	BOTH,
	COLOR,
	HTML,
}

static func get_valid_items(script_editor) -> Dictionary:
	var sel = ContextMenuSingleton.get_script_editor_selection(script_editor)
	var line_data = sel.get_line_data()
	if line_data.is_empty():
		return {}
	
	var color_type = _check_for_colors(line_data) as ColorType
	if color_type == ColorType.NONE:
		return {}
	
	var options = Options.new()
	if color_type == ColorType.COLOR or color_type == ColorType.BOTH:
		options.add_option(CONVERT_TO_HTML, _convert_to_html.bind(line_data), null, {Param.PRIORITY:1})
	if color_type == ColorType.HTML or color_type == ColorType.BOTH:
		options.add_option(CONVERT_TO_COLOR, _convert_to_color.bind(line_data), null, {Param.PRIORITY:1})
	
	return options.get_options()


static func _check_for_colors(line_data:Dictionary) -> ColorType:
	var colors_in_lines = get_colors_in_lines(line_data)
	if colors_in_lines.is_empty():
		return ColorType.NONE
	
	var has_color:=false
	var has_html:=false
	for line in colors_in_lines.keys():
		var line_color_data = colors_in_lines[line]
		for tok in line_color_data.keys():
			if tok.begins_with('"') or tok.begins_with("'"):
				has_html = true
			elif tok.begins_with("Color"):
				has_color = true
	
	if has_color and has_html:
		return ColorType.BOTH
	elif has_color:
		return ColorType.COLOR
	elif has_html:
		return ColorType.HTML
	return ColorType.NONE


static func _convert_to_html(script_editor, line_data:Dictionary):
	_replace(script_editor, line_data, false)

static func _convert_to_color(script_editor, line_data:Dictionary):
	_replace(script_editor, line_data, true)

static func _replace(script_editor:CodeEdit, line_data:Dictionary, to_color:=false):
	var colors_in_lines = get_colors_in_lines(line_data)
	if colors_in_lines.is_empty():
		return
	
	script_editor.start_action(TextEdit.ACTION_TYPING)
	for line_number in colors_in_lines.keys():
		var line = line_data[line_number]
		var line_color_data = colors_in_lines[line_number]
		for tok:String in line_color_data.keys():
			var is_string = (tok.begins_with('"') or tok.begins_with("'"))
			if to_color:
				if not is_string:
					continue
				#line = line.replace(tok, line_color_data[tok])
			else: # to string
				if is_string:
					continue
			line = line.replace(tok, line_color_data[tok])
			
			script_editor.set_line(line_number, line)
	script_editor.end_action()


static func get_colors_in_lines(line_data:Dictionary):
	var color_data = {}
	for line_number in line_data.keys():
		var line = line_data[line_number]
		var in_color:=false
		var color_string = ""
		var tokens = UString.Token.tokenize_string(line)
		for tok:String in tokens.tokens:
			var is_string = (tok.begins_with('"') or tok.begins_with("'"))
			if is_string:
				var string = UString.unquote(tok)
				if Color.html_is_valid(string):
					_add_color_to_dict(color_data, line_number, tok, "Color" + str(Color.html(string)))
				continue
			
			if in_color:
				color_string += tok
				if tok == ")":
					in_color = false
					var color = color_string_to_color(color_string)
					if color != null:
						var color_string_idx = line.find(color_string)
						var color_index = UString.rfind_index_safe(line, "Color", color_string_idx) + 5
						var adjusted_string = "Color"
						for i in range(color_string_idx - color_index):
							adjusted_string += " "
						adjusted_string += color_string
						_add_color_to_dict(color_data, line_number, adjusted_string, '"%s"' % _get_html_string(color))
					color_string = ""
					continue
			elif tok.begins_with("Color"):
				if not tok.begins_with("Color."):
					in_color = true
				else:
					var color = color_string_to_color(tok)
					if color != null:
						_add_color_to_dict(color_data, line_number, tok, '"%s"' % _get_html_string(color))
	
	return color_data

static func _add_color_to_dict(color_data, line_number, replace_tok, color):
	if not color_data.has(line_number):
		color_data[line_number] = {}
	color_data[line_number][replace_tok] = color

static func _get_html_string(color:Color):
	var html = color.to_html()
	if html.length() == 8 and html.ends_with("ff"):
		html = html.trim_suffix("ff")
	return html

static func color_string_to_color(color_string:String):
	if color_string.begins_with("Color"):
		color_string = color_string.trim_prefix("Color")
	if color_string.begins_with("."):
		var color = Color.from_string(color_string.get_slice(".", 1), Color.TRANSPARENT)
		if color != Color.TRANSPARENT or color_string.to_lower().ends_with("transparent"):
			return color
	else:
		color_string = color_string.trim_prefix("(").trim_suffix(")")
		if color_string.contains(","):
			var color_nums = color_string.split_floats(",")
			return _color_nums_to_color(color_nums)
		elif color_string.strip_edges().is_empty():
			return Color.BLACK


static func _color_nums_to_color(color_nums:Array):
	if color_nums.is_empty():
		return Color.BLACK
	if color_nums.size() == 3:
		return Color(color_nums[0], color_nums[1], color_nums[2])
	elif color_nums.size() == 4:
		return Color(color_nums[0], color_nums[1], color_nums[2], color_nums[3])
