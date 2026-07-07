class_name LevelBuilder
extends Node3D

@export var start_level := 1
@export var menu_scene_path := "res://MainMenu.tscn"
@export var albedo_color := Color(0.78, 0.78, 0.78)
@export var roughness := 0.9

static var _active_level := 0
static var _run_time := 0.0     
static var _lives := 0         

const GUARD_GAIN := 1.2         
const GUARD_DECAY := 0.8        
const HEAR_GAIN := 0.7          
const LIGHT_GAIN := 0.9         
const LIGHT_SEE_RANGE := 16.0
const HUD_WIDTH := 296.0
const SAVE_PATH := "user://rekord.save"   
const MAX_LIVES := 3                       
const GUARD_ALERT_THRESHOLD := 0.35        
const GUARD_CHASE_MULT := 1.7              

var _mat: StandardMaterial3D
var _wood_mat: StandardMaterial3D
var _wood_dark_mat: StandardMaterial3D
var _metal_mat: StandardMaterial3D
var _frame_mat: StandardMaterial3D

var _player: Node3D = null
var _sight: Node3D = null
var _lamp: Node3D = null
var _cameras: Array = []
var _guards: Array = []
var _watchers: Array = []    
var _hud_fill: ColorRect = null
var _timer_label: Label = null
var _lives_label: Label = null
var _paused := false
var _pause_layer: CanvasLayer = null
var _time := 0.0
var _over := false
var _restart_level := 1
var _exit_pos := Vector3.ZERO
var _start_pos := Vector3(0, 1.2, 0)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if _active_level == 0:
		_active_level = start_level
	if _active_level == 1:
		_run_time = 0.0            
	if _lives <= 0:               
		_lives = MAX_LIVES
		_run_time = 0.0
	_mat = _make_material(albedo_color, roughness, 0.0)
	_wood_mat = _make_material(Color(0.55, 0.36, 0.18), 0.85, 0.0)
	_wood_dark_mat = _make_material(Color(0.34, 0.2, 0.09), 0.9, 0.0)
	_metal_mat = _make_material(Color(0.34, 0.35, 0.4), 0.45, 0.6)
	_frame_mat = _make_material(Color(0.45, 0.45, 0.47), 0.7, 0.0)

	if _active_level == 1:
		_build_corridors()
	elif _active_level == 2:
		_build_warehouse()
	else:
		_build_level3()
	_build_lighting()
	_build_hud()
	_grab_player()
	if _player:
		_player.global_position = _start_pos



func _build_corridors() -> void:
	_exit_pos = Vector3(0, 1.5, 43)
	_start_pos = Vector3(0, 1.2, 0)
	var walls := [
		Vector3(0, -0.5, 20), Vector3(9, 1, 48),
		Vector3(-4.25, 2, 20), Vector3(0.5, 4, 48),
		Vector3(4.25, 2, 20), Vector3(0.5, 4, 48),
		Vector3(0, 2, -4), Vector3(9, 4, 0.5),
		Vector3(0, 2, 44), Vector3(9, 4, 0.5),
		Vector3(-2, 2, 14), Vector3(4, 4, 0.5),
		Vector3(2, 2, 28), Vector3(4, 4, 0.5),
	]
	for i in range(0, walls.size(), 2):
		_make_box(walls[i], walls[i + 1])

	_make_box(Vector3(2, 0.75, 7), Vector3(1.5, 1.5, 1.5))
	_make_box(Vector3(-2, 0.75, 21), Vector3(1.5, 1.5, 1.5))
	_make_box(Vector3(2, 0.75, 35), Vector3(1.5, 1.5, 1.5))

	_make_camera(Vector3(-3.9, 3.2, 10), -90, 35, 1.0, 0.0)
	_make_camera(Vector3(3.9, 3.2, 24), 90, 35, 1.2, 1.5)
	_make_camera(Vector3(0, 3.2, 40), 0, 40, 0.8, 0.5)

	_make_exit_beacon(_exit_pos)


func _build_warehouse() -> void:
	_exit_pos = Vector3(0, 1.5, 38)
	_start_pos = Vector3(0, 1.2, 0)
	_make_box(Vector3(0, -0.5, 19), Vector3(30, 1, 44))
	_make_box(Vector3(-14.5, 3, 19), Vector3(0.5, 6, 44))
	_make_box(Vector3(14.5, 3, 19), Vector3(0.5, 6, 44))
	_make_box(Vector3(0, 3, -2.5), Vector3(30, 6, 0.5))
	_make_box(Vector3(0, 3, 40.5), Vector3(30, 6, 0.5))

	
	for z in [6, 14, 22, 30]:
		_make_grey_shelf(Vector3(-7, 2.5, z), Vector3(2, 5, 6))
		_make_grey_shelf(Vector3(7, 2.5, z), Vector3(2, 5, 6))

	
	_make_box(Vector3(0, 0.9, 10), Vector3(1.8, 1.8, 1.8))
	_make_box(Vector3(-11, 0.9, 20), Vector3(1.8, 1.8, 1.8))
	_make_box(Vector3(11, 0.9, 26), Vector3(1.8, 1.8, 1.8))
	_make_box(Vector3(0, 0.9, 30), Vector3(1.8, 1.8, 1.8))

	_make_camera(Vector3(-14, 4, 12), -90, 40, 1.0, 0.0)
	_make_camera(Vector3(14, 4, 28), 90, 40, 1.2, 1.0)

	_make_guard([Vector3(0, 0, 5), Vector3(0, 0, 35)], 3.0)
	_make_guard([Vector3(11, 0, 35), Vector3(11, 0, 5)], 2.6)

	_make_exit_beacon(_exit_pos)


func _build_level3() -> void:
	_exit_pos = Vector3(0, 1.5, 42)
	_start_pos = Vector3(0, 1.2, 0)

	
	_make_box(Vector3(0, -0.5, 21), Vector3(26, 1, 48))
	_make_box(Vector3(-12.25, 3, 21), Vector3(0.5, 6, 48))
	_make_box(Vector3(12.25, 3, 21), Vector3(0.5, 6, 48))
	_make_box(Vector3(0, 3, -2.25), Vector3(26, 6, 0.5))
	_make_box(Vector3(0, 3, 44.25), Vector3(26, 6, 0.5))

	_make_box(Vector3(-7, 2.5, 8), Vector3(10, 5, 0.5))    
	_make_box(Vector3(7, 2.5, 16), Vector3(10, 5, 0.5))    

	_make_grey_shelf(Vector3(-6, 2.5, 24), Vector3(2, 5, 6))
	_make_grey_shelf(Vector3(6, 2.5, 24), Vector3(2, 5, 6))
	_make_grey_shelf(Vector3(-6, 2.5, 32), Vector3(2, 5, 6))
	_make_grey_shelf(Vector3(6, 2.5, 32), Vector3(2, 5, 6))

	_make_box(Vector3(2, 0.9, 12), Vector3(1.8, 1.8, 1.8))
	_make_box(Vector3(-9, 0.9, 28), Vector3(1.8, 1.8, 1.8))
	_make_box(Vector3(9, 0.9, 34), Vector3(1.8, 1.8, 1.8))

	_make_camera(Vector3(11.7, 4, 9), 90, 38, 1.0, 0.0)
	_make_camera(Vector3(-11.7, 4, 20), -90, 40, 1.1, 1.0)
	_make_camera(Vector3(0, 4, 40), 0, 40, 0.8, 0.5)

	_make_guard([Vector3(0, 0, 22), Vector3(0, 0, 38)], 3.0)
	_make_guard([Vector3(-10, 0, 36), Vector3(-10, 0, 24)], 2.6)

	_make_exit_beacon(_exit_pos)


func _add_mesh_box(parent: Node3D, local_pos: Vector3, size: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = mat
	mi.position = local_pos
	parent.add_child(mi)


func _make_box(pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	_add_mesh_box(body, Vector3.ZERO, size, _mat)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	add_child(body)


func _add_crate_visual(parent: Node3D, c: Vector3, size: Vector3) -> void:
	_add_mesh_box(parent, c, size * 0.94, _mat)        
	var hx := size.x / 2.0
	var hy := size.y / 2.0
	var hz := size.z / 2.0
	var t := 0.08
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			_add_mesh_box(parent, c + Vector3(sx * hx, 0, sz * hz), Vector3(t, size.y, t), _frame_mat)
	for sy in [-1, 1]:
		for sz in [-1, 1]:
			_add_mesh_box(parent, c + Vector3(0, sy * hy, sz * hz), Vector3(size.x, t, t), _frame_mat)
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			_add_mesh_box(parent, c + Vector3(sx * hx, sy * hy, 0), Vector3(t, t, size.z), _frame_mat)


func _make_crate(center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = center
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	_add_crate_visual(body, Vector3.ZERO, size)
	add_child(body)


func _make_shelf(center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = center
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)

	var hx := size.x / 2.0
	var hy := size.y / 2.0
	var hz := size.z / 2.0
	var post := 0.12

	
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			_add_mesh_box(body, Vector3(sx * (hx - 0.06), 0, sz * (hz - 0.06)), Vector3(post, size.y, post), _metal_mat)

	
	var levels := [-hy + 0.06, 0.0, hy - 0.06]
	for ly in levels:
		_add_mesh_box(body, Vector3(0, ly, 0), Vector3(size.x, 0.12, size.z), _wood_mat)

	var crate := Vector3(1.4, 1.2, 1.5)
	for ly in [-hy + 0.12, 0.06]:
		var top: float = float(ly) + 0.6  
		for cz in [-1.8, 0.0, 1.8]:
			_add_crate_visual(body, Vector3(0, top, cz), crate)

	add_child(body)


func _make_grey_shelf(center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = center
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)

	var hx := size.x / 2.0
	var hy := size.y / 2.0
	var hz := size.z / 2.0
	var post := 0.12

	for sx in [-1, 1]:
		for sz in [-1, 1]:
			_add_mesh_box(body, Vector3(sx * (hx - 0.06), 0, sz * (hz - 0.06)), Vector3(post, size.y, post), _metal_mat)

	for ly in [-hy + 0.06, 0.0, hy - 0.06]:
		_add_mesh_box(body, Vector3(0, ly, 0), Vector3(size.x, 0.12, size.z), _frame_mat)

	var crate := Vector3(1.4, 1.2, 1.5)
	for ly in [-hy + 0.12, 0.06]:
		var top: float = float(ly) + 0.6
		for cz in [-1.8, 0.0, 1.8]:
			_add_crate_visual(body, Vector3(0, top, cz), crate)

	add_child(body)


func _make_camera(pos: Vector3, base_yaw_deg: float, sweep_deg: float, speed: float, phase: float) -> void:
	var pivot := Node3D.new()
	pivot.position = pos
	add_child(pivot)

	_add_mesh_box(pivot, Vector3.ZERO, Vector3(0.4, 0.4, 0.7), _mat)

	var spot := SpotLight3D.new()
	spot.spot_range = 14.0
	spot.spot_angle = 22.0
	spot.shadow_enabled = true
	spot.rotation_degrees.x = -18.0   
	pivot.add_child(spot)

	var cone := _add_cone_visual(spot)    

	_register_watcher(spot, 9.0, 9.0, Color(1.0, 0.1, 0.08), Color(1.0, 0.1, 0.08), true)

	_cameras.append({
		"pivot": pivot,
		"spot": spot,
		"cone": cone,
		"cm": cone.mesh,
		"cone_range": spot.spot_range,
		"cone_tan": tan(deg_to_rad(spot.spot_angle)),
		"base_yaw": deg_to_rad(base_yaw_deg),
		"sweep": deg_to_rad(sweep_deg),
		"speed": speed,
		"phase": phase,
	})


func _make_guard(waypoints: Array, speed: float) -> void:
	var body := Node3D.new()
	body.position = waypoints[0]
	add_child(body)

	var torso := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.35
	cap.height = 1.7
	torso.mesh = cap
	torso.material_override = _mat
	torso.position = Vector3(0, 0.85, 0)
	body.add_child(torso)

	var spot := SpotLight3D.new()
	spot.spot_range = 12.0
	spot.spot_angle = 24.0
	spot.shadow_enabled = true
	spot.position = Vector3(0, 1.6, 0)
	spot.rotation_degrees = Vector3(-12, 0, 0)
	body.add_child(spot)

	var w := _register_watcher(spot, 5.0, 10.0, Color(1.0, 0.95, 0.8), Color(1.0, 0.2, 0.15), false)

	_guards.append({
		"body": body,
		"waypoints": waypoints,
		"speed": speed,
		"index": 1 if waypoints.size() > 1 else 0,
		"watcher": w,         
	})


func _register_watcher(spot: SpotLight3D, calm_e: float, alarm_e: float, calm_c: Color, alarm_c: Color, instant: bool) -> Dictionary:
	spot.light_energy = calm_e
	spot.light_color = calm_c
	var w := {
		"spot": spot, "awareness": 0.0,
		"calm_e": calm_e, "alarm_e": alarm_e,
		"calm_c": calm_c, "alarm_c": alarm_c,
		"instant": instant,
	}
	_watchers.append(w)
	return w


func _add_cone_visual(spot: SpotLight3D) -> MeshInstance3D:
	
	var cone := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0                                          
	cm.bottom_radius = spot.spot_range * tan(deg_to_rad(spot.spot_angle))
	cm.height = spot.spot_range
	cm.radial_segments = 16
	cm.rings = 0
	cone.mesh = cm
	cone.rotation_degrees.x = 90.0                              
	cone.position.z = -spot.spot_range / 2.0                    
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.15, 0.12, 0.07)              
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	cone.material_override = m
	spot.add_child(cone)
	return cone



func _clip_cone(cam: Dictionary) -> void:
	var spot: SpotLight3D = cam["spot"]
	var origin := spot.global_position
	var dir := -spot.global_transform.basis.z
	var maxr: float = cam["cone_range"]
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * maxr)
	if _player:
		query.exclude = [_player.get_rid()]
	var hit := space.intersect_ray(query)
	var d := maxr
	if not hit.is_empty():
		d = origin.distance_to(hit["position"])
	d = max(d, 0.5)
	var cm: CylinderMesh = cam["cm"]
	cm.height = d
	cm.bottom_radius = d * cam["cone_tan"]
	cam["cone"].position.z = -d / 2.0


func _make_exit_beacon(pos: Vector3) -> void:
	var mesh := MeshInstance3D.new()
	mesh.position = pos
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	mesh.mesh = sphere
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.4, 1.0, 0.5)
	glow.emission_enabled = true
	glow.emission = Color(0.4, 1.0, 0.5)
	glow.emission_energy_multiplier = 6.0
	mesh.material_override = glow
	add_child(mesh)
	var beacon := OmniLight3D.new()
	beacon.position = pos
	beacon.light_color = Color(0.4, 1.0, 0.5)
	beacon.light_energy = 2.0
	beacon.omni_range = 8.0
	add_child(beacon)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	var caption := Label.new()
	caption.text = "VIDLJIVOST"
	caption.add_theme_font_size_override("font_size", 13)
	caption.add_theme_color_override("font_color", Color(0.8, 0.8, 0.85))
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.anchor_left = 0.5
	caption.anchor_right = 0.5
	caption.anchor_top = 1.0
	caption.anchor_bottom = 1.0
	caption.offset_left = -150
	caption.offset_right = 150
	caption.offset_top = -68
	caption.offset_bottom = -48
	root.add_child(caption)

	var bar_bg := ColorRect.new()
	bar_bg.color = Color(0, 0, 0, 0.5)
	bar_bg.anchor_left = 0.5
	bar_bg.anchor_right = 0.5
	bar_bg.anchor_top = 1.0
	bar_bg.anchor_bottom = 1.0
	bar_bg.offset_left = -150
	bar_bg.offset_right = 150
	bar_bg.offset_top = -46
	bar_bg.offset_bottom = -26
	root.add_child(bar_bg)

	_hud_fill = ColorRect.new()
	_hud_fill.color = Color(0.3, 0.9, 0.3)
	_hud_fill.position = Vector2(2, 2)
	_hud_fill.size = Vector2(0, 16)
	bar_bg.add_child(_hud_fill)

	
	_timer_label = Label.new()
	_timer_label.add_theme_font_size_override("font_size", 30)
	_timer_label.add_theme_color_override("font_color", Color(0.92, 0.94, 1.0))
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timer_label.anchor_left = 0.5
	_timer_label.anchor_right = 0.5
	_timer_label.anchor_top = 0.0
	_timer_label.anchor_bottom = 0.0
	_timer_label.offset_left = -120
	_timer_label.offset_right = 120
	_timer_label.offset_top = 12
	_timer_label.offset_bottom = 56
	root.add_child(_timer_label)
	_update_timer()


	_lives_label = Label.new()
	_lives_label.text = "ŽIVOTI: %s" % ("♥ ".repeat(max(_lives, 0)).strip_edges())
	_lives_label.add_theme_font_size_override("font_size", 20)
	_lives_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
	_lives_label.anchor_left = 0.0
	_lives_label.anchor_right = 0.0
	_lives_label.anchor_top = 0.0
	_lives_label.anchor_bottom = 0.0
	_lives_label.offset_left = 16
	_lives_label.offset_right = 220
	_lives_label.offset_top = 14
	_lives_label.offset_bottom = 40
	root.add_child(_lives_label)


func _update_hud(a: float) -> void:
	if _hud_fill == null:
		return
	_hud_fill.size = Vector2(HUD_WIDTH * a, 16)
	var col: Color
	if a < 0.5:
		col = Color(0.3, 0.9, 0.3).lerp(Color(1.0, 0.85, 0.2), a / 0.5)
	else:
		col = Color(1.0, 0.85, 0.2).lerp(Color(1.0, 0.2, 0.15), (a - 0.5) / 0.5)
	_hud_fill.color = col


func _update_timer() -> void:
	if _timer_label == null:
		return
	_timer_label.text = _format_time(_run_time)


func _format_time(t: float) -> String:
	var total_ms := int(t * 1000.0)
	var minutes := total_ms / 60000
	var seconds := (total_ms / 1000) % 60
	var millis := total_ms % 1000
	return "%02d:%02d.%03d" % [minutes, seconds, millis]


func _load_record() -> float:
	if not FileAccess.file_exists(SAVE_PATH):
		return -1.0
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return -1.0
	var v := f.get_double()
	f.close()
	return v


func _save_record(t: float) -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_double(t)
	f.close()


func _process(delta: float) -> void:
	if _over or _paused:
		return
	_time += delta
	_run_time += delta
	_update_timer()

	for cam in _cameras:
		cam["pivot"].rotation.y = cam["base_yaw"] + sin(_time * cam["speed"] + cam["phase"]) * cam["sweep"]
		_clip_cone(cam)

	for g in _guards:
		var body: Node3D = g["body"]
		var awareness: float = (g["watcher"] as Dictionary)["awareness"]
		var alert := awareness >= GUARD_ALERT_THRESHOLD and _player != null

		if alert:
			
			var to: Vector3 = _player.global_position - body.position
			to.y = 0.0
			var d := to.length()
			var chase_speed: float = g["speed"] * GUARD_CHASE_MULT
			if d > 1.0:                       
				body.position += to.normalized() * min(chase_speed * delta, d - 1.0)
			if d > 0.05:
				var yaw := atan2(-to.x, -to.z)
				body.rotation.y = lerp_angle(body.rotation.y, yaw, 9.0 * delta)
		else:
			
			var wps: Array = g["waypoints"]
			var to: Vector3 = wps[g["index"]] - body.position
			to.y = 0.0
			var d := to.length()
			if d < 0.2:
				g["index"] = (g["index"] + 1) % wps.size()
			else:
				body.position += to.normalized() * min(g["speed"] * delta, d)
				var yaw := atan2(-to.x, -to.z)
				body.rotation.y = lerp_angle(body.rotation.y, yaw, 6.0 * delta)



func _physics_process(delta: float) -> void:
	if _over or _paused:
		return
	if _player == null:
		_grab_player()
		return

	if _player.global_position.distance_to(_exit_pos) < 2.5:
		match _active_level:
			1:
				_show_end("POBJEGAO IZ HODNIKA!\n\nR — dalje u skladište", Color(0.4, 1.0, 0.5), 2)
			2:
				_show_end("POBJEGAO IZ SKLADIŠTA!\n\nR — zadnja dionica", Color(0.4, 1.0, 0.5), 3)
			_:
				var best := _load_record()
				var is_record := best < 0.0 or _run_time < best
				if is_record:
					_save_record(_run_time)
					best = _run_time
				var rec_line := "NOVI REKORD!" if is_record else "REKORD: %s" % _format_time(best)
				_lives = 0    
				_show_end("POBJEGAO SI! IGRA ZAVRŠENA\n\nVRIJEME: %s\n%s\n\nR — probaj ponovo" % [_format_time(_run_time), rec_line], Color(0.4, 1.0, 0.5), 1)
		return

	var noise := _player_noise()
	var max_a := 0.0
	for w in _watchers:
		var spot: SpotLight3D = w["spot"]
		var seen := _sees_player(spot)

		if w["instant"]:

			if seen:
				_on_caught()
				return
			continue

		var gain := 0.0
		if seen:
			gain = GUARD_GAIN
		elif _guard_sees_light(spot):
			gain = LIGHT_GAIN
		elif spot.global_position.distance_to(_player.global_position) <= noise:
			gain = HEAR_GAIN

		if gain > 0.0:
			w["awareness"] = min(1.0, w["awareness"] + gain * delta)
		else:
			w["awareness"] = max(0.0, w["awareness"] - GUARD_DECAY * delta)

		var a: float = w["awareness"]
		spot.light_energy = lerp(w["calm_e"], w["alarm_e"], a)
		spot.light_color = (w["calm_c"] as Color).lerp(w["alarm_c"], a)
		max_a = max(max_a, a)

		if a >= 1.0:
			_on_caught()
			return

	_update_hud(max_a)


func _grab_player() -> void:
	var p: Node = get_tree().get_first_node_in_group("player")
	if not (p is CharacterBody3D):
		var scene := get_tree().current_scene
		if scene:
			var bodies := scene.find_children("*", "CharacterBody3D", true, false)
			if bodies.size() > 0:
				p = bodies[0]
	if p is CharacterBody3D:
		_player = p
		_sight = _player.get_node_or_null("SightPoint")
		_lamp = _player.get_node_or_null("Body/Flashlight")


func _on_caught() -> void:
	_lives -= 1
	if _lives > 0:
		var zivoti := "ŽIVOTI: %s" % ("♥ ".repeat(_lives).strip_edges())
		_show_end("UHVAĆEN!\n\n%s\n\nR — pokušaj ponovno" % zivoti, Color(1.0, 0.6, 0.2), _active_level)
	else:
		_show_end("GAME OVER\n\nPotrošio si sve živote.\n\nR — ispočetka", Color(1.0, 0.3, 0.25), 1)


func _sees_player(spot: SpotLight3D) -> bool:
	var base: Vector3 = _player.global_position
	var points := [base + Vector3.UP * 0.3, base + Vector3.UP * 0.9]
	if _sight:
		points.append(_sight.global_position)    
	else:
		points.append(base + Vector3.UP * 1.5)

	var origin: Vector3 = spot.global_position
	var forward: Vector3 = -spot.global_transform.basis.z
	var max_ang := deg_to_rad(spot.spot_angle)
	var space := get_world_3d().direct_space_state

	for p in points:
		var to: Vector3 = p - origin
		if to.length() > spot.spot_range:
			continue
		if forward.angle_to(to) > max_ang:
			continue
		var query := PhysicsRayQueryParameters3D.create(origin, p)
		query.exclude = [_player.get_rid()]
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			return true
	return false


func _player_noise() -> float:
	var v: Vector3 = _player.velocity
	var speed := Vector2(v.x, v.z).length()
	if speed > 7.5:
		return 14.0    
	elif speed > 4.0:
		return 8.0     
	elif speed > 0.5:
		return 3.0     
	return 0.0         


func _guard_sees_light(spot: SpotLight3D) -> bool:
	if _lamp == null or not _lamp.visible:
		return false
	var origin: Vector3 = spot.global_position
	var target: Vector3 = _player.global_position + Vector3.UP * 1.0
	var to: Vector3 = target - origin
	if to.length() > LIGHT_SEE_RANGE:
		return false
	var fwd := -spot.global_transform.basis.z
	var fwd_flat := Vector3(fwd.x, 0.0, fwd.z)
	var to_flat := Vector3(to.x, 0.0, to.z)
	if fwd_flat.length() < 0.01 or to_flat.length() < 0.01:
		return false
	if fwd_flat.angle_to(to_flat) > deg_to_rad(70.0):
		return false
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(origin, target)
	query.exclude = [_player.get_rid()]
	var hit := space.intersect_ray(query)
	return hit.is_empty()


func _show_end(text: String, color: Color, restart_level: int) -> void:
	_over = true
	_restart_level = restart_level
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	var layer := CanvasLayer.new()
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	center.add_child(vb)
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 44)
	label.add_theme_color_override("font_color", color)
	vb.add_child(label)
	var hint := Label.new()
	hint.text = "M — izbornik"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 20)
	hint.add_theme_color_override("font_color", Color(0.6, 0.65, 0.75))
	vb.add_child(hint)


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return

	if event.keycode == KEY_ESCAPE and not _over:
		_toggle_pause()
		get_viewport().set_input_as_handled()
		return


	if _over:
		if event.keycode == KEY_R:
			_active_level = _restart_level
			get_tree().paused = false
			get_tree().reload_current_scene()
		elif event.keycode == KEY_M:
			_go_to_menu()
		return

	
	if _paused:
		if event.keycode == KEY_R:
			_do_restart()
		elif event.keycode == KEY_M:
			_go_to_menu()



func _toggle_pause() -> void:
	if _paused:
		_resume()
	else:
		_open_pause()


func _open_pause() -> void:
	_paused = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	_pause_layer = CanvasLayer.new()
	_pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS   
	add_child(_pause_layer)

	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.7)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_layer.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_layer.add_child(center)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)
	center.add_child(vb)

	var title := Label.new()
	title.text = "PAUZA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(0.9, 0.92, 1.0))
	vb.add_child(title)

	vb.add_child(_pause_button("NASTAVI", _resume))
	vb.add_child(_pause_button("RESTART LEVELA", _do_restart))
	vb.add_child(_pause_button("IZBORNIK", _go_to_menu))

	var hint := Label.new()
	hint.text = "Esc — nastavi"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", Color(0.55, 0.6, 0.7))
	vb.add_child(hint)


func _pause_button(text: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(260, 48)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(callback)
	return b


func _resume() -> void:
	_paused = false
	get_tree().paused = false
	if _pause_layer:
		_pause_layer.queue_free()
		_pause_layer = null
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _do_restart() -> void:
	_paused = false
	get_tree().paused = false
	get_tree().reload_current_scene()


func _go_to_menu() -> void:
	_active_level = 1
	_lives = 0            
	_run_time = 0.0
	_paused = false
	get_tree().paused = false
	get_tree().change_scene_to_file(menu_scene_path)


func _make_material(color: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	return m


func _build_lighting() -> void:
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-60, -30, 0)
	moon.light_energy = 0.12
	moon.light_color = Color(0.6, 0.7, 1.0)
	moon.shadow_enabled = true
	moon.shadow_blur = 2.0
	add_child(moon)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.02, 0.02, 0.04)
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	env.ssao_radius = 1.5
	env.ssao_intensity = 3.0
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.6, 0.9)
	env.ambient_light_energy = 0.04
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.025
	env.volumetric_fog_albedo = Color(0.7, 0.75, 0.85)

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
