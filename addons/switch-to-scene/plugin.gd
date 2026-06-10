@tool
extends EditorPlugin

var _scene_tab_container: TabContainer
var _scene_tab_index: int = -1
var _main_screen_changed_callable: Callable
var _scene_changed_callable: Callable


func _enter_tree() -> void:
	_main_screen_changed_callable = Callable(self, "_on_main_screen_changed")
	_scene_changed_callable = Callable(self, "_on_scene_changed")
	connect("main_screen_changed", _main_screen_changed_callable)
	connect("scene_changed", _scene_changed_callable)
	call_deferred("_initialize_plugin")


func _exit_tree() -> void:
	if is_connected("main_screen_changed", _main_screen_changed_callable):
		disconnect("main_screen_changed", _main_screen_changed_callable)
	if is_connected("scene_changed", _scene_changed_callable):
		disconnect("scene_changed", _scene_changed_callable)

	_main_screen_changed_callable = Callable()
	_scene_changed_callable = Callable()


func _initialize_plugin() -> void:
	if not is_inside_tree():
		return

	_refresh_layout_cache()


func _on_main_screen_changed(_screen_name: String) -> void:
	_try_switch_to_scene_tab()


func _on_scene_changed(_scene_root: Node) -> void:
	_try_switch_to_scene_tab()


func _refresh_layout_cache() -> void:
	_scene_tab_container = _find_scene_tab_container()
	_scene_tab_index = -1

	if _scene_tab_container == null:
		return

	_scene_tab_index = _find_tab_index(_scene_tab_container, "Scene")


func _try_switch_to_scene_tab() -> void:
	if _scene_tab_container == null or not is_instance_valid(_scene_tab_container):
		_refresh_layout_cache()

	if _scene_tab_container == null or _scene_tab_index == -1:
		return

	if _scene_tab_container.current_tab != _scene_tab_index:
		_scene_tab_container.current_tab = _scene_tab_index


func _find_scene_tab_container() -> TabContainer:
	var base_control := get_editor_interface().get_base_control()
	if base_control == null:
		return null

	for child in base_control.find_children("", "TabContainer", true, false):
		var tab_container := child as TabContainer
		if tab_container == null:
			continue

		if _tab_exists(tab_container, "Scene") and _tab_exists(tab_container, "FileSystem"):
			return tab_container

	return null


func _tab_exists(tab_container: TabContainer, title: String) -> bool:
	for index in range(tab_container.get_tab_count()):
		if _tab_matches(tab_container, index, title):
			return true

	return false


func _find_tab_index(tab_container: TabContainer, title: String) -> int:
	for index in range(tab_container.get_tab_count()):
		if _tab_matches(tab_container, index, title):
			return index

	return -1


func _tab_matches(tab_container: TabContainer, index: int, title: String) -> bool:
	var tab_control := tab_container.get_tab_control(index)
	if tab_control != null and tab_control.name == title:
		return true

	return tab_container.get_tab_title(index) == title
