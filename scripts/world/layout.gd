class_name Layout
## World layout shared by terrain, region builders, story, minimap.
const SIZE := 1024.0
const HALF := 512.0
const WATER := 0.0
const OUTPOST := {"name": "Meridyen Karakolu", "x": 0.0, "z": 0.0, "r": 85.0, "h": 10.0}
const CITY := {"name": "Neo-Halcyon", "x": 300.0, "z": -40.0, "w": 220.0, "d": 250.0, "h": 4.0}
const PALACE := {"name": "Argent Sarayı", "x": -280.0, "z": -260.0, "r": 75.0, "h": 70.0}
const WILDS := {"name": "Kül Sınırı", "x": -150.0, "z": 210.0}
const LAKE := {"name": "Ayna Gölü", "x": 170.0, "z": 230.0, "r": 65.0}
const FIELD := {"x0": -48.0, "z0": 36.0, "w": 48, "h": 24, "tile": 2.0} # factory grid (tiles)
const SPAWN := Vector3(6, 0, -18)

const WAYPOINTS := [
	{"id": "wp_outpost", "name": "Meridyen Karakolu", "x": 14.0, "z": -24.0},
	{"id": "wp_city", "name": "Neo-Halcyon Meydanı", "x": 290.0, "z": -40.0},
	{"id": "wp_wilds", "name": "Kül Sınırı Kampı", "x": -140.0, "z": 190.0},
	{"id": "wp_palace", "name": "Argent Kapısı", "x": -250.0, "z": -150.0},
	{"id": "wp_ridge", "name": "Solgun Sırt", "x": 40.0, "z": -330.0},
]
const RIFTS := [
	{"id": "rift_a", "x": -80.0, "z": 160.0, "tier": 1}, {"id": "rift_b", "x": 140.0, "z": 110.0, "tier": 1},
	{"id": "rift_c", "x": -200.0, "z": 30.0, "tier": 2}, {"id": "rift_d", "x": 100.0, "z": -250.0, "tier": 2},
	{"id": "rift_e", "x": -360.0, "z": 120.0, "tier": 3}, {"id": "rift_f", "x": 420.0, "z": 200.0, "tier": 3},
]
const CAMPS := [
	{"id": "camp1", "x": -50.0, "z": 150.0, "kind": "husk", "n": 4, "lvl": 1},
	{"id": "camp2", "x": 80.0, "z": 150.0, "kind": "mixed", "n": 5, "lvl": 2},
	{"id": "camp3", "x": -190.0, "z": 260.0, "kind": "mixed", "n": 5, "lvl": 4},
	{"id": "camp4", "x": 190.0, "z": -170.0, "kind": "drone", "n": 4, "lvl": 5},
	{"id": "camp5", "x": -200.0, "z": -110.0, "kind": "knight", "n": 4, "lvl": 7},
	{"id": "camp6", "x": 40.0, "z": -360.0, "kind": "quad", "n": 3, "lvl": 8},
	{"id": "camp7", "x": -380.0, "z": 40.0, "kind": "mixed", "n": 6, "lvl": 9},
	{"id": "camp8", "x": 430.0, "z": -220.0, "kind": "drone", "n": 5, "lvl": 10},
]
const CHESTS := [[-70.0, 110.0], [50.0, 200.0], [220.0, 290.0], [-240.0, 250.0], [-300.0, 30.0], [140.0, -130.0], [380.0, 150.0], [430.0, -120.0],
	[-130.0, -250.0], [20.0, -440.0], [240.0, 320.0], [-420.0, -90.0], [330.0, -200.0], [-60.0, -190.0], [100.0, 330.0], [350.0, 70.0]]
const ORE_NODES := [[-38.0, 44.0, "aurite"], [-26.0, 58.0, "aurite"], [-42.0, 74.0, "ferrium"], [-14.0, 80.0, "ferrium"],
	[22.0, 70.0, "aurite"], [36.0, 52.0, "ferrium"], [40.0, 80.0, "argentum"], [-44.0, 60.0, "argentum"]]

static func in_city(x: float, z: float, pad := 0.0) -> bool:
	return absf(x - CITY.x) < CITY.w * 0.5 + pad and absf(z - CITY.z) < CITY.d * 0.5 + pad

static func region_at(x: float, z: float) -> String:
	if in_city(x, z, 30): return "city"
	if Vector2(x - PALACE.x, z - PALACE.z).length() < 190: return "palace"
	if Vector2(x - OUTPOST.x, z - OUTPOST.z).length() < 130: return "outpost"
	return "wilds"
