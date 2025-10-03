extends EditorContextMenuPlugin

const SLOT = EditorContextMenuPlugin.CONTEXT_SLOT_SCRIPT_EDITOR

func _popup_menu(paths: PackedStringArray) -> void:
	print(paths)
	add_context_menu_item("test", _callback)

func _callback(arg):
	print(arg)
