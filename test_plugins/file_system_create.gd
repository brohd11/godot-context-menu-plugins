extends EditorContextMenuPlugin

const SLOT = EditorContextMenuPlugin.CONTEXT_SLOT_FILESYSTEM_CREATE

func _popup_menu(paths: PackedStringArray) -> void:
	print(paths)
	add_context_menu_item("testing", _callback)

func _callback(arg):
	print(arg)
	print("YUEYUEYU")
	pass
