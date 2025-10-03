#! remote
@tool
extends EditorPlugin

var editor_plugin_manager: EditorPluginManager

const PLUGINS = [
	"res://addons/context_menu_plugins/2d_editor/2d_editor.gd",
	"res://addons/context_menu_plugins/filesystem/filesystem.gd",
	"res://addons/context_menu_plugins/filesystem_create/filesystem_create.gd",
	"res://addons/context_menu_plugins/scene_tabs/scene_tabs.gd",
	"res://addons/context_menu_plugins/scene_tree/scene_tree.gd",
	"res://addons/context_menu_plugins/script_editor/script_editor.gd",
	"res://addons/context_menu_plugins/script_editor_code/script_editor_code.gd",
]

const TEST_PLUGINS = [
	"res://addons/context_menu_plugins/test_plugins/canvas.gd",
	"res://addons/context_menu_plugins/test_plugins/file_system.gd",
	"res://addons/context_menu_plugins/test_plugins/file_system_create.gd",
	"res://addons/context_menu_plugins/test_plugins/scene_tabs.gd",
	"res://addons/context_menu_plugins/test_plugins/scene_tree.gd",
	"res://addons/context_menu_plugins/test_plugins/script_editor.gd"
]

const CONTEXT_MENU_PLUGIN_PATHS = [
	"res://addons/context_menu_plugins/script_editor_code/script_editor_code.gd", #! dependency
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
	
	#plugins = PLUGINS.duplicate()
	#plugins.append_array(TEST_PLUGINS)
	
	editor_plugin_manager.context_menu_plugin_paths = plugins
	editor_plugin_manager.add_plugins()


func _exit_tree() -> void:
	editor_plugin_manager.remove_plugins()
