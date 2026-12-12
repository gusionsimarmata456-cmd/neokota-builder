extends Node2D
# NeoKota Builder — city builder PC (Godot 4, GDScript)
# Semua gambar digambar prosedural, jadi project ringan dan gampang diubah.

const GRID_W := 30
const GRID_H := 30
const TILE_W := 64.0
const TILE_H := 32.0
const MONTH_NAMES := ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"]

# Data bangunan: biaya bangun, biaya perawatan/bulan, penduduk, lapangan kerja,
# listrik (+ produksi / - pemakaian), air (+ produksi / - pemakaian), tinggi gambar, warna.
const BUILDINGS := {
	"road":      {"name": "Jalan",        "cost": 50,   "upkeep": 1,   "pop": 0,   "jobs": 0,  "power": 0,    "water": 0,   "height": 0.0,  "color": Color(0.16, 0.17, 0.20), "key": "1", "desc": "Penghubung kota. Bangunan harus nempel jalan biar aktif."},
	"house":     {"name": "Rumah",        "cost": 300,  "upkeep": 5,   "pop": 12,  "jobs": 0,  "power": -2,   "water": -2,  "height": 26.0, "color": Color(0.96, 0.62, 0.35), "key": "2", "desc": "Tempat tinggal 12 warga."},
	"apartment": {"name": "Apartemen",    "cost": 1200, "upkeep": 25,  "pop": 80,  "jobs": 0,  "power": -12,  "water": -12, "height": 86.0, "color": Color(0.45, 0.65, 0.95), "key": "3", "desc": "Tempat tinggal 80 warga, hemat lahan."},
	"office":    {"name": "Kantor",       "cost": 900,  "upkeep": 30,  "pop": 0,   "jobs": 45, "power": -10,  "water": -4,  "height": 104.0,"color": Color(0.35, 0.85, 0.90), "key": "4", "desc": "45 lapangan kerja, pajak besar."},
	"shop":      {"name": "Toko",         "cost": 500,  "upkeep": 12,  "pop": 0,   "jobs": 18, "power": -5,   "water": -3,  "height": 38.0, "color": Color(0.98, 0.45, 0.65), "key": "5", "desc": "18 kerja + warga senang belanja."},
	"factory":   {"name": "Pabrik",       "cost": 1000, "upkeep": 40,  "pop": 0,   "jobs": 60, "power": -18,  "water": -10, "height": 52.0, "color": Color(0.75, 0.55, 0.35), "key": "6", "desc": "60 kerja, tapi polusi. Jauhkan dari rumah!"},
	"park":      {"name": "Taman",        "cost": 200,  "upkeep": 4,   "pop": 0,   "jobs": 2,  "power": 0,    "water": -2,  "height": 0.0,  "color": Color(0.25, 0.80, 0.40), "key": "7", "desc": "Naikkan kebahagiaan warga di sekitarnya."},
	"power":     {"name": "Pembangkit",   "cost": 1500, "upkeep": 60,  "pop": 0,   "jobs": 10, "power": 120,  "water": -5,  "height": 58.0, "color": Color(0.98, 0.80, 0.25), "key": "8", "desc": "Produksi listrik 120."},
	"water":     {"name": "Menara Air",   "cost": 800,  "upkeep": 25,  "pop": 0,   "jobs": 5,  "power": -4,   "water": 100, "height": 70.0, "color": Color(0.30, 0.60, 0.98), "key": "9", "desc": "Produksi air 100."},
	"school":    {"name": "Sekolah",      "cost": 700,  "upkeep": 35,  "pop": 0,   "jobs": 15, "power": -6,   "water": -5,  "height": 44.0, "color": Color(0.65, 0.50, 0.98), "key": "0", "desc": "Warga sekitar lebih bahagia & pintar."},
	"hospital":  {"name": "Rumah Sakit",  "cost": 1400, "upkeep": 70,  "pop": 0,   "jobs": 30, "power": -14,  "water": -10, "height": 64.0, "color": Color(0.95, 0.95, 0.98), "key": "Q", "desc": "Kesehatan warga terjaga, cegah kebakaran parah."},
	"mall":      {"name": "Mall",         "cost": 2500, "upkeep": 90,  "pop": 0,   "jobs": 80, "power": -25,  "water": -15, "height": 58.0, "color": Color(0.85, 0.40, 0.95), "key": "E", "desc": "80 kerja, warga sekitar senang banget."},
	"police":    {"name": "Kantor Polisi","cost": 900,  "upkeep": 45,  "pop": 0,   "jobs": 20, "power": -6,   "water": -3,  "height": 46.0, "color": Color(0.20, 0.35, 0.85), "key": "R", "desc": "Keamanan naik, warga sekitar lebih tenang."},
	"fire":      {"name": "Pemadam",      "cost": 900,  "upkeep": 45,  "pop": 0,   "jobs": 20, "power": -5,   "water": -8,  "height": 46.0, "color": Color(0.92, 0.28, 0.22), "key": "T", "desc": "Cegah kebakaran di sekitarnya."},
}
const TOOL_ORDER := ["select", "road", "house", "apartment", "office", "shop", "mall", "factory", "park", "power", "water", "school", "hospital", "police", "fire", "bulldoze"]
const MISSIONS := [
	{"text": "Capai 60 penduduk", "stat": "pop", "target": 60, "reward": 800},
	{"text": "Sediakan 50 lapangan kerja", "stat": "jobs", "target": 50, "reward": 1000},
	{"text": "Capai 250 penduduk", "stat": "pop", "target": 250, "reward": 2000},
	{"text": "Kebahagiaan warga 75%", "stat": "happiness", "target": 75, "reward": 2500},
	{"text": "Capai 600 penduduk", "stat": "pop", "target": 600, "reward": 4000},
	{"text": "Kumpulkan uang $30.000", "stat": "money", "target": 30000, "reward": 5000},
	{"text": "Capai 1.200 penduduk", "stat": "pop", "target": 1200, "reward": 8000},
	{"text": "Kebahagiaan warga 85%", "stat": "happiness", "target": 85, "reward": 10000},
	{"text": "Capai 2.500 penduduk", "stat": "pop", "target": 2500, "reward": 20000},
]

var grid := {}            # Vector2i -> String (jenis bangunan)
var trees := {}           # Vector2i -> bool (pohon liar di lahan kosong)
var cars: Array = []      # mobil yang jalan di jalan raya
var smokes: Array = []    # partikel asap pabrik/pembangkit
var tool := "select"
var money := 12000
var population := 0.0
var month := 0            # 0 = Jan 2099
var speed := 1            # 0 pause, 1, 2, 3
var month_timer := 0.0
var mission_idx := 0
var stats := {}
var hover := Vector2i(-1, -1)
var selected := Vector2i(-1, -1)
var cam_offset := Vector2(745, 30)
var zoom := 0.68
var painting := false
var last_paint := Vector2i(-99, -99)
var toast := ""
var toast_timer := 0.0
var day_time := 0.35      # 0..1 siklus siang-malam
var muted := false
var tax_rate := 10          # persen, 0..25
var raining := false
var weather_timer := 25.0
var rain_drops: Array = []
var show_chart := false
var history_pop: Array = []
var history_money: Array = []
var rng := RandomNumberGenerator.new()
var font: Font
var sounds := {}
var audio_players: Array = []
var audio_idx := 0

func _ready() -> void:
	rng.randomize()
	font = ThemeDB.fallback_font
	_make_sounds()
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		audio_players.append(p)
	new_city(false)
	show_toast("Selamat datang, Wali Kota! Pilih alat di kiri, lalu klik lahan buat bangun. Misi ada di kanan atas.")

func new_city(announce: bool) -> void:
	grid.clear()
	trees.clear()
	cars.clear()
	money = 12000
	population = 0.0
	month = 0
	mission_idx = 0
	speed = 1
	tax_rate = 10
	history_pop.clear()
	history_money.clear()
	selected = Vector2i(-1, -1)
	# Pohon liar acak (deterministik per kota baru)
	for x in GRID_W:
		for y in GRID_H:
			if rng.randf() < 0.16:
				trees[Vector2i(x, y)] = true
	# Kota awal: jalan silang + beberapa bangunan biar langsung hidup
	for x in range(8, 19):
		_place_free(Vector2i(x, 13), "road")
	for y in range(8, 19):
		_place_free(Vector2i(13, y), "road")
	_place_free(Vector2i(11, 12), "house")
	_place_free(Vector2i(12, 12), "house")
	_place_free(Vector2i(14, 12), "house")
	_place_free(Vector2i(15, 12), "shop")
	_place_free(Vector2i(12, 14), "house")
	_place_free(Vector2i(14, 14), "park")
	_place_free(Vector2i(11, 14), "house")
	_place_free(Vector2i(17, 12), "power")
	_place_free(Vector2i(9, 14), "water")
	population = 40.0
	compute_stats()
	if announce:
		show_toast("Kota baru dimulai. Semoga NeoKota makin makmur!")

func _place_free(cell: Vector2i, kind: String) -> void:
	grid[cell] = kind
	trees.erase(cell)

# ---------- Konversi koordinat isometrik ----------
func iso_center(cell: Vector2i) -> Vector2:
	var wx := float(cell.x - cell.y) * TILE_W * 0.5
	var wy := float(cell.x + cell.y) * TILE_H * 0.5
	return Vector2(wx, wy) * zoom + cam_offset

func screen_to_cell(screen_pos: Vector2) -> Vector2i:
	var p := (screen_pos - cam_offset) / zoom
	var gx := (p.x / (TILE_W * 0.5) + p.y / (TILE_H * 0.5)) * 0.5
	var gy := (p.y / (TILE_H * 0.5) - p.x / (TILE_W * 0.5)) * 0.5
	# Pusat tile ada di koordinat bulat, jadi geser setengah tile
	return Vector2i(floori(gx + 0.5), floori(gy + 0.5))

func in_grid(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < GRID_W and cell.y < GRID_H

func neighbors(cell: Vector2i) -> Array:
	return [cell + Vector2i(1, 0), cell + Vector2i(-1, 0), cell + Vector2i(0, 1), cell + Vector2i(0, -1)]

func has_road_access(cell: Vector2i) -> bool:
	for n in neighbors(cell):
		if grid.get(n, "") == "road":
			return true
	return false

func is_active(cell: Vector2i, kind: String) -> bool:
	if kind in ["road", "park", "power", "water"]:
		return true
	return has_road_access(cell)

# ---------- Ekonomi & statistik ----------
func compute_stats() -> void:
	var pop_cap := 0
	var jobs := 0
	var power_prod := 0
	var power_use := 0
	var water_prod := 0
	var water_use := 0
	var upkeep := 0
	var homes := 0
	var happy_homes := 0.0
	var has_school := false
	var has_hospital := false
	for cell in grid:
		var kind: String = grid[cell]
		var b: Dictionary = BUILDINGS[kind]
		upkeep += int(b["upkeep"])
		if not is_active(cell, kind):
			continue
		pop_cap += int(b["pop"])
		jobs += int(b["jobs"])
		if int(b["power"]) >= 0:
			power_prod += int(b["power"])
		else:
			power_use += -int(b["power"])
		if int(b["water"]) >= 0:
			water_prod += int(b["water"])
		else:
			water_use += -int(b["water"])
		if kind == "school":
			has_school = true
		if kind == "hospital":
			has_hospital = true
		if kind in ["house", "apartment"]:
			homes += 1
			var score := 0.0
			if _near_kind(cell, "park", 3):
				score += 1.0
			if _near_kind(cell, "shop", 4):
				score += 0.6
			if _near_kind(cell, "school", 5):
				score += 0.6
			if _near_kind(cell, "hospital", 6):
				score += 0.5
			if _near_kind(cell, "mall", 5):
				score += 0.7
			if _near_kind(cell, "police", 5):
				score += 0.5
			if _near_kind(cell, "fire", 5):
				score += 0.4
			if _near_kind(cell, "factory", 2):
				score -= 1.2
			if _near_kind(cell, "power", 2):
				score -= 0.5
			happy_homes += clampf(score, -1.5, 2.7)
	var happiness := 44.0
	if homes > 0:
		happiness += (happy_homes / float(homes)) * 8.0
	if power_prod >= power_use and power_use > 0:
		happiness += 4.0
	elif power_use > power_prod:
		happiness -= 18.0
	if water_prod >= water_use and water_use > 0:
		happiness += 4.0
	elif water_use > water_prod:
		happiness -= 18.0
	var workers := population * 0.5
	if workers > 10.0:
		var employment := clampf(float(jobs) / workers, 0.0, 1.0)
		happiness += (employment - 0.6) * 22.0
	if has_school:
		happiness += 3.0
	if has_hospital:
		happiness += 3.0
	if money < 0:
		happiness -= 10.0
	happiness -= float(tax_rate - 10) * 0.7
	happiness = clampf(happiness, 0.0, 100.0)
	var jobs_filled := mini(jobs, int(workers))
	var income := int((population * 2.2 + float(jobs_filled * 4)) * float(tax_rate) / 10.0)
	stats = {
		"pop_cap": pop_cap, "jobs": jobs, "jobs_filled": jobs_filled,
		"power_prod": power_prod, "power_use": power_use,
		"water_prod": water_prod, "water_use": water_use,
		"upkeep": upkeep, "income": income, "net": income - upkeep,
		"happiness": happiness,
	}

func _near_kind(cell: Vector2i, kind: String, radius: int) -> bool:
	for dx in range(-radius, radius + 1):
		for dy in range(-radius, radius + 1):
			if grid.get(cell + Vector2i(dx, dy), "") == kind:
				return true
	return false

func monthly_tick() -> void:
	month += 1
	compute_stats()
	money += int(stats["net"])
	# Penduduk tumbuh/menyusut menuju kapasitas, dipengaruhi kebahagiaan & utilitas
	var cap := float(stats["pop_cap"])
	var utilities_ok := int(stats["power_prod"]) >= int(stats["power_use"]) and int(stats["water_prod"]) >= int(stats["water_use"])
	var target := cap
	if not utilities_ok:
		target = cap * 0.55
	if float(stats["happiness"]) < 35.0:
		target = cap * 0.6
	var rate := 0.25 if target > population else 0.4
	population = move_toward(population, target, maxf(8.0, absf(target - population) * rate))
	_random_event()
	compute_stats()
	history_pop.append(population)
	history_money.append(float(money))
	if history_pop.size() > 60:
		history_pop.pop_front()
		history_money.pop_front()
	_check_mission()
	if money < -3000:
		show_toast("Kas kota minus parah! Bangun kantor/toko/pabrik buat pajak, atau hancurkan bangunan boros.")

func _random_event() -> void:
	if rng.randf() > 0.14:
		return
	var roll := rng.randf()
	if roll < 0.4:
		var bonus := 400 + int(population)
		money += bonus
		show_toast("Festival NeoKota meriah! Pemasukan ekstra $%s." % fmt(bonus))
		play_sound("cash")
	elif roll < 0.7 and float(stats["happiness"]) >= 65.0:
		money += 1500
		show_toast("Investor kagum sama kotamu, donasi $1.500 masuk kas!")
		play_sound("cash")
	else:
		var candidates: Array = []
		for cell in grid:
			if grid[cell] not in ["road", "park"]:
				candidates.append(cell)
		if candidates.is_empty():
			return
		var victim: Vector2i = candidates[rng.randi() % candidates.size()]
		var kind: String = grid[victim]
		if raining or _near_kind(victim, "fire", 7) or (_near_kind(victim, "hospital", 6) and rng.randf() < 0.6):
			show_toast("Kebakaran kecil di %s berhasil dipadamkan cepat. Untung ada pemadam/hujan/RS dekat!" % BUILDINGS[kind]["name"])
		else:
			grid.erase(victim)
			spawn_smoke(iso_center(victim), 26)
			show_toast("Kebakaran! %s hangus. Bangun RS di dekat permukiman buat pencegahan." % BUILDINGS[kind]["name"])
			play_sound("demolish")

func _check_mission() -> void:
	if mission_idx >= MISSIONS.size():
		return
	var m: Dictionary = MISSIONS[mission_idx]
	var value := 0.0
	match String(m["stat"]):
		"pop": value = population
		"jobs": value = float(stats["jobs"])
		"happiness": value = float(stats["happiness"])
		"money": value = float(money)
	if value >= float(m["target"]):
		money += int(m["reward"])
		show_toast("MISI SELESAI: %s  (+$%s)" % [m["text"], fmt(int(m["reward"]))])
		play_sound("cash")
		mission_idx += 1

func fmt(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "." + s.right(3) + out
		s = s.left(s.length() - 3)
	out = s + out
	return ("-" if n < 0 else "") + out

func show_toast(text: String) -> void:
	toast = text
	toast_timer = 6.0

# ---------- Loop utama ----------
func _process(delta: float) -> void:
	day_time = fmod(day_time + delta / 90.0, 1.0)
	if toast_timer > 0.0:
		toast_timer -= delta
	if speed > 0:
		month_timer += delta * float(speed)
		if month_timer >= 5.0:
			month_timer = 0.0
			monthly_tick()
	# Geser kamera pakai tombol panah
	var pan := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT): pan.x += 1.0
	if Input.is_key_pressed(KEY_RIGHT): pan.x -= 1.0
	if Input.is_key_pressed(KEY_UP): pan.y += 1.0
	if Input.is_key_pressed(KEY_DOWN): pan.y -= 1.0
	cam_offset += pan * 520.0 * delta
	weather_timer -= delta
	if weather_timer <= 0.0:
		raining = not raining and rng.randf() < 0.55
		weather_timer = rng.randf_range(14.0, 30.0) if raining else rng.randf_range(20.0, 45.0)
		if raining:
			show_toast("Hujan turun di NeoKota. Risiko kebakaran turun!")
	if raining:
		for i in 6:
			rain_drops.append(Vector2(rng.randf_range(216, 1280), rng.randf_range(40, 200)))
	for i in range(rain_drops.size() - 1, -1, -1):
		rain_drops[i] = (rain_drops[i] as Vector2) + Vector2(-140, 620) * delta
		if (rain_drops[i] as Vector2).y > 672:
			rain_drops.remove_at(i)
	hover = screen_to_cell(get_global_mouse_position())
	_update_cars(delta)
	_update_smoke(delta)
	queue_redraw()

func _update_cars(delta: float) -> void:
	# Tambah mobil kalau jalan cukup banyak
	var roads: Array = []
	for cell in grid:
		if grid[cell] == "road":
			roads.append(cell)
	var wanted := mini(roads.size() / 3, 26)
	while cars.size() < wanted and not roads.is_empty():
		var start: Vector2i = roads[rng.randi() % roads.size()]
		cars.append({"cell": start, "next": start, "t": rng.randf(), "speed": rng.randf_range(0.7, 1.4),
			"color": Color.from_hsv(rng.randf(), 0.65, 0.95)})
	while cars.size() > wanted:
		cars.pop_back()
	for car in cars:
		car["t"] = float(car["t"]) + delta * float(car["speed"]) * float(maxi(speed, 1)) * 0.55
		if float(car["t"]) >= 1.0:
			car["t"] = 0.0
			car["cell"] = car["next"]
			var options: Array = []
			for n in neighbors(car["cell"]):
				if grid.get(n, "") == "road":
					options.append(n)
			car["next"] = options[rng.randi() % options.size()] if not options.is_empty() else car["cell"]

func spawn_smoke(pos: Vector2, count: int) -> void:
	for i in count:
		smokes.append({"pos": pos + Vector2(rng.randf_range(-14, 14), rng.randf_range(-8, 8)),
			"vel": Vector2(rng.randf_range(-9, 9), rng.randf_range(-46, -26)),
			"life": rng.randf_range(0.9, 1.8), "max_life": 1.8, "r": rng.randf_range(5.0, 12.0)})

func _update_smoke(delta: float) -> void:
	# Asap rutin dari pabrik & pembangkit
	if rng.randf() < delta * 6.0:
		for cell in grid:
			if grid[cell] in ["factory", "power"] and rng.randf() < 0.4:
				spawn_smoke(iso_center(cell) + Vector2(10, -52) * zoom, 1)
	for i in range(smokes.size() - 1, -1, -1):
		var s: Dictionary = smokes[i]
		s["life"] = float(s["life"]) - delta
		s["pos"] = (s["pos"] as Vector2) + (s["vel"] as Vector2) * delta
		if float(s["life"]) <= 0.0:
			smokes.remove_at(i)

# ---------- Input ----------
func toolbar_rect(i: int) -> Rect2:
	return Rect2(10, 56 + i * 38, 196, 35)

func tax_button_rect(i: int) -> Rect2:
	return Rect2(1136 + i * 62, 166, 56, 30)

func minimap_rect() -> Rect2:
	return Rect2(1021, 238, 240, 152)

func bottom_button_rect(i: int) -> Rect2:
	# 0..3 kecepatan, 4 simpan, 5 muat, 6 kota baru (di kanan bawah)
	return Rect2(846 + i * 61, 680, 56, 32)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_zoom_at(mb.position, 1.12)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_zoom_at(mb.position, 1.0 / 1.12)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_handle_click(mb.position)
			else:
				painting = false
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if mm.button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE):
			cam_offset += mm.relative
		elif painting and (mm.button_mask & MOUSE_BUTTON_MASK_LEFT):
			var cell := screen_to_cell(mm.position)
			if cell != last_paint:
				last_paint = cell
				_apply_tool(cell)
	elif event is InputEventKey:
		var k := event as InputEventKey
		if not k.pressed or k.echo:
			return
		match k.keycode:
			KEY_ESCAPE: tool = "select"
			KEY_B: tool = "bulldoze"
			KEY_G: show_chart = not show_chart
			KEY_MINUS: _change_tax(-1)
			KEY_EQUAL: _change_tax(1)
			KEY_SPACE: speed = 0 if speed > 0 else 1
			KEY_F:
				var mode := DisplayServer.window_get_mode()
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if mode == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
			KEY_M:
				muted = not muted
				AudioServer.set_bus_mute(0, muted)
				show_toast("Suara " + ("dimatikan." if muted else "dinyalakan."))
			KEY_S:
				if k.ctrl_pressed:
					save_city()
			_:
				for kind in BUILDINGS:
					if OS.get_keycode_string(k.keycode) == String(BUILDINGS[kind]["key"]):
						tool = kind
						play_sound("click")

func _change_tax(delta_tax: int) -> void:
	tax_rate = clampi(tax_rate + delta_tax, 0, 25)
	compute_stats()
	show_toast("Pajak kota sekarang %d%%. %s" % [tax_rate,
		"Pemasukan naik, warga agak gerah." if delta_tax > 0 else "Warga senang, pemasukan turun."])
	play_sound("click")

func city_level() -> Array:
	var levels := [[0, "Dusun"], [100, "Desa"], [300, "Kota Kecil"], [700, "Kota"],
		[1500, "Kota Besar"], [3000, "Metropolis"], [6000, "NeoKota Megah"]]
	var current: Array = levels[0]
	var next_target := -1
	for i in levels.size():
		if population >= float(levels[i][0]):
			current = levels[i]
			next_target = int(levels[i + 1][0]) if i + 1 < levels.size() else -1
	return [current[1], next_target]

func _zoom_at(screen_pos: Vector2, factor: float) -> void:
	var before := (screen_pos - cam_offset) / zoom
	zoom = clampf(zoom * factor, 0.45, 2.0)
	cam_offset = screen_pos - before * zoom

func _handle_click(pos: Vector2) -> void:
	for i in TOOL_ORDER.size():
		if toolbar_rect(i).has_point(pos):
			tool = TOOL_ORDER[i]
			play_sound("click")
			return
	for i in 7:
		if bottom_button_rect(i).has_point(pos):
			match i:
				0: speed = 0
				1: speed = 1
				2: speed = 2
				3: speed = 3
				4: save_city()
				5: load_city()
				6: new_city(true)
			play_sound("click")
			return
	for i in 2:
		if tax_button_rect(i).has_point(pos):
			_change_tax(-1 if i == 0 else 1)
			return
	if minimap_rect().has_point(pos):
		var mr := minimap_rect()
		var cell := Vector2i(
			clampi(int((pos.x - mr.position.x) / mr.size.x * GRID_W), 0, GRID_W - 1),
			clampi(int((pos.y - mr.position.y) / mr.size.y * GRID_H), 0, GRID_H - 1))
		cam_offset += Vector2(748, 362) - iso_center(cell)
		selected = cell
		play_sound("click")
		return
	if pos.x < 216 or pos.y < 52 or pos.y > 672:
		return
	var cell := screen_to_cell(pos)
	painting = tool in ["road", "park", "bulldoze"]
	last_paint = cell
	_apply_tool(cell)

func _apply_tool(cell: Vector2i) -> void:
	if not in_grid(cell):
		return
	if tool == "select":
		selected = cell
		play_sound("click")
		return
	if tool == "bulldoze":
		if grid.has(cell):
			var kind: String = grid[cell]
			grid.erase(cell)
			spawn_smoke(iso_center(cell), 12)
			show_toast("%s dihancurkan." % BUILDINGS[kind]["name"])
			play_sound("demolish")
			compute_stats()
		return
	var b: Dictionary = BUILDINGS[tool]
	if grid.has(cell):
		if not painting:
			show_toast("Lahan sudah terisi %s. Hancurkan dulu pakai alat Bulldoze (B)." % BUILDINGS[grid[cell]]["name"])
			play_sound("error")
		return
	if money < int(b["cost"]):
		if not painting:
			show_toast("Uang kurang! %s butuh $%s." % [b["name"], fmt(int(b["cost"]))])
			play_sound("error")
		painting = false
		return
	money -= int(b["cost"])
	_place_free(cell, tool)
	selected = cell
	play_sound("build")
	if tool not in ["road", "park", "power", "water"] and not has_road_access(cell):
		show_toast("%s terbangun tapi belum aktif — sambungkan jalan ke sebelahnya." % b["name"])
	compute_stats()
	_check_mission()

# ---------- Simpan / muat ----------
func save_city() -> void:
	var cells: Array = []
	for cell in grid:
		cells.append([cell.x, cell.y, grid[cell]])
	var data := {"cells": cells, "money": money, "population": population,
		"month": month, "mission_idx": mission_idx, "tax_rate": tax_rate}
	var f := FileAccess.open("user://neokota_save.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		show_toast("Kota tersimpan. Aman, Wali Kota!")
	else:
		show_toast("Gagal menyimpan kota.")

func load_city() -> void:
	if not FileAccess.file_exists("user://neokota_save.json"):
		show_toast("Belum ada simpanan kota.")
		play_sound("error")
		return
	var f := FileAccess.open("user://neokota_save.json", FileAccess.READ)
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		show_toast("File simpanan rusak.")
		return
	grid.clear()
	trees.clear()
	for entry in parsed.get("cells", []):
		var cell := Vector2i(int(entry[0]), int(entry[1]))
		if in_grid(cell) and BUILDINGS.has(String(entry[2])):
			grid[cell] = String(entry[2])
	money = int(parsed.get("money", 12000))
	population = float(parsed.get("population", 0.0))
	month = int(parsed.get("month", 0))
	mission_idx = int(parsed.get("mission_idx", 0))
	tax_rate = clampi(int(parsed.get("tax_rate", 10)), 0, 25)
	compute_stats()
	show_toast("Kota dimuat. Selamat bekerja lagi!")

# ---------- Suara prosedural ----------
func _make_wav(freq_start: float, freq_end: float, duration: float, noise: bool) -> AudioStreamWAV:
	var rate := 22050
	var frames := int(rate * duration)
	var data := PackedByteArray()
	data.resize(frames)
	for i in frames:
		var t := float(i) / rate
		var frac := float(i) / float(frames)
		var freq := lerpf(freq_start, freq_end, frac)
		var sample := rng.randf_range(-1.0, 1.0) if noise else sin(TAU * freq * t)
		var envelope := 1.0 - frac
		data[i] = int(128.0 + sample * envelope * 90.0)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

func _make_sounds() -> void:
	sounds["click"] = _make_wav(700.0, 900.0, 0.06, false)
	sounds["build"] = _make_wav(320.0, 640.0, 0.16, false)
	sounds["error"] = _make_wav(220.0, 140.0, 0.20, false)
	sounds["cash"] = _make_wav(880.0, 1320.0, 0.22, false)
	sounds["demolish"] = _make_wav(0.0, 0.0, 0.35, true)

func play_sound(sound_name: String) -> void:
	if muted or not sounds.has(sound_name):
		return
	var p: AudioStreamPlayer = audio_players[audio_idx]
	audio_idx = (audio_idx + 1) % audio_players.size()
	p.stream = sounds[sound_name]
	p.pitch_scale = rng.randf_range(0.94, 1.06)
	p.play()

# ---------- Gambar dunia ----------
func diamond(center: Vector2, w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([
		center + Vector2(0, -h * 0.5), center + Vector2(w * 0.5, 0),
		center + Vector2(0, h * 0.5), center + Vector2(-w * 0.5, 0)])

func _draw() -> void:
	_draw_background()
	# Tanah dulu semua, baru objek urut belakang-ke-depan (painter's algorithm)
	for x in GRID_W:
		for y in GRID_H:
			_draw_ground(Vector2i(x, y))
	for s in range(GRID_W + GRID_H - 1):
		for x in GRID_W:
			var y := s - x
			if y < 0 or y >= GRID_H:
				continue
			var cell := Vector2i(x, y)
			if trees.has(cell) and not grid.has(cell):
				_draw_tree(iso_center(cell), 1.0)
			if grid.has(cell):
				_draw_building(cell, grid[cell])
	_draw_cars()
	for s in smokes:
		var a := clampf(float(s["life"]) / float(s["max_life"]), 0.0, 1.0) * 0.35
		draw_circle(s["pos"], float(s["r"]) * zoom, Color(0.75, 0.78, 0.85, a))
	_draw_hover()
	_draw_night_tint()
	if raining:
		for drop in rain_drops:
			draw_line(drop, (drop as Vector2) + Vector2(-4, 16), Color(0.65, 0.85, 1.0, 0.55), 1.6)
		draw_rect(Rect2(216, 52, 1064, 620), Color(0.10, 0.16, 0.30, 0.14))
	_draw_ui()

func _draw_background() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.04, 0.10, 0.16))
	# Laut / daratan jauh di sekeliling pulau kota
	var island := PackedVector2Array([
		iso_center(Vector2i(0, 0)) + Vector2(0, -70) * zoom,
		iso_center(Vector2i(GRID_W - 1, 0)) + Vector2(90, 0) * zoom,
		iso_center(Vector2i(GRID_W - 1, GRID_H - 1)) + Vector2(0, 80) * zoom,
		iso_center(Vector2i(0, GRID_H - 1)) + Vector2(-90, 0) * zoom])
	draw_colored_polygon(island, Color(0.10, 0.32, 0.22))

func _draw_ground(cell: Vector2i) -> void:
	var c := iso_center(cell)
	var kind: String = grid.get(cell, "")
	var checker := (cell.x + cell.y) % 2 == 0
	var col := Color(0.16, 0.48, 0.28) if checker else Color(0.14, 0.44, 0.26)
	if kind == "park":
		col = Color(0.20, 0.62, 0.32)
	elif kind == "road":
		col = Color(0.16, 0.17, 0.20)
	elif kind != "":
		col = Color(0.55, 0.58, 0.62) if checker else Color(0.50, 0.53, 0.57)
	draw_colored_polygon(diamond(c, TILE_W * zoom, TILE_H * zoom), col)
	if kind == "road":
		# Garis tengah ke jalan tetangga
		for n in neighbors(cell):
			if grid.get(n, "") == "road":
				var edge := (iso_center(n) - c) * 0.5
				draw_line(c, c + edge, Color(0.98, 0.85, 0.35), 2.5 * zoom)
		draw_circle(c, 2.0 * zoom, Color(0.98, 0.85, 0.35))
	if kind == "park":
		_draw_tree(c + Vector2(-13, -3) * zoom, 0.85)
		_draw_tree(c + Vector2(12, 2) * zoom, 1.0)
		_draw_tree(c + Vector2(0, 7) * zoom, 0.7)
		draw_circle(c + Vector2(4, -6) * zoom, 3.0 * zoom, Color(0.98, 0.55, 0.75))

func _draw_tree(pos: Vector2, scale_factor: float) -> void:
	var s := zoom * scale_factor
	draw_line(pos, pos + Vector2(0, -12) * s, Color(0.40, 0.26, 0.15), 3.0 * s)
	draw_circle(pos + Vector2(0, -20) * s, 11.0 * s, Color(0.12, 0.55, 0.28))
	draw_circle(pos + Vector2(-7, -14) * s, 8.0 * s, Color(0.16, 0.65, 0.33))
	draw_circle(pos + Vector2(7, -15) * s, 8.0 * s, Color(0.10, 0.48, 0.24))

func _draw_box(c: Vector2, w: float, h: float, height: float, base: Color) -> void:
	# Kotak isometrik: muka kiri gelap, muka kanan terang, atap paling terang
	var top := diamond(c + Vector2(0, -height), w, h)
	var ground := diamond(c, w, h)
	var left := PackedVector2Array([ground[3], ground[2], top[2], top[3]])
	var right := PackedVector2Array([ground[2], ground[1], top[1], top[2]])
	draw_colored_polygon(left, base.darkened(0.28))
	draw_colored_polygon(right, base.darkened(0.08))
	draw_colored_polygon(top, base.lightened(0.22))
	_draw_windows(left, base)
	_draw_windows(right, base)

func _draw_windows(face: PackedVector2Array, base: Color) -> void:
	# face: [bawah-kiri, bawah-kanan, atas-kanan, atas-kiri]
	var night := _night_amount()
	var win_col := Color(1.0, 0.85, 0.40) if night > 0.45 else Color(0.75, 0.92, 1.0, 0.85)
	var height_px := face[0].distance_to(face[3])
	var rows := clampi(int(height_px / (17.0 * zoom)), 0, 6)
	for r in rows:
		for col_i in 3:
			var u := 0.22 + float(col_i) * 0.28
			var v := 0.18 + float(r) * (0.72 / float(maxi(rows, 1)))
			var bottom := face[0].lerp(face[1], u)
			var top := face[3].lerp(face[2], u)
			var p := bottom.lerp(top, v)
			draw_rect(Rect2(p - Vector2(2.6, 3.4) * zoom, Vector2(5.2, 6.8) * zoom), win_col)

func _draw_building(cell: Vector2i, kind: String) -> void:
	if kind in ["road", "park"]:
		return
	var c := iso_center(cell)
	var b: Dictionary = BUILDINGS[kind]
	var height := float(b["height"]) * zoom
	var base: Color = b["color"]
	var active := is_active(cell, kind)
	if not active:
		base = base.lerp(Color(0.45, 0.45, 0.48), 0.65)
	match kind:
		"house":
			_draw_box(c, TILE_W * 0.72 * zoom, TILE_H * 0.72 * zoom, height, base)
			# Atap segitiga
			var roof := PackedVector2Array([
				c + Vector2(-24, -height) * zoom, c + Vector2(0, -height / zoom - 16) * zoom,
				c + Vector2(24, -height) * zoom])
			roof[1] = c + Vector2(0, -height - 16.0 * zoom)
			draw_colored_polygon(roof, Color(0.80, 0.30, 0.25))
		"water":
			# Kaki menara + tangki
			for dx in [-14.0, 14.0]:
				draw_line(c + Vector2(dx, 0) * zoom, c + Vector2(dx * 0.5, -height) * zoom, Color(0.35, 0.40, 0.48), 3.5 * zoom)
			draw_circle(c + Vector2(0, -height - 12) * zoom, 19.0 * zoom, base)
			draw_circle(c + Vector2(-6, -height - 18) * zoom, 7.0 * zoom, base.lightened(0.35))
		"power":
			_draw_box(c, TILE_W * 0.84 * zoom, TILE_H * 0.84 * zoom, height * 0.62, base)
			# Cerobong
			var chim := Rect2(c + Vector2(8, -height) * zoom, Vector2(13, height * 0.55))
			draw_rect(chim, Color(0.55, 0.38, 0.30))
			draw_rect(Rect2(chim.position, Vector2(chim.size.x, 7.0 * zoom)), Color(0.85, 0.30, 0.25))
			_draw_label(c + Vector2(-12, -height * 0.30), "⚡", 20, Color(0.25, 0.20, 0.05))
		"factory":
			_draw_box(c, TILE_W * 0.88 * zoom, TILE_H * 0.88 * zoom, height, base)
			var chim2 := Rect2(c + Vector2(12, -height - 26) * zoom, Vector2(11, 30.0 * zoom))
			draw_rect(chim2, Color(0.45, 0.35, 0.30))
			draw_rect(Rect2(chim2.position, Vector2(chim2.size.x, 6.0 * zoom)), Color(0.85, 0.30, 0.25))
		"hospital":
			_draw_box(c, TILE_W * 0.82 * zoom, TILE_H * 0.82 * zoom, height, base)
			var p := c + Vector2(0, -height * 0.55)
			draw_rect(Rect2(p - Vector2(3, 11) * zoom, Vector2(6, 22) * zoom), Color(0.90, 0.20, 0.25))
			draw_rect(Rect2(p - Vector2(11, 3) * zoom, Vector2(22, 6) * zoom), Color(0.90, 0.20, 0.25))
		"office":
			_draw_box(c, TILE_W * 0.66 * zoom, TILE_H * 0.66 * zoom, height, base)
			draw_line(c + Vector2(0, -height), c + Vector2(0, -height - 20.0 * zoom), Color(0.85, 0.90, 0.95), 2.5 * zoom)
			draw_circle(c + Vector2(0, -height - 22.0 * zoom), 3.5 * zoom, Color(0.98, 0.30, 0.35))
		"shop":
			_draw_box(c, TILE_W * 0.80 * zoom, TILE_H * 0.80 * zoom, height, base)
			_draw_label(c + Vector2(0, -height - 8.0 * zoom), "TOKO", 13, Color(1, 1, 1))
		"mall":
			_draw_box(c, TILE_W * 0.90 * zoom, TILE_H * 0.90 * zoom, height, base)
			_draw_label(c + Vector2(0, -height - 8.0 * zoom), "MALL", 14, Color(1, 1, 1))
		"police":
			_draw_box(c, TILE_W * 0.80 * zoom, TILE_H * 0.80 * zoom, height, base)
			_draw_label(c + Vector2(0, -height - 8.0 * zoom), "POLISI", 12, Color(1, 1, 1))
		"fire":
			_draw_box(c, TILE_W * 0.80 * zoom, TILE_H * 0.80 * zoom, height, base)
			_draw_label(c + Vector2(0, -height - 8.0 * zoom), "PEMADAM", 12, Color(1, 1, 1))
		"school":
			_draw_box(c, TILE_W * 0.84 * zoom, TILE_H * 0.84 * zoom, height, base)
			_draw_label(c + Vector2(0, -height - 8.0 * zoom), "SEKOLAH", 12, Color(1, 1, 1))
		_:
			_draw_box(c, TILE_W * 0.74 * zoom, TILE_H * 0.74 * zoom, height, base)
	if not active:
		_draw_label(c + Vector2(0, -height - 26.0 * zoom), "!", 22, Color(0.98, 0.35, 0.30))

func _draw_label(pos: Vector2, text: String, size: int, color: Color) -> void:
	var scaled := int(float(size) * clampf(zoom, 0.7, 1.3))
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, scaled).x
	draw_string(font, pos - Vector2(w * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, scaled, color)

func _draw_cars() -> void:
	for car in cars:
		var a := iso_center(car["cell"])
		var bpos := iso_center(car["next"])
		var p := a.lerp(bpos, float(car["t"]))
		# Geser sedikit ke lajur kanan
		var dir := (bpos - a).normalized()
		p += Vector2(-dir.y, dir.x) * 5.0 * zoom
		draw_circle(p + Vector2(0, -3) * zoom, 6.5 * zoom, car["color"])
		draw_circle(p + Vector2(0, -5) * zoom, 3.8 * zoom, (car["color"] as Color).lightened(0.35))

func _draw_hover() -> void:
	if in_grid(hover) and get_global_mouse_position().x > 216 and get_global_mouse_position().y > 52:
		var c := iso_center(hover)
		var ok := true
		if tool not in ["select", "bulldoze"]:
			ok = not grid.has(hover) and money >= int(BUILDINGS[tool]["cost"])
		var col := Color(0.35, 0.98, 0.55, 0.9) if ok else Color(0.98, 0.35, 0.30, 0.9)
		if tool == "bulldoze":
			col = Color(0.98, 0.55, 0.25, 0.95)
		var pts := diamond(c, TILE_W * zoom, TILE_H * zoom)
		pts.append(pts[0])
		draw_polyline(pts, col, 2.5)
	if in_grid(selected) and grid.has(selected):
		var pts2 := diamond(iso_center(selected), TILE_W * zoom * 1.04, TILE_H * zoom * 1.04)
		pts2.append(pts2[0])
		draw_polyline(pts2, Color(1, 1, 1, 0.85), 2.0)

func _night_amount() -> float:
	# 0 = siang penuh, 1 = malam penuh
	return clampf((0.5 - cos(day_time * TAU)) * 1.4 - 0.25, 0.0, 1.0)

func _draw_night_tint() -> void:
	var n := _night_amount()
	if n > 0.02:
		draw_rect(Rect2(216, 52, 1064, 620), Color(0.02, 0.04, 0.18, n * 0.38))

# ---------- Antarmuka ----------
func _text(pos: Vector2, text: String, size: int, color: Color) -> void:
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _text_center(rect: Rect2, text: String, size: int, color: Color) -> void:
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(font, Vector2(rect.position.x + (rect.size.x - w) * 0.5, rect.position.y + rect.size.y * 0.5 + size * 0.36),
		text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _panel(rect: Rect2, fill: Color) -> void:
	draw_rect(rect, fill)
	draw_rect(rect, Color(1, 1, 1, 0.14), false, 1.5)

func _draw_ui() -> void:
	var mouse := get_global_mouse_position()
	# Bilah atas: statistik kota
	_panel(Rect2(0, 0, 1280, 52), Color(0.05, 0.08, 0.16, 0.96))
	_text(Vector2(12, 34), "NEOKOTA BUILDER v1.1", 17, Color(0.40, 0.90, 0.98))
	var date_text := "%s %d" % [MONTH_NAMES[month % 12], 2099 + month / 12]
	var net := int(stats.get("net", 0))
	var lines := [
		["Uang", "$" + fmt(money) + ("  (%s$%s/bln)" % ["+" if net >= 0 else "-", fmt(absi(net))]),
			Color(0.45, 0.98, 0.55) if money >= 0 else Color(0.98, 0.40, 0.35)],
		["Penduduk", fmt(int(population)) + " / " + fmt(int(stats.get("pop_cap", 0))), Color(1, 1, 1)],
		["Kerja", "%d / %d" % [int(stats.get("jobs_filled", 0)), int(stats.get("jobs", 0))], Color(1, 1, 1)],
		["Bahagia", "%d%%" % int(stats.get("happiness", 0)), Color(0.98, 0.85, 0.40)],
		["Listrik", "%d/%d" % [int(stats.get("power_use", 0)), int(stats.get("power_prod", 0))],
			Color(0.98, 0.40, 0.35) if int(stats.get("power_use", 0)) > int(stats.get("power_prod", 0)) else Color(1, 1, 1)],
		["Air", "%d/%d" % [int(stats.get("water_use", 0)), int(stats.get("water_prod", 0))],
			Color(0.98, 0.40, 0.35) if int(stats.get("water_use", 0)) > int(stats.get("water_prod", 0)) else Color(1, 1, 1)],
		["Tanggal", date_text, Color(0.75, 0.85, 1.0)],
	]
	var widths := [195.0, 130.0, 100.0, 100.0, 100.0, 90.0, 115.0]
	var x := 242.0
	for i in lines.size():
		var entry: Array = lines[i]
		_text(Vector2(x, 21), String(entry[0]), 12, Color(0.62, 0.72, 0.88))
		_text(Vector2(x, 42), String(entry[1]), 16, entry[2])
		x += widths[i]
	# Toolbar kiri
	_panel(Rect2(0, 52, 216, 620), Color(0.05, 0.08, 0.16, 0.94))
	for i in TOOL_ORDER.size():
		var kind: String = TOOL_ORDER[i]
		var rect := toolbar_rect(i)
		var is_selected := tool == kind
		var fill := Color(0.13, 0.35, 0.55) if is_selected else Color(0.10, 0.14, 0.24)
		if rect.has_point(mouse) and not is_selected:
			fill = Color(0.16, 0.22, 0.36)
		_panel(rect, fill)
		if kind == "select":
			_text(Vector2(rect.position.x + 12, rect.position.y + 23), "Pilih / Lihat", 15, Color(1, 1, 1))
			_text(Vector2(rect.position.x + 152, rect.position.y + 23), "Esc", 13, Color(0.62, 0.72, 0.88))
		elif kind == "bulldoze":
			draw_circle(rect.position + Vector2(20, 18), 9, Color(0.98, 0.55, 0.25))
			_text(Vector2(rect.position.x + 38, rect.position.y + 23), "Hancurkan", 15, Color(1, 1, 1))
			_text(Vector2(rect.position.x + 170, rect.position.y + 23), "B", 13, Color(0.62, 0.72, 0.88))
		else:
			var b: Dictionary = BUILDINGS[kind]
			draw_rect(Rect2(rect.position + Vector2(10, 8), Vector2(19, 19)), b["color"])
			_text(Vector2(rect.position.x + 38, rect.position.y + 17), String(b["name"]), 14, Color(1, 1, 1))
			var cost_col := Color(0.45, 0.98, 0.55) if money >= int(b["cost"]) else Color(0.98, 0.45, 0.40)
			_text(Vector2(rect.position.x + 38, rect.position.y + 31), "$" + fmt(int(b["cost"])), 12, cost_col)
			_text(Vector2(rect.position.x + 170, rect.position.y + 23), String(b["key"]), 13, Color(0.62, 0.72, 0.88))
	# Panel misi kanan atas
	_panel(Rect2(1012, 60, 258, 94), Color(0.05, 0.08, 0.16, 0.90))
	_text(Vector2(1026, 84), "MISI WALI KOTA", 13, Color(0.98, 0.85, 0.40))
	if mission_idx < MISSIONS.size():
		var m: Dictionary = MISSIONS[mission_idx]
		_text(Vector2(1026, 108), String(m["text"]), 16, Color(1, 1, 1))
		_text(Vector2(1026, 128), "Hadiah: $" + fmt(int(m["reward"])), 13, Color(0.45, 0.98, 0.55))
	else:
		_text(Vector2(1026, 108), "Semua misi selesai!", 16, Color(0.45, 0.98, 0.55))
		_text(Vector2(1026, 128), "NeoKota jadi kota impian.", 13, Color(0.75, 0.85, 1.0))
	var level_info := city_level()
	var level_text := "Level: %s" % level_info[0]
	if int(level_info[1]) > 0:
		level_text += "  (naik di %s penduduk)" % fmt(int(level_info[1]))
	_text(Vector2(1026, 147), level_text, 12, Color(0.40, 0.90, 0.98))
	# Panel pajak
	_panel(Rect2(1012, 160, 258, 42), Color(0.05, 0.08, 0.16, 0.90))
	_text(Vector2(1026, 187), "Pajak: %d%%" % tax_rate, 16, Color(1, 1, 1))
	for i in 2:
		var trect := tax_button_rect(i)
		_panel(trect, Color(0.16, 0.22, 0.36) if trect.has_point(mouse) else Color(0.10, 0.14, 0.24))
		_text_center(trect, "−" if i == 0 else "+", 18, Color(1, 1, 1))
	# Minimap (klik buat lompat kamera)
	_panel(Rect2(1012, 208, 258, 190), Color(0.05, 0.08, 0.16, 0.90))
	_text(Vector2(1026, 230), "PETA KOTA (klik buat lompat)", 12, Color(0.62, 0.72, 0.88))
	var mr := minimap_rect()
	draw_rect(mr, Color(0.10, 0.30, 0.18))
	var cw := mr.size.x / GRID_W
	var ch := mr.size.y / GRID_H
	for cell in grid:
		var kind3: String = grid[cell]
		draw_rect(Rect2(mr.position + Vector2(cell.x * cw, cell.y * ch), Vector2(cw - 0.5, ch - 0.5)),
			BUILDINGS[kind3]["color"])
	if in_grid(selected):
		draw_rect(Rect2(mr.position + Vector2(selected.x * cw, selected.y * ch), Vector2(cw, ch)),
			Color(1, 1, 1), false, 1.5)
	# Info alat / bangunan terpilih di kiri bawah area main
	var info := ""
	if tool in BUILDINGS:
		var b2: Dictionary = BUILDINGS[tool]
		info = "%s — $%s, perawatan $%s/bln. %s" % [b2["name"], fmt(int(b2["cost"])), fmt(int(b2["upkeep"])), b2["desc"]]
	elif tool == "bulldoze":
		info = "Hancurkan — klik bangunan buat merobohkannya."
	elif in_grid(selected) and grid.has(selected):
		var kind2: String = grid[selected]
		var b3: Dictionary = BUILDINGS[kind2]
		info = "%s di (%d, %d)%s — perawatan $%s/bln. %s" % [b3["name"], selected.x, selected.y,
			"" if is_active(selected, kind2) else " [BELUM AKTIF: butuh jalan di sebelahnya]",
			fmt(int(b3["upkeep"])), b3["desc"]]
	else:
		info = "Klik lahan buat lihat info. Seret klik kanan buat geser kamera, roda mouse buat zoom."
	_panel(Rect2(224, 630, 612, 42), Color(0.05, 0.08, 0.16, 0.88))
	_text(Vector2(236, 656), info, 14, Color(0.90, 0.95, 1.0))
	# Toast
	if toast_timer > 0.0 and toast != "":
		var alpha := clampf(toast_timer, 0.0, 1.0)
		var w := font.get_string_size(toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 36.0
		var rect := Rect2((1280.0 - w) * 0.5 + 108.0, 140, w, 40)
		draw_rect(rect, Color(0.05, 0.10, 0.20, 0.92 * alpha))
		draw_rect(rect, Color(0.40, 0.90, 0.98, alpha), false, 1.5)
		_text_center(rect, toast, 16, Color(1, 1, 1, alpha))
	# Bilah bawah: bantuan + tombol kecepatan/simpan
	_panel(Rect2(0, 672, 1280, 48), Color(0.05, 0.08, 0.16, 0.96))
	_text(Vector2(14, 701), "Klik: bangun  •  Seret: jalan/taman  •  Klik kanan: geser  •  Roda: zoom  •  G: grafik  •  F: layar penuh", 14, Color(0.70, 0.80, 0.95))
	var labels := ["❚❚", "▶", "▶▶", "▶▶▶", "Simpan", "Muat", "Baru"]
	for i in 7:
		var rect := bottom_button_rect(i)
		var active_btn := i == speed
		var fill := Color(0.13, 0.35, 0.55) if active_btn else Color(0.10, 0.14, 0.24)
		if rect.has_point(mouse) and not active_btn:
			fill = Color(0.16, 0.22, 0.36)
		_panel(rect, fill)
		_text_center(rect, labels[i], 13 if i >= 4 else 14, Color(1, 1, 1))
	if show_chart:
		_draw_chart()

func _draw_chart() -> void:
	var rect := Rect2(400, 140, 640, 320)
	_panel(rect, Color(0.04, 0.07, 0.15, 0.96))
	_text(rect.position + Vector2(20, 34), "GRAFIK KOTA (tekan G buat tutup)", 16, Color(0.40, 0.90, 0.98))
	_text(rect.position + Vector2(20, 58), "Hijau: penduduk    Kuning: uang", 13, Color(0.75, 0.85, 1.0))
	if history_pop.size() < 2:
		_text(rect.position + Vector2(20, 110), "Datanya belum cukup, tunggu beberapa bulan ya.", 15, Color(1, 1, 1))
		return
	var plot := Rect2(rect.position + Vector2(24, 76), Vector2(rect.size.x - 48, rect.size.y - 110))
	draw_rect(plot, Color(1, 1, 1, 0.25), false, 1.0)
	for series in [[history_pop, Color(0.45, 0.98, 0.55)], [history_money, Color(0.98, 0.85, 0.40)]]:
		var data: Array = series[0]
		var max_v := 1.0
		var min_v := 0.0
		for v in data:
			max_v = maxf(max_v, float(v))
			min_v = minf(min_v, float(v))
		var pts := PackedVector2Array()
		for i in data.size():
			var px := plot.position.x + plot.size.x * float(i) / float(data.size() - 1)
			var frac := (float(data[i]) - min_v) / maxf(max_v - min_v, 1.0)
			pts.append(Vector2(px, plot.position.y + plot.size.y * (1.0 - frac)))
		draw_polyline(pts, series[1], 2.5)
