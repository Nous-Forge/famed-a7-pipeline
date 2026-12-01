extends Control
## Standalone presentation using the real reader's loading operations.
## encyclopedia.gd cannot be instantiated here: its lines 5-7 preload private
## lab_window.gd, lab_style.gd and ui_font.gd; line 67 needs popup_keys.gd.
## No private helper, font, theme, or game implementation is copied or stubbed.

const DATA_FOLDER := "res://"
const RULES_PATH := "res://rules.json"
var entries: Array[Dictionary] = []
var visible_entries: Array[Dictionary] = []
var entry_list: ItemList
var entry_title: Label
var entry_summary: Label
var entry_body: RichTextLabel
var entry_tags: Label
var count_label: Label
var digest := ""


func _ready() -> void:
	_load_data()
	digest = FileAccess.get_sha256(RULES_PATH)
	_build_ui()
	_refresh_list("")
	print("T20 ENTRY_COUNT=", entries.size())
	print("T20 FILE=rules.json SHA256=", digest)
	if entries.is_empty() or digest.is_empty():
		push_error("T20 could not read rules.json")
		get_tree().quit(1)
		return
	if "--shot" in OS.get_cmdline_user_args():
		_save_picture()


func _load_data() -> void:
	# Same loading lines, quoted from encyclopedia.gd (1-based line numbers):
	# 79: var files := DirAccess.get_files_at(data_folder)
	# 80: files.sort()
	# 84: var file := FileAccess.open(data_folder.path_join(file_name), FileAccess.READ)
	# 87: var parser := JSON.new()
	# 88: if parser.parse(file.get_as_text()) != OK:
	# 90: var data: Variant = parser.data
	# 91: if not data is Dictionary or not data.get("entries") is Array:
	# 96: for raw in data.entries:
	# 97: if not raw is Dictionary or str(raw.get("id", "")).is_empty():
	# 99: var entry: Dictionary = raw.duplicate(true)
	# 103: entries.append(entry)
	# The only scope change is selecting rules.json in the existing root folder.
	var data_folder: String = DATA_FOLDER
	var files := DirAccess.get_files_at(data_folder)
	files.sort()
	for file_name in files:
		if file_name != "rules.json":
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
		for raw in data.entries:
			if not raw is Dictionary or str(raw.get("id", "")).is_empty():
				continue
			var entry: Dictionary = raw.duplicate(true)
			entries.append(entry)


func _build_ui() -> void:
	var ui_theme := Theme.new()
	ui_theme.default_font_size = 17
	theme = ui_theme
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)
	var heading := Label.new()
	heading.text = "Rules written by an agent, loaded by the engine as they are"
	heading.add_theme_font_size_override("font_size", 25)
	heading.add_theme_color_override("font_color", Color("ffcc80"))
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(heading)
	var note := Label.new()
	note.text = "F.A.M-E.D.  /  Unchanged agent output  /  Standalone loading sample"
	note.add_theme_color_override("font_color", Color("a6bad3"))
	column.add_child(note)
	count_label = Label.new()
	column.add_child(count_label)
	var search := LineEdit.new()
	search.placeholder_text = "Search titles, summaries, full rules, or tags..."
	search.clear_button_enabled = true
	search.text_changed.connect(_refresh_list)
	column.add_child(search)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(row)
	entry_list = ItemList.new()
	entry_list.custom_minimum_size.x = 310
	entry_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	entry_list.item_selected.connect(_show_entry)
	row.add_child(entry_list)
	var detail := VBoxContainer.new()
	detail.add_theme_constant_override("separation", 14)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(detail)
	entry_title = Label.new()
	entry_title.add_theme_font_size_override("font_size", 27)
	entry_title.add_theme_color_override("font_color", Color("ffcc80"))
	entry_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_child(entry_title)
	entry_summary = Label.new()
	entry_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	entry_summary.add_theme_color_override("font_color", Color("b7d5f5"))
	detail.add_child(entry_summary)
	entry_body = RichTextLabel.new()
	entry_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	entry_body.selection_enabled = true
	entry_body.bbcode_enabled = false
	detail.add_child(entry_body)
	entry_tags = Label.new()
	entry_tags.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	entry_tags.add_theme_color_override("font_color", Color("a6bad3"))
	detail.add_child(entry_tags)
	var footer := Label.new()
	footer.text = "rules.json  |  SHA-256 (file fingerprint, computed now)\n" + digest
	footer.add_theme_font_size_override("font_size", 14)
	footer.add_theme_color_override("font_color", Color("a6bad3"))
	footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(footer)


func _refresh_list(query: String) -> void:
	visible_entries.clear()
	entry_list.clear()
	var needle := query.strip_edges().to_lower()
	for entry in entries:
		var haystack := "%s %s %s %s" % [entry.get("title", ""), entry.get("summary", ""), entry.get("body", ""), entry.get("tags", [])]
		if needle.is_empty() or haystack.to_lower().contains(needle):
			visible_entries.append(entry)
			var index := entry_list.add_item(str(entry.get("title", entry.id)))
			entry_list.set_item_tooltip(index, str(entry.get("summary", "")))
	count_label.text = "%d entries read from rules.json  |  %d shown" % [entries.size(), visible_entries.size()]
	if visible_entries.is_empty():
		entry_title.text = "No matching entries"
		entry_summary.text = "Try another search."
		entry_body.text = ""
		entry_tags.text = ""
	else:
		entry_list.select(0)
		_show_entry(0)


func _show_entry(index: int) -> void:
	var entry := visible_entries[index]
	entry_title.text = str(entry.get("title", entry.get("id", "")))
	entry_summary.text = str(entry.get("summary", ""))
	entry_body.text = str(entry.get("body", ""))
	var tags := PackedStringArray()
	for tag in entry.get("tags", []):
		tags.append(str(tag))
	entry_tags.text = "Tags: " + ", ".join(tags)


func _save_picture() -> void:
	# Only the explicitly requested windowed evidence run writes a picture.
	await get_tree().create_timer(0.1).timeout
	await RenderingServer.frame_post_draw
	var result := get_viewport().get_texture().get_image().save_png("res://sample-running.png")
	print("T20 SCREENSHOT=sample-running.png RESULT=", result)
	get_tree().quit(0 if result == OK else 1)
