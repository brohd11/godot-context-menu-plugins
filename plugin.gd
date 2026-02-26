#! remote
@tool
extends EditorPlugin

var editor_plugin_manager: EditorPluginManager

const PLUGINS = [
	preload("res://addons/context_menu_plugins/src/2d_editor/2d_editor.gd"),
	preload("res://addons/context_menu_plugins/src/filesystem/filesystem.gd"),
	preload("res://addons/context_menu_plugins/src/filesystem_create/filesystem_create.gd"),
	preload("res://addons/context_menu_plugins/src/scene_tabs/scene_tabs.gd"),
	preload("res://addons/context_menu_plugins/src/scene_tree/scene_tree.gd"),
	preload("res://addons/context_menu_plugins/src/script_editor/script_editor.gd"),
	preload("res://addons/context_menu_plugins/src/script_editor_code/script_editor_code.gd"),
]

func _get_plugin_name() -> String:
	return "Context Menu Plugins"

func _enable_plugin() -> void:
	pass

func _disable_plugin() -> void:
	pass

func _enter_tree() -> void:
	EditorNodeRef.call_on_ready(_add_plugins)

func _add_plugins():
	editor_plugin_manager = EditorPluginManager.new(self)
	
	var plugins = PLUGINS
	editor_plugin_manager.context_menu_plugin_paths = plugins
	editor_plugin_manager.add_plugins()


func _exit_tree() -> void:
	editor_plugin_manager.remove_plugins()
