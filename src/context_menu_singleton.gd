class_name ContextMenuSingleton
extends "res://addons/_lib/singleton/src/singleton_base.gd" #! ext Singletons.Base

const Selection = preload("uid://de5q4pmhswbhb") #! resolve UtilR.Nodes.CodeEdits.Selection
const UString = preload("uid://dce8d0wuh35gs") #! resolve UtilR.Strings.UString
const Token = preload("uid://g53o13r3v1j0") #! resolve UtilR.Strings.Token

#! gdp-strip-cast PE_STRIP_CAST_SCRIPT
const PE_STRIP_CAST_SCRIPT = preload("res://addons/context_menu_plugins/src/context_menu_singleton.gd")

static func get_singleton_name() -> String:
	return "ContextMenuSingleton"

static func get_instance() -> ContextMenuSingleton:
	return _get_instance(PE_STRIP_CAST_SCRIPT)

static func instance_valid() -> bool:
	return _instance_valid(PE_STRIP_CAST_SCRIPT)

static func call_on_ready(callable, print_err:bool=true):
	_call_on_ready(PE_STRIP_CAST_SCRIPT, callable, print_err)

func _get_ready_bool() -> bool:
	return is_node_ready()

## Returns Selection object.
static func get_script_editor_selection(script_editor=null) -> Selection:
	if script_editor == null:
		script_editor = ScriptEditorRef.get_current_code_edit()
	var ins = get_instance()
	return ins._get_selection(script_editor)

static func get_current_script():
	return ScriptEditorRef.get_current_script()

static func get_tokens(line):
	var ins = get_instance()
	return ins._get_tokens(line)

static func clear_cache():
	var ins = get_instance()
	ins._clear_cache()



var _trim_queued:=false
var _token_cache:= {}
var _selection_cache:= {}

func _get_tokens(line:String) -> Dictionary:
	if _token_cache.has(line):
		return _token_cache[line]
	var tokens = Token.tokenize_string(line, true, true)
	_token_cache[line] = tokens
	_trim_cache()
	return tokens

func _get_selection(script_editor:CodeEdit):
	if _selection_cache.has(script_editor):
		return _selection_cache[script_editor]
	script_editor.text_changed.connect(_remove_selection_from_cache.bind(script_editor))
	script_editor.caret_changed.connect(_remove_selection_from_cache.bind(script_editor))
	var selection = Selection.new(script_editor)
	_selection_cache[script_editor] = selection
	_trim_cache()
	return selection

func _clear_cache():
	_token_cache.clear()

func _trim_cache():
	if _trim_queued:
		return
	_trim_queued = true
	await get_tree().process_frame
	var caches = [_token_cache, _selection_cache]
	for cache in caches:
		_do_trim(cache)
	_trim_queued = false

func _do_trim(cache:Dictionary):
	var keys = cache.keys()
	var size = keys.size()
	if size < 25:
		return
	var i = 0
	while cache.size() > 25:
		if i < size:
			cache.erase(keys[i])
		else:
			break
		i += 1

func _remove_selection_from_cache(script_editor:CodeEdit):
	_selection_cache.erase(script_editor)
	script_editor.text_changed.disconnect(_remove_selection_from_cache)
	script_editor.caret_changed.disconnect(_remove_selection_from_cache)
