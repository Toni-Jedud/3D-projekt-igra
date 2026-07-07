extends Node3D
## Generator parkur staze.
## Zakači ovu skriptu na prazan Node3D u sceni i pokreni.
## Izgradi platforme (s kolizijom), dijeljeni sivi materijal,
## te opcionalno sunce + environment posloženo za čitljive sjene.
##
## Staza ide u smjeru +Z. Sunce dolazi ukoso sa strane pa sjene
## padaju bočno u prazan prostor, a razmaci/visine su posloženi
## tako da se sjene ne preklapaju u kašu.

@export var create_lighting := true   # ako već imaš svoje svjetlo/environment, ugasi ovo
@export var albedo_color := Color(0.78, 0.78, 0.78)  # neutralna svijetlo siva
@export var roughness := 0.9           # mat površina -> formu diktira svjetlo, ne odsjaj

var _mat: StandardMaterial3D


func _ready() -> void:
	_mat = _make_material()
	_build_course()
	if create_lighting:
		_build_lighting()


# --- Podaci o stazi -----------------------------------------------------
# Svaki unos: { "pos": centar platforme, "size": dimenzije (puna širina/visina/dubina) }
# Slobodno dodaj/makni/pomakni unose — sve ostalo se prilagodi samo.
func _course_data() -> Array:
	return [
		# startni pad
		{ "pos": Vector3(0, 0.0, 0),    "size": Vector3(8, 1, 8) },

		# stepenice koje se penju — svaka baca sjenu na nižu iza sebe
		{ "pos": Vector3(0, 0.5, 6.5),  "size": Vector3(3, 1, 3) },
		{ "pos": Vector3(0, 1.0, 9.0),  "size": Vector3(3, 1, 3) },
		{ "pos": Vector3(0, 1.5, 11.5), "size": Vector3(3, 1, 3) },

		# skok preko razmaka
		{ "pos": Vector3(0, 1.5, 16.0), "size": Vector3(4, 1, 4) },

		# stagerirane tanke leteće platforme (uske sjene lebde po tlu)
		{ "pos": Vector3(3, 2.2, 20.0),  "size": Vector3(3, 0.5, 3) },
		{ "pos": Vector3(-2, 3.0, 24.0), "size": Vector3(3, 0.5, 3) },
		{ "pos": Vector3(2, 3.8, 28.0),  "size": Vector3(3, 0.5, 3) },

		# uska greda za balans + visoki stupovi sa strane
		# stupovi bacaju duge sjene poprijeko preko grede
		{ "pos": Vector3(0, 4.0, 33.0),  "size": Vector3(1.2, 0.5, 6) },  # greda
		{ "pos": Vector3(4, 3.0, 32.0),  "size": Vector3(2, 8, 2) },      # visoki stup
		{ "pos": Vector3(-4, 2.0, 34.0), "size": Vector3(2, 6, 2) },      # niži stup

		# ciljna platforma
		{ "pos": Vector3(0, 4.5, 40.0),  "size": Vector3(6, 1, 6) },
	]


# --- Gradnja ------------------------------------------------------------
func _build_course() -> void:
	for entry in _course_data():
		_make_platform(entry["pos"], entry["size"])

	# glowing marker na cilju — pokazuje bloom/glow iz environmenta
	_make_goal_marker(Vector3(0, 5.6, 40.0))


func _make_platform(pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos

	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _mat
	body.add_child(mesh)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size          # BoxShape3D.size == BoxMesh.size u Godot 4
	col.shape = shape
	body.add_child(col)

	add_child(body)


func _make_goal_marker(pos: Vector3) -> void:
	var mesh := MeshInstance3D.new()
	mesh.position = pos
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	mesh.mesh = sphere

	var glow_mat := StandardMaterial3D.new()
	glow_mat.albedo_color = Color(1.0, 0.85, 0.4)
	glow_mat.emission_enabled = true
	glow_mat.emission = Color(1.0, 0.8, 0.3)
	glow_mat.emission_energy_multiplier = 3.0
	mesh.material_override = glow_mat

	add_child(mesh)


# --- Materijal ----------------------------------------------------------
func _make_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = albedo_color
	m.roughness = roughness
	m.metallic = 0.0
	# bez tekstura — forma se čita isključivo kroz svjetlo i sjenu
	return m


# --- Svjetlo + environment ---------------------------------------------
func _build_lighting() -> void:
	# Sunce: nizak kut = duge, čitljive sjene; dolazi ukoso sa strane.
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -40, 0)
	sun.light_energy = 1.2
	sun.light_color = Color(1.0, 0.96, 0.9)   # blago topao ton
	sun.shadow_enabled = true
	sun.shadow_blur = 1.5                       # meki rubovi sjena
	sun.directional_shadow_max_distance = 120.0
	add_child(sun)

	# Environment: AgX tonemap + SSAO + SDFGI za dubinu i meke prijelaze.
	var env := Environment.new()

	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky

	env.tonemap_mode = Environment.TONE_MAPPER_AGX

	env.ssao_enabled = true          # kontaktne sjene u kutovima/spojevima
	env.ssao_radius = 1.5
	env.ssao_intensity = 3.0

	env.sdfgi_enabled = true         # odbijeno svjetlo, meke sjene besplatno

	env.glow_enabled = true          # suptilni bloom (vidi se na goal markeru)
	env.glow_intensity = 0.4

	# ambient namjerno slab da sjene ostanu tamne i kontrastne
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.4

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
