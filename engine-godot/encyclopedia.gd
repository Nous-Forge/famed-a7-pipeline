extends Control
## Rules & Encyclopedia. Instantiate with an optional folder for an overlay, or
## call open_window(parent). Extra arguments support fixtures and embedded overlays.

const LabWindow := preload("res://scripts/lab_window.gd")
const LabStyle := preload("res://scripts/lab_style.gd")
const UiFont := preload("res://scripts/ui_font.gd")
# Same colour chart as main.gd: opaque plum panels, parchment ink, amber frames.
const PANEL := Color("1d1a26")
const TABLE := Color("15121c")
const LINE := Color("3a3548")
const GOLD := Color("ffb84a")
const INK := Color("e8e0d0")
const DIM := Color("8a8498")
const START_SIZE := Vector2(880, 560)
const MIN_SIZE := Vector2(760, 460)
var frame: Control
var _overlay := false

const DEFAULT_DATA_FOLDER := "res://data/encyclopedia"
var data_folder: String
var areas: Array[Dictionary] = []
var entries: Array[Dictionary] = []
var current_entry_id := ""
var selected_area := ""
var search_box: LineEdit
var area_tabs: VBoxContainer
var entry_list: ItemList
var entry_title: Label
var entry_icon: TextureRect
var icon_text: Label
var entry_body: RichTextLabel
var see_also_links: VBoxContainer
var _visible_entries: Array[Dictionary] = []
var _window: Window


func _init(folder: String = DEFAULT_DATA_FOLDER) -> void:
	data_folder = folder


static func open_window(parent: Node, folder: String = DEFAULT_DATA_FOLDER, as_overlay: bool = false) -> Node:
	var view = load("res://scripts/encyclopedia.gd").new(folder)
	if as_overlay:
		view._overlay = true
		parent.add_child(view)
		return view
	var window := Window.new()
	window.title = "Rules & Encyclopedia"
	window.size = Vector2i(880, 560)
	window.min_size = Vector2i(760, 460)
	parent.add_child(window)
	view._window = window
	window.add_child(view)
	window.close_requested.connect(window.queue_free)
	window.popup_centered()
	# Return the view so callers can use show_entry() in either presentation mode.
	return view


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_data()
	_build_ui()
	preload("res://scripts/popup_keys.gd").bind(self, _close)
	_select_area("")


func _close() -> void:
	if is_instance_valid(_window): _window.queue_free()
	else: queue_free()


func _load_data() -> void:
	if not DirAccess.dir_exists_absolute(data_folder):
		return
	var files := DirAccess.get_files_at(data_folder)
	files.sort()
	for file_name in files:
		if file_name.get_extension().to_lower() != "json":
			continue
		var file := FileAccess.open(data_folder.path_join(file_name), FileAccess.READ)
		if file == null:
			continue
		var parser := JSON.new()
		if parser.parse(file.get_as_text()) != OK:
			continue
		var data: Variant = parser.data
		if not data is Dictionary or not data.get("entries") is Array:
			continue
		var area_id := str(data.get("area", file_name.get_basename()))
		var area := {"id": area_id, "title": str(data.get("title", area_id.capitalize())), "file": file_name}
		areas.append(area)
		for raw in data.entries:
			if not raw is Dictionary or str(raw.get("id", "")).is_empty():
				continue
			var entry: Dictionary = raw.duplicate(true)
			entry["area"] = area_id
			entry["file"] = file_name
			entry["key"] = area_id + ":" + str(entry.id)
			entries.append(entry)
	areas.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_rank := _area_rank(a)
		var b_rank := _area_rank(b)
		return a_rank < b_rank if a_rank != b_rank else str(a.file) < str(b.file))


func _area_rank(area: Dictionary) -> int:
	match str(area.file).to_lower():
		"lore.json": return 1
		"development.json": return 2
	return 0


func _build_ui() -> void:
	var column: VBoxContainer
	if _overlay:
		# Above the pause menu (layer 30); one bounded window receives input.
		var layer := CanvasLayer.new()
		layer.layer = 40
		add_child(layer)
		frame = LabWindow.new()
		layer.add_child(frame)
		var available := get_viewport_rect().size
		var initial := START_SIZE.min(available - Vector2(32, 32))
		frame.setup("Rules & Encyclopedia  |  Drag title to move; corners to resize",
			(available - initial) / 2, initial, MIN_SIZE.min(initial))
		frame.closed.connect(queue_free)
		column = frame.content
		frame.get_node("Frame").add_theme_stylebox_override("panel", LabStyle.box(PANEL, GOLD, 1, 8))
		frame.title_label.add_theme_color_override("font_color", GOLD)
		frame.hint_label.add_theme_color_override("font_color", DIM)
		# Repaint the shared Lab grips with the game's amber, without changing Lab.
		for grip in frame.handles:
			grip.modulate = GOLD / LabWindow.GOLD
		get_viewport().size_changed.connect(frame.clamp_to_screen)
	else:
		var panel := PanelContainer.new()
		panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		panel.add_theme_stylebox_override("panel", LabStyle.box(PANEL, GOLD, 1, 8, Vector2(12, 12)))
		add_child(panel)
		frame = panel
		column = VBoxContainer.new()
		panel.add_child(column)
		var header := HBoxContainer.new()
		column.add_child(header)
		var heading := Label.new()
		heading.text = "Rules & Encyclopedia"
		heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		heading.add_theme_font_size_override("font_size", UiFont.TITLE)
		header.add_child(heading)
		var close_button := Button.new()
		close_button.text = "Close"
		close_button.pressed.connect(func() -> void:
			if is_instance_valid(_window): _window.queue_free()
			else: queue_free())
		header.add_child(close_button)
	frame.theme = _game_theme()
	frame.clip_contents = true
	search_box = LineEdit.new()
	search_box.placeholder_text = "Search all areas..."
	search_box.clear_button_enabled = true
	search_box.text_changed.connect(_refresh_list)
	column.add_child(search_box)
	var row := HBoxContainer.new()
	row.name = "ReadingColumns"
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(row)
	var area_column := VBoxContainer.new()
	area_column.custom_minimum_size.x = 180
	row.add_child(area_column)
	_column_label(area_column, "Areas")
	var area_scroll := ScrollContainer.new()
	area_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	area_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	area_column.add_child(area_scroll)
	area_tabs = VBoxContainer.new()
	area_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	area_scroll.add_child(area_tabs)
	_add_area_tab("Quick rules", "")
	for area in areas:
		_add_area_tab(str(area.title), str(area.file))
	var entries_column := VBoxContainer.new()
	entries_column.custom_minimum_size.x = 220
	row.add_child(entries_column)
	_column_label(entries_column, "Entries")
	entry_list = ItemList.new()
	entry_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	entry_list.max_columns = 1
	entry_list.max_text_lines = 8
	entry_list.auto_width = false
	entry_list.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	entry_list.fixed_column_width = 198
	entry_list.item_selected.connect(func(index: int) -> void:
		show_entry(str(_visible_entries[index].key)))
	entries_column.add_child(entry_list)
	var detail := VBoxContainer.new()
	detail.name = "EntryDetail"
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(detail)
	entry_title = Label.new()
	entry_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	entry_title.add_theme_font_size_override("font_size", UiFont.TITLE)
	entry_title.add_theme_color_override("font_color", GOLD)
	detail.add_child(entry_title)
	entry_icon = TextureRect.new()
	entry_icon.custom_minimum_size = Vector2(144, 176)
	entry_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	entry_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	detail.add_child(entry_icon)
	icon_text = Label.new()
	icon_text.custom_minimum_size.y = 96
	icon_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon_text.add_theme_font_size_override("font_size", 64)
	detail.add_child(icon_text)
	entry_body = RichTextLabel.new()
	entry_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	entry_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	entry_body.selection_enabled = true
	detail.add_child(entry_body)
	var link_scroll := ScrollContainer.new()
	link_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	link_scroll.custom_minimum_size.y = 72
	detail.add_child(link_scroll)
	see_also_links = VBoxContainer.new()
	see_also_links.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	link_scroll.add_child(see_also_links)


func _column_label(parent: Node, title: String) -> void:
	var label := Label.new()
	label.text = title
	label.add_theme_color_override("font_color", DIM)
	parent.add_child(label)


func _game_theme() -> Theme:
	var t := Theme.new()
	t.default_font = UiFont.current()
	t.default_font_size = UiFont.BODY
	for kind in ["Label", "Button", "LineEdit", "ItemList"]:
		t.set_color("font_color", kind, INK)
	for state in ["hover", "pressed", "hover_pressed", "focus", "disabled"]:
		t.set_color("font_" + state + "_color", "Button", GOLD if state != "disabled" else DIM)
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		t.set_stylebox(state, "Button", LabStyle.box(TABLE if state == "normal" else PANEL,
			LINE if state in ["normal", "disabled"] else GOLD, 1))
	t.set_stylebox("focus", "Button", LabStyle.box(Color.TRANSPARENT, GOLD, 1))
	t.set_stylebox("normal", "LineEdit", LabStyle.box(TABLE, LINE, 1))
	t.set_stylebox("focus", "LineEdit", LabStyle.box(Color.TRANSPARENT, GOLD, 1))
	t.set_color("font_placeholder_color", "LineEdit", DIM)
	t.set_color("caret_color", "LineEdit", GOLD)
	t.set_stylebox("panel", "ItemList", LabStyle.box(TABLE, LINE, 1, 4, Vector2(4, 4)))
	for state in ["selected", "selected_focus", "hovered", "focus", "cursor", "cursor_unfocused"]:
		t.set_stylebox(state, "ItemList", LabStyle.box(PANEL, GOLD if state != "hovered" else LINE, 1))
	t.set_color("font_selected_color", "ItemList", GOLD)
	t.set_color("default_color", "RichTextLabel", INK)
	t.set_color("selection_color", "RichTextLabel", LINE)
	t.set_color("font_selected_color", "RichTextLabel", INK)
	for kind in ["VBoxContainer", "HBoxContainer"]:
		t.set_constant("separation", kind, 8)
	# The scrollbar is also chart-coloured rather than the engine's default grey.
	for kind in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", kind, LabStyle.box(TABLE, LINE, 1, 2, Vector2(5, 5)))
		for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
			t.set_stylebox(state, kind, LabStyle.box(LINE if state == "grabber" else GOLD))
	return t


func _add_area_tab(title: String, file_name: String) -> void:
	var button := Button.new()
	button.text = title
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.toggle_mode = true
	button.set_meta("file", file_name)
	button.pressed.connect(_select_area.bind(file_name))
	area_tabs.add_child(button)


func _select_area(file_name: String) -> void:
	selected_area = file_name
	for tab in area_tabs.get_children():
		tab.set_pressed_no_signal(str(tab.get_meta("file")) == file_name)
	current_entry_id = ""
	entry_title.text = "Quick rules" if file_name.is_empty() else "Select an entry"
	entry_body.text = "Choose a rule from the list to read the full entry." if file_name.is_empty() else "Choose an entry from the list."
	entry_icon.hide()
	icon_text.hide()
	_clear_links()
	_refresh_list(search_box.text)


## Search always spans every loaded file, irrespective of the selected area.
func search_entries(query: String) -> Array[Dictionary]:
	var matches: Array[Dictionary] = []
	var needle := query.strip_edges().to_lower()
	for entry in entries:
		var haystack := "%s %s %s %s" % [entry.get("title", ""), entry.get("summary", ""), entry.get("body", ""), entry.get("tags", [])]
		if needle.is_empty() or haystack.to_lower().contains(needle):
			matches.append(entry)
	return matches


func _refresh_list(query: String) -> void:
	_visible_entries.clear()
	entry_list.clear()
	if not query.strip_edges().is_empty():
		_visible_entries = search_entries(query)
	elif selected_area.is_empty():
		var rules: Array[Dictionary] = []
		for entry in entries:
			if entry.file == "rules.json":
				rules.append(entry)
				if "quick" in entry.get("tags", []):
					_visible_entries.append(entry)
		if _visible_entries.is_empty():
			_visible_entries.assign(rules.slice(0, 10))
	else:
		for entry in entries:
			if entry.file == selected_area:
				_visible_entries.append(entry)
	for entry in _visible_entries:
		var index := entry_list.add_item(str(entry.get("title", entry.id)))
		entry_list.set_item_tooltip(index, str(entry.get("summary", "")))
	if _visible_entries.is_empty():
		current_entry_id = ""
		entry_title.text = "No entries found"
		entry_body.text = "Try another search or area." if not entries.is_empty() else "No encyclopedia entries are available yet."
		entry_icon.hide()
		icon_text.hide()
		_clear_links()


func _resolve_entry(id: String, context_area: String = "") -> Dictionary:
	for entry in entries:
		if str(entry.key) == id or (not context_area.is_empty() and str(entry.key) == context_area + ":" + id):
			return entry
	for entry in entries:
		if str(entry.id) == id:
			return entry
	return {}


func show_entry(id: String) -> void:
	# Also allow callers to choose an entry before adding this Control to the tree.
	if not is_node_ready():
		ready.connect(show_entry.bind(id), CONNECT_ONE_SHOT)
		return
	var context := current_entry_id.get_slice(":", 0) if not current_entry_id.is_empty() else ""
	var entry := _resolve_entry(id, context)
	if entry.is_empty():
		return
	current_entry_id = str(entry.key)
	entry_title.text = str(entry.get("title", entry.id))
	entry_body.text = str(entry.get("body", ""))
	entry_icon.texture = null
	entry_icon.hide()
	icon_text.hide()
	var icon := str(entry.get("icon", ""))
	if not icon.is_empty():
		if icon.begins_with("res://") and ResourceLoader.exists(icon, "Texture2D"):
			entry_icon.texture = load(icon) as Texture2D
			entry_icon.visible = entry_icon.texture != null
		else:
			icon_text.text = icon
			icon_text.show()
	_clear_links()
	var references: Variant = entry.get("see_also", [])
	if references is Array:
		for reference in references:
			var target := _resolve_entry(str(reference), str(entry.area))
			var link := Button.new()
			link.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			link.alignment = HORIZONTAL_ALIGNMENT_LEFT
			link.text = str(target.get("title", reference))
			link.tooltip_text = str(reference)
			link.disabled = target.is_empty()
			if not target.is_empty():
				link.pressed.connect(show_entry.bind(str(target.key)))
			see_also_links.add_child(link)


func _clear_links() -> void:
	for child in see_also_links.get_children():
		see_also_links.remove_child(child)
		child.queue_free()
