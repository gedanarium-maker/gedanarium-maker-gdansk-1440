# Fragment nabrzeża przy Żurawiu – scena testowa ze stałą kamerą izometryczną.
# Geometria pochodzi z eksportu mapy „Średniowieczny Gdańsk” (dane/fragment.glb, dane/fragment.json).
# Uruchomienie z argumentem  -- --zrzut=/ścieżka/plik.png  zapisuje zrzut ekranu i kończy program.
extends Node3D

const DANE := "res://dane/fragment.json"
const ODLEGLOSC_KAMERY := 300.0  # w rzucie ortograficznym bez wpływu na obraz; mała = dokładniejsze cienie

var meta: Dictionary

func _ready() -> void:
	meta = JSON.parse_string(FileAccess.get_file_as_string(DANE))
	_wczytaj_geometrie()
	_dodaj_wode()
	_ustaw_kamere()
	_ustaw_swiatlo()
	_ustaw_srodowisko()
	var zrzut := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--zrzut="):
			zrzut = a.substr(8)
	if zrzut != "":
		_zrob_zrzut(zrzut)

func _material(sciezka: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(sciezka)
	return m

func _wczytaj_geometrie() -> void:
	var sc: Node = (load("res://dane/fragment.glb") as PackedScene).instantiate()
	add_child(sc)
	var mat_bud := _material("res://shadery/budynki.gdshader")
	var mat_trawa := _material("res://shadery/budynki.gdshader")
	mat_trawa.shader = load("res://shadery/budynki_dwustronne.gdshader")
	var mat_teren := _material("res://shadery/teren.gdshader")
	var mat_obrys := _material("res://shadery/obrys.gdshader")
	for mi in sc.find_children("*", "MeshInstance3D", true, false):
		var n: String = mi.name
		if n.begins_with("budynki"):
			mi.material_override = mat_bud
		elif n.begins_with("trawa"):
			mi.material_override = mat_trawa
		elif n.begins_with("teren"):
			mi.material_override = mat_teren
		elif n.begins_with("obrysy"):
			mi.material_override = mat_obrys
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _dodaj_wode() -> void:
	var w: Dictionary = meta["woda"]
	var x0: float = w["x0"]; var z0: float = w["z0"]; var x1: float = w["x1"]; var z1: float = w["z1"]
	var pm := PlaneMesh.new()
	pm.size = Vector2(x1 - x0, z1 - z0)
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.position = Vector3((x0 + x1) / 2.0, w["y"], (z0 + z1) / 2.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := _material("res://shadery/woda.gdshader")
	m.set_shader_parameter("t_dist", load("res://dane/woda_dist.png"))
	m.set_shader_parameter("obszar", Vector4(x0, z0, x1, z1))
	mi.material_override = m
	add_child(mi)

func _ustaw_kamere() -> void:
	var k: Dictionary = meta["kamera"]
	var q: Array = k["kwaternion"]
	var cel: Array = k["cel"]
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = 2.0 * float(k["polowa_wysokosci_kadru_m"])
	var rot := Basis(Quaternion(q[0], q[1], q[2], q[3]))
	var c := Vector3(cel[0], cel[1], cel[2])
	cam.transform = Transform3D(rot, c + rot.z * ODLEGLOSC_KAMERY)
	cam.near = 1.0
	cam.far = ODLEGLOSC_KAMERY * 2.2
	add_child(cam)
	cam.make_current()
	# końcowy przebieg jak w mapie: obrys tuszem z bufora głębi (sylwetki i załamania)
	var kraw := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1, 1)
	kraw.mesh = qm
	kraw.extra_cull_margin = 16384.0
	kraw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kraw.position = Vector3(0, 0, -2)
	var mk := _material("res://shadery/krawedzie.gdshader")
	mk.set_shader_parameter("z_eff", float(k["polowa_wysokosci_kadru_m"]) / tan(deg_to_rad(16.0)))
	mk.render_priority = 100
	kraw.material_override = mk
	if not OS.get_cmdline_user_args().has("--bez-krawedzi"): cam.add_child(kraw)

func _ustaw_swiatlo() -> void:
	var s: Dictionary = meta["swiatlo"]
	var d: Array = s["slonce_kier_do"]
	var l := DirectionalLight3D.new()
	l.light_color = Color(s["slonce_kolor"])
	l.light_energy = s["slonce_moc"]
	l.shadow_enabled = true
	l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	l.directional_shadow_max_distance = ODLEGLOSC_KAMERY * 2.2
	# jak w three.js: do mapy cieni trafiają tylne ściany (shadowSide), więc strona odwrócona od słońca
	# nie zacienia sama siebie, tylko dostaje jasność progów toon; cienie rzucają inne budynki
	l.shadow_reverse_cull_face = true
	l.shadow_bias = 0.05
	l.shadow_normal_bias = 0.6
	l.shadow_blur = 2.5
	add_child(l)
	l.look_at_from_position(Vector3(d[0], d[1], d[2]).normalized() * 10.0, Vector3.ZERO, Vector3.UP)

func _ustaw_srodowisko() -> void:
	var s: Dictionary = meta["swiatlo"]
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(s["tlo"])
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.BLACK
	e.ambient_light_energy = 0.0
	# tonemapping liczą shadery (ACES jak w mapie), więc tu wyłączony
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = e
	add_child(we)

func _zrob_zrzut(sciezka: String) -> void:
	for i in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(sciezka)
	get_tree().quit()
