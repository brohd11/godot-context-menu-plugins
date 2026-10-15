#! remote
@tool
extends EditorPlugin

var editor_plugin_manager: PluginManager.Editor

const PLUGINS = [
	# src/static
	preload("uid://b6ym8uvp42k8t"), # 2d_editor.gd
	preload("uid://hyirjwnwsg27"), # filesystem.gd
	preload("uid://bfgpdlll8a83g"), # filesystem_create.gd
	preload("uid://dvdd6wgh4aqb2"), # scene_tabs.gd
	preload("uid://c416631o247v6"), # scene_tree.gd
	preload("uid://dmcdyhk8y2r06"), # script_editor.gd
	preload("uid://dvq0vp4b8ovvg"), # script_editor_code.gd
	
	# src/instances
	preload("uid://bhh4dsedm0qr"), # class_resolve_context.gd
]

func _get_plugin_name() -> String:
	return "Context Menu Plugins"


func _enter_tree() -> void:
	EditorNodeRef.call_on_ready(_add_plugins)

func _exit_tree() -> void:
	editor_plugin_manager.remove_plugins()


func _add_plugins() -> void:
	editor_plugin_manager = PluginManager.Editor.new(self)
	
	var plugins = PLUGINS
	editor_plugin_manager.context_menu_plugin_paths = plugins
	editor_plugin_manager.add_plugins()
