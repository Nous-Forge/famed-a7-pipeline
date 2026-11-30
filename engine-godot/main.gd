extends Control
const Combat = preload("res://combat_adapter.gd")
var engine = Combat.new()
var data: Dictionary
var scenarios: Dictionary = {}
var mode = "W1"
var selected = 0
var target = 0
var root_box: VBoxContainer
var arena: Control
var hand_box: HBoxContainer
var log_box: RichTextLabel
var seat_box: HBoxContainer
var status: Label
var camera: Camera3D
var orbit = 0.3
var dragging = false
var pulse = 0.0

func _ready() -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string("res://../shared/content.v1.json"))
	if FileAccess.file_exists("res://../shared/scenarios.v1.json"):
		scenarios = JSON.parse_string(FileAccess.get_file_as_string("res://../shared/scenarios.v1.json"))
	root_box = VBoxContainer.new()
	root_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_box.add_theme_constant_override("separation",8)
	add_child(root_box)
	var title = Label.new()
	title.text = "F.A.M-E.D. | Combat Laboratory | PROVISIONAL RULES"
	title.add_theme_font_size_override("font_size",24)
	root_box.add_child(title)
	var nav = HBoxContainer.new()
	root_box.add_child(nav)
	for demo in data.demos:
		var button = Button.new()
		button.text = demo.id + " " + demo.title
		button.pressed.connect(start.bind(str(demo.id)))
		nav.add_child(button)
	status = Label.new()
	root_box.add_child(status)
	arena = Control.new()
	arena.custom_minimum_size = Vector2(1100,240)
	arena.draw.connect(draw_arena)
	root_box.add_child(arena)
	seat_box = HBoxContainer.new()
	root_box.add_child(seat_box)
	hand_box = HBoxContainer.new()
	root_box.add_child(hand_box)
	var actions = HBoxContainer.new()
	root_box.add_child(actions)
	for i in range(4):
		var ally = Button.new()
		ally.text = "Target: " + data.crew[i].role
		ally.pressed.connect(set_target.bind(i))
		actions.add_child(ally)
	var end_button = Button.new()
	end_button.text = "End crew round [E]"
	end_button.pressed.connect(end_round)
	actions.add_child(end_button)
	log_box = RichTextLabel.new()
	log_box.custom_minimum_size.y = 240
	log_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_box.add_child(log_box)
	var warning = Label.new()
	warning.text = "Prototype HP/energy/reshuffle. Card text is demo-authored. Click crew, target, card. W4: 1-4 crew, Q/W/R/T/Y hand."
	root_box.add_child(warning)
	start(mode)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--demo="): start(arg.trim_prefix("--demo="))
	if "--smoke-ui" in OS.get_cmdline_user_args():
		if mode == "W4":
			var key = InputEventKey.new()
			key.pressed = true
			key.keycode = KEY_2
			_input(key)
			key.keycode = KEY_Q
			_input(key)
		else:
			choose_seat(1)
			set_target(2)
			play_index(0)
		end_round()
		if mode == "W5":
			var button_event = InputEventMouseButton.new()
			button_event.button_index = MOUSE_BUTTON_LEFT
			button_event.pressed = true
			_input(button_event)
			var motion = InputEventMouseMotion.new()
			motion.relative = Vector2(35,0)
			_input(motion)
			button_event.pressed = false
			_input(button_event)
		var success = selected == 1 and engine.s.round == 2 and engine.s.boss.hp < engine.s.boss.maxHp
		print("UI_SMOKE " + mode + " selected=" + str(selected) + " round=" + str(engine.s.round) + " bossHp=" + str(engine.s.boss.hp) + " orbit=" + str(orbit) + " ok=" + str(success))
		if not success: push_error("UI smoke handler verification failed")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			for frame in range(8): await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var output = arg.trim_prefix("--capture=")
			if FileAccess.file_exists(output):
				push_error("Refusing to overwrite retained capture")
			else:
				var result = get_viewport().get_texture().get_image().save_png(output)
				print("CAPTURE " + mode + " error=" + str(result) + " path=" + output)
			get_tree().quit()

func clear_children(parent: Node) -> void:
	# UI nodes are transient in-memory controls, never filesystem records.
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func start(id: String) -> void:
	mode = id
	selected = 0
	target = 0
	engine.create(data,mode,int(data.rules.seed),scenarios)
	clear_children(arena)
	camera = null
	if mode == "W5": build_orbit()
	refresh()

func set_target(seat: int) -> void:
	target = seat
	refresh()

func choose_seat(seat: int) -> void:
	selected = seat
	refresh()

func play_index(index: int) -> void:
	var hand = engine.s.crew[selected].hand
	if index >= hand.size(): return
	engine.play(selected,hand[index],"boss" if engine.s.cards[hand[index]].target == "enemy" else target)
	pulse = 1.0
	refresh()

func end_round() -> void:
	engine.end()
	refresh()

func refresh() -> void:
	var s = engine.s
	status.text = mode + " | Round " + str(s.round) + " | Ogre " + str(s.boss.hp) + "/" + str(s.boss.maxHp) + " block " + str(s.boss.block) + " | Intent: " + JSON.stringify(s.boss.intent) + " | Target " + data.crew[target].role
	if s.over: status.text += " | RESULT: " + s.winner
	clear_children(seat_box)
	for i in range(4):
		var m = s.crew[i]
		var button = Button.new()
		button.text = ("> " if selected == i else "") + m.role + " HP " + str(m.hp) + " | block " + str(m.block) + " | energy " + str(m.energy)
		button.pressed.connect(choose_seat.bind(i))
		seat_box.add_child(button)
	clear_children(hand_box)
	for i in range(s.crew[selected].hand.size()):
		var c = s.cards[s.crew[selected].hand[i]]
		var button = Button.new()
		button.custom_minimum_size = Vector2(225,150 if mode != "W4" else 90)
		button.text = str(i+1) + ". " + c.name + "\nCost " + str(c.cost) + " | " + c.target + "\n" + wrap_card(c.text)
		button.tooltip_text = c.sourceStatus
		button.disabled = s.over or s.crew[selected].hp <= 0 or c.cost > s.crew[selected].energy
		button.pressed.connect(play_index.bind(i))
		hand_box.add_child(button)
		if mode == "W1": button.rotation = (i-2) * 0.025
	log_box.text = ""
	for entry in s.log.slice(maxi(0,s.log.size()-22)):
		log_box.append_text("[" + entry.tab + "] R" + str(entry.round) + " " + entry.text + "\n")
	log_box.scroll_to_line(maxi(0,log_box.get_line_count()-1))
	arena.queue_redraw()

func wrap_card(text: String) -> String:
	var output = ""
	var line = ""
	for word in text.split(" "):
		if line.length() + word.length() > 25:
			output += line + "\n"
			line = ""
		line += word + " "
	return output + line

func draw_arena() -> void:
	if mode == "W5": return
	var w = arena.size.x
	if mode == "W2":
		arena.draw_colored_polygon(PackedVector2Array([Vector2(w*0.2,20),Vector2(w*0.8,20),Vector2(w,230),Vector2(0,230)]),Color("203b49"))
		for i in range(engine.s.boss.pattern.size()):
			arena.draw_string(ThemeDB.fallback_font,Vector2(80+i*330,45),str(i+1) + ": " + engine.s.boss.pattern[i].name,HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color.GOLD)
	elif mode == "W3":
		for x in range(0,int(w),32):
			for y in range(0,240,32):
				arena.draw_rect(Rect2(x,y,30,30),Color("243341") if (x/32+y/32)%2 == 0 else Color("1b2833"))
	elif mode == "W4":
		arena.draw_string(ThemeDB.fallback_font,Vector2(50,50),"COMMAND: 1-4 select crew | Q W R T Y play card | E end round",HORIZONTAL_ALIGNMENT_LEFT,-1,26,Color.CYAN)
		arena.draw_string(ThemeDB.fallback_font,Vector2(50,90),"Explicit ally target buttons stay active. Every accepted action is logged.",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color.WHITE)
		for i in range(4):
			arena.draw_string(ThemeDB.fallback_font,Vector2(50+i*280,185),str(i+1) + ": " + data.crew[i].role,HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color.GOLD if selected == i else Color.WHITE)
		return
	else:
		arena.draw_rect(Rect2(0,0,w,240),Color("122c3e"))
	var boss_color = Color("b35944").lerp(Color.WHITE,pulse)
	if mode == "W3":
		arena.draw_rect(Rect2(w*0.48,60,80,80),boss_color)
		arena.draw_rect(Rect2(w*0.48+12,42,54,32),boss_color)
	else: arena.draw_circle(Vector2(w*0.52,115),48,boss_color)
	arena.draw_string(ThemeDB.fallback_font,Vector2(w*0.45,185),"THE OGRE (prototype)",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color.WHITE)
	for i in range(4):
		var pos = Vector2(70+i*280,210 if mode != "W4" else 170)
		arena.draw_rect(Rect2(pos-Vector2(20,20),Vector2(40,40)),Color("61b6ad") if engine.s.crew[i].hp > 0 else Color.DIM_GRAY)
		arena.draw_string(ThemeDB.fallback_font,pos+Vector2(25,7),data.crew[i].role,HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color.WHITE)

func build_orbit() -> void:
	var container = SubViewportContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arena.add_child(container)
	var viewport = SubViewport.new()
	viewport.size = Vector2i(1200,240)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)
	var world = Node3D.new()
	viewport.add_child(world)
	var table = MeshInstance3D.new()
	var table_mesh = BoxMesh.new()
	table_mesh.size = Vector3(10,0.2,5)
	table.mesh = table_mesh
	var material = StandardMaterial3D.new()
	material.albedo_color = Color("246773")
	table.material_override = material
	world.add_child(table)
	for i in range(5):
		var pawn = MeshInstance3D.new()
		var mesh = CylinderMesh.new()
		mesh.top_radius = 0.35 if i < 4 else 0.65
		mesh.bottom_radius = mesh.top_radius
		mesh.height = 0.9 if i < 4 else 1.4
		pawn.mesh = mesh
		var pawn_material = StandardMaterial3D.new()
		pawn_material.albedo_color = [Color("d5b966"),Color("61b6ad"),Color("9c93c3"),Color("6e9ad1"),Color("b35944")][i]
		pawn.material_override = pawn_material
		pawn.position = Vector3(-3.3+i*2.2,0.5,1.2) if i<4 else Vector3(0,0.8,-1.3)
		world.add_child(pawn)
	var light = DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55,-30,0)
	world.add_child(light)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 6.0
	world.add_child(camera)
	update_camera()

func update_camera() -> void:
	if camera:
		camera.position = Vector3(sin(orbit)*9,7,cos(orbit)*9)
		camera.look_at(Vector3.ZERO)

func _process(delta: float) -> void:
	if pulse > 0:
		pulse = maxf(0,pulse-delta*3)
		arena.queue_redraw()

func _input(event: InputEvent) -> void:
	if mode == "W5" and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT: dragging = event.pressed
	if mode == "W5" and dragging and event is InputEventMouseMotion:
		orbit += event.relative.x * 0.01
		update_camera()
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E: end_round()
		if mode == "W4":
			if event.keycode >= KEY_1 and event.keycode <= KEY_4: choose_seat(event.keycode-KEY_1)
			var index = [KEY_Q,KEY_W,KEY_R,KEY_T,KEY_Y].find(event.keycode)
			if index >= 0: play_index(index)
