class_name CharDB
## Playable roster. Animations come from the Universal Animation Library (retargeted onto VRoid models).
const ELEMENTS := {
	"ember": {"name": "Kor", "color": Color(1.0, 0.48, 0.23)}, "frost": {"name": "Ayaz", "color": Color(0.5, 0.85, 1.0)},
	"void": {"name": "Boşluk", "color": Color(0.69, 0.48, 1.0)}, "flux": {"name": "Akım", "color": Color(1.0, 0.88, 0.31)},
	"physical": {"name": "Fiziksel", "color": Color(0.9, 0.9, 0.9)},
}
# hit: t = time (s) in move, r = range, arc = degrees, d = damage mult, st = stagger, kb = knockback, fx = vfx kind
const SWORD_COMBO := [
	{"anim": "Sword_Regular_A", "speed": 1.3, "dur": 0.42, "cancel": 0.26, "lunge": [0.03, 0.2, 7.0], "hits": [{"t": 0.16, "r": 2.8, "arc": 150, "d": 0.55, "st": 6, "kb": 2, "fx": "slashH"}]},
	{"anim": "Sword_Regular_B", "speed": 1.3, "dur": 0.48, "cancel": 0.3, "lunge": [0.03, 0.2, 7.0], "hits": [{"t": 0.18, "r": 2.8, "arc": 150, "d": 0.6, "st": 6, "kb": 2, "fx": "slashB"}]},
	{"anim": "Sword_Regular_C", "speed": 1.7, "dur": 1.0, "cancel": 0.72, "lunge": [0.1, 0.4, 8.0], "hits": [{"t": 0.3, "r": 3.0, "arc": 360, "d": 0.45, "st": 5, "kb": 1, "fx": "spin"}, {"t": 0.62, "r": 3.2, "arc": 120, "d": 0.8, "st": 10, "kb": 3, "fx": "slashV"}]},
	{"anim": "Sword_Heavy_Combo", "speed": 2.0, "dur": 2.0, "cancel": 1.7, "lunge": [0.1, 1.2, 5.0], "hits": [{"t": 0.45, "r": 3.2, "arc": 160, "d": 0.6, "st": 8, "kb": 2, "fx": "slashH"}, {"t": 0.95, "r": 3.2, "arc": 160, "d": 0.6, "st": 8, "kb": 2, "fx": "slashB"}, {"t": 1.55, "r": 3.6, "arc": 360, "d": 1.4, "st": 20, "kb": 6, "up": 5, "fx": "slashUp", "heavy": true}]},
]
const LANCE_COMBO := [
	{"anim": "Sword_Regular_A", "speed": 1.4, "dur": 0.4, "cancel": 0.24, "lunge": [0.03, 0.18, 9.0], "hits": [{"t": 0.15, "r": 3.8, "arc": 50, "d": 0.55, "st": 6, "kb": 2, "fx": "thrust"}]},
	{"anim": "Melee_Hook", "speed": 1.1, "dur": 0.45, "cancel": 0.3, "lunge": [0.03, 0.2, 8.0], "hits": [{"t": 0.2, "r": 3.6, "arc": 180, "d": 0.7, "st": 7, "kb": 2, "fx": "slashH"}]},
	{"anim": "Sword_Regular_B", "speed": 1.3, "dur": 0.45, "cancel": 0.3, "lunge": [0.03, 0.2, 9.0], "hits": [{"t": 0.12, "r": 3.8, "arc": 50, "d": 0.35, "st": 4, "kb": 1, "fx": "thrust"}, {"t": 0.25, "r": 3.8, "arc": 50, "d": 0.35, "st": 4, "kb": 1, "fx": "thrust"}]},
	{"anim": "Sword_Dash", "speed": 1.5, "dur": 1.0, "cancel": 0.8, "lunge": [0.15, 0.5, 16.0], "hits": [{"t": 0.42, "r": 4.6, "arc": 60, "d": 1.5, "st": 18, "kb": 7, "fx": "thrustBig", "heavy": true}]},
]
const SCYTHE_COMBO := [
	{"anim": "Sword_Regular_B", "speed": 1.1, "dur": 0.5, "cancel": 0.32, "lunge": [0.03, 0.2, 6.0], "hits": [{"t": 0.2, "r": 3.6, "arc": 210, "d": 0.6, "st": 6, "kb": 1, "fx": "slashH"}]},
	{"anim": "Sword_Regular_A", "speed": 1.1, "dur": 0.48, "cancel": 0.3, "lunge": [0.03, 0.2, 6.0], "hits": [{"t": 0.18, "r": 3.6, "arc": 210, "d": 0.6, "st": 6, "kb": 1, "fx": "slashB"}]},
	{"anim": "Sword_Regular_C", "speed": 1.4, "dur": 1.25, "cancel": 1.0, "lunge": [0.0, 0.8, 4.0], "hits": [{"t": 0.25, "r": 3.8, "arc": 360, "d": 0.35, "st": 3, "kb": -1.5, "fx": "spin"}, {"t": 0.5, "r": 3.8, "arc": 360, "d": 0.35, "st": 3, "kb": -1.5, "fx": "spin"}, {"t": 0.85, "r": 4.2, "arc": 100, "d": 1.6, "st": 18, "kb": 5, "fx": "slashV", "heavy": true}]},
]
const PISTOL_COMBO := [
	{"anim": "Pistol_Shoot", "speed": 1.6, "dur": 0.32, "cancel": 0.18, "hits": [{"t": 0.06, "proj": "bullet", "d": 0.24, "st": 2, "kb": 0.4}, {"t": 0.16, "proj": "bullet", "d": 0.24, "st": 2, "kb": 0.4}]},
	{"anim": "Pistol_Shoot", "speed": 1.6, "dur": 0.32, "cancel": 0.18, "hits": [{"t": 0.06, "proj": "bullet", "d": 0.24, "st": 2, "kb": 0.4}, {"t": 0.16, "proj": "bullet", "d": 0.24, "st": 2, "kb": 0.4}]},
	{"anim": "Punch_Cross", "speed": 1.5, "dur": 0.55, "cancel": 0.4, "lunge": [0.05, 0.2, 7.0], "hits": [{"t": 0.25, "r": 3.0, "arc": 120, "d": 0.7, "st": 8, "kb": 4, "fx": "flux"}]},
	{"anim": "Roll", "speed": 1.6, "dur": 0.85, "cancel": 0.75, "lunge": [0.0, 0.3, -9.0], "hits": [{"t": 0.35, "proj": "bullet", "d": 0.35, "st": 3, "kb": 1}, {"t": 0.45, "proj": "bullet", "d": 0.35, "st": 3, "kb": 1}, {"t": 0.55, "proj": "bullet", "d": 0.35, "st": 3, "kb": 1}]},
]
const GREAT_COMBO := [
	{"anim": "Sword_Regular_A", "speed": 0.9, "dur": 0.6, "cancel": 0.42, "lunge": [0.1, 0.3, 5.0], "hits": [{"t": 0.3, "r": 3.6, "arc": 170, "d": 0.95, "st": 12, "kb": 3, "fx": "slashH", "heavy": true}]},
	{"anim": "Sword_Regular_B", "speed": 0.9, "dur": 0.65, "cancel": 0.45, "lunge": [0.1, 0.3, 5.0], "hits": [{"t": 0.32, "r": 3.6, "arc": 170, "d": 1.0, "st": 12, "kb": 3, "fx": "slashB", "heavy": true}]},
	{"anim": "Sword_Attack", "speed": 1.2, "dur": 1.25, "cancel": 1.0, "lunge": [0.3, 0.6, 7.0], "hits": [{"t": 0.7, "r": 4.6, "arc": 360, "d": 2.2, "st": 30, "kb": 8, "up": 4, "fx": "quake", "heavy": true}]},
]
const STAFF_COMBO := [
	{"anim": "Spell_Simple_Shoot", "speed": 1.2, "dur": 0.42, "cancel": 0.28, "hits": [{"t": 0.15, "proj": "orb", "d": 0.45, "st": 4, "kb": 1}]},
	{"anim": "Spell_Simple_Shoot", "speed": 1.2, "dur": 0.42, "cancel": 0.28, "hits": [{"t": 0.15, "proj": "orb", "d": 0.45, "st": 4, "kb": 1}]},
	{"anim": "OverhandThrow", "speed": 1.4, "dur": 0.95, "cancel": 0.75, "hits": [{"t": 0.35, "proj": "orb", "d": 0.5, "st": 4, "kb": 1}, {"t": 0.45, "proj": "orb", "d": 0.5, "st": 4, "kb": 1}, {"t": 0.55, "proj": "orb", "d": 0.5, "st": 4, "kb": 1}]},
]

const CHARS := {
	"kael": {"name": "Kael Ardent", "title": "Kül Muhafızı", "element": "ember", "role": "Saldırı", "rarity": 5, "model": "sakurada", "weapon": "sword",
		"bio": "Neo-Halcyon şehir muhafızlarından kovulmuş eski bir yüzbaşı. Göğsündeki kor çekirdeği, Yarık Felaketi'nden kalan tek hatırası.",
		"base": {"hp": 1150, "atk": 92, "def": 60, "crit": 0.12}, "combo": "sword",
		"skill": {"name": "Kor Yarığı", "cd": 7.0, "desc": "İleriye yanan bir kılıç dalgası fırlatır.", "move": {"anim": "Sword_Regular_C", "speed": 2.2, "dur": 0.75, "lunge": [0.05, 0.3, 6.0], "hits": [{"t": 0.45, "proj": "wave", "d": 2.2, "st": 20, "kb": 5, "el": "ember"}]}},
		"ult": {"name": "Güneş Kırılması", "desc": "Havaya sıçrar ve devasa bir kor patlamasıyla yere iner.", "move": {"anim": "NinjaJump_Start", "speed": 1.0, "dur": 1.3, "air": 6.0, "hits": [{"t": 0.95, "r": 9.0, "arc": 360, "d": 6.0, "st": 60, "kb": 12, "up": 8, "el": "ember", "fx": "nova", "heavy": true}]}},
		"switch": {"r": 4.0, "d": 1.2, "st": 14, "kb": 4, "el": "ember", "fx": "burst"}},
	"lyra": {"name": "Lyra Voss", "title": "Sınır Mühendisi", "element": "frost", "role": "Kontrol", "rarity": 5, "model": "vita", "weapon": "lance",
		"bio": "Meridyen Karakolu'nun baş mühendisi. Fabrika ağını o kurdu; mızrağı da kendi tasarımı bir kriyo-çekirdekle çalışır.",
		"base": {"hp": 1050, "atk": 84, "def": 66, "crit": 0.1}, "combo": "lance",
		"skill": {"name": "Kriyo Hücum", "cd": 8.0, "desc": "İleri atılıp yolundaki düşmanları dondurur.", "move": {"anim": "Sword_Dash", "speed": 1.8, "dur": 0.8, "invuln": true, "lunge": [0.1, 0.5, 24.0], "hits": [{"t": 0.25, "r": 3.0, "arc": 360, "d": 0.8, "st": 10, "kb": 2, "el": "frost", "fx": "burst", "freeze": 2.2}, {"t": 0.5, "r": 3.4, "arc": 360, "d": 1.2, "st": 14, "kb": 3, "el": "frost", "fx": "burst", "freeze": 2.2}]}},
		"ult": {"name": "Kuzey Mızrakları", "desc": "Gökten buz mızrakları yağdırarak alanı dondurur.", "move": {"anim": "Spell_Simple_Idle", "speed": 1.0, "dur": 1.4, "hits": [{"t": 0.3, "r": 9.0, "arc": 360, "d": 1.0, "st": 10, "kb": 1, "el": "frost", "fx": "iceRain", "freeze": 3.0}, {"t": 0.5, "r": 9.0, "arc": 360, "d": 1.0, "st": 10, "kb": 1, "el": "frost", "fx": "iceRain", "freeze": 3.0}, {"t": 0.7, "r": 9.0, "arc": 360, "d": 1.0, "st": 10, "kb": 1, "el": "frost", "fx": "iceRain", "freeze": 3.0}, {"t": 0.9, "r": 9.0, "arc": 360, "d": 1.0, "st": 10, "kb": 1, "el": "frost", "fx": "iceRain", "freeze": 3.0}, {"t": 1.1, "r": 9.0, "arc": 360, "d": 1.5, "st": 20, "kb": 2, "el": "frost", "fx": "iceRain", "freeze": 3.0}]}},
		"switch": {"r": 4.5, "d": 1.0, "st": 12, "kb": 2, "el": "frost", "fx": "burst", "freeze": 1.5}},
	"seraphine": {"name": "Seraphine Argent", "title": "Gümüş Varis", "element": "void", "role": "Saldırı", "rarity": 5, "model": "darkness", "weapon": "scythe",
		"bio": "Argent Sarayı'nın sürgün edilmiş varisi. Hanedanın gümüş kanı, onun Boşluk'u bir tırpan gibi biçmesine izin verir.",
		"base": {"hp": 980, "atk": 104, "def": 52, "crit": 0.18}, "combo": "scythe",
		"skill": {"name": "Gümüş Hasat", "cd": 9.0, "desc": "Etrafındaki düşmanları içine çeken bir Boşluk girdabı yaratır.", "move": {"anim": "Sword_Regular_C", "speed": 1.6, "dur": 1.1, "hits": [{"t": 0.2, "r": 7.0, "arc": 360, "d": 0.6, "st": 6, "kb": -5, "el": "void", "fx": "voidPull"}, {"t": 0.45, "r": 7.0, "arc": 360, "d": 0.6, "st": 6, "kb": -5, "el": "void", "fx": "voidPull"}, {"t": 0.7, "r": 7.0, "arc": 360, "d": 0.6, "st": 6, "kb": -5, "el": "void", "fx": "voidPull"}, {"t": 0.95, "r": 7.0, "arc": 360, "d": 0.8, "st": 8, "kb": -3, "el": "void", "fx": "voidPull"}]}},
		"ult": {"name": "Ay Tutulması", "desc": "Zamanı büker, düşmanları yavaşlatır ve ay biçiminde dev bir kesik atar.", "move": {"anim": "Sword_Heavy_Combo", "speed": 2.6, "dur": 1.6, "hits": [{"t": 0.3, "r": 14.0, "arc": 360, "d": 0.5, "st": 0, "kb": 0, "el": "void", "fx": "eclipse", "slow": 6.0}, {"t": 1.2, "r": 10.0, "arc": 240, "d": 7.0, "st": 70, "kb": 10, "el": "void", "fx": "moonSlash", "heavy": true}]}},
		"switch": {"r": 4.5, "d": 1.3, "st": 12, "kb": -3, "el": "void", "fx": "voidPull"}},
	"nyx": {"name": "Nyx Ibarra", "title": "Statik", "element": "flux", "role": "Destek", "rarity": 4, "model": "shibu", "weapon": "pistols",
		"bio": "Neo-Halcyon'un neon alt katlarında büyümüş bir hacker. Akım enerjisini çift tabancalarına bağlayan illegal bir modifikasyon taşıyor.",
		"base": {"hp": 920, "atk": 78, "def": 50, "crit": 0.2}, "combo": "pistol",
		"skill": {"name": "Statik Ağ", "cd": 10.0, "desc": "Yakındaki düşmanlara zincirleme akım atan bir taret konuşlandırır.", "move": {"anim": "Interact", "speed": 2.5, "dur": 0.6, "hits": [{"t": 0.3, "turret": true, "d": 0.35, "el": "flux"}]}},
		"ult": {"name": "Aşırı Yük", "desc": "Etraftaki tüm düşmanlara aşırı yüklü akım yağdırır ve takıma enerji verir.", "move": {"anim": "Pistol_Shoot", "speed": 1.0, "dur": 1.3, "energy_team": 30, "hits": [{"t": 0.1, "chain": true, "r": 16.0, "d": 0.6, "st": 5, "el": "flux"}, {"t": 0.3, "chain": true, "r": 16.0, "d": 0.6, "st": 5, "el": "flux"}, {"t": 0.5, "chain": true, "r": 16.0, "d": 0.6, "st": 5, "el": "flux"}, {"t": 0.7, "chain": true, "r": 16.0, "d": 0.6, "st": 5, "el": "flux"}, {"t": 0.9, "chain": true, "r": 16.0, "d": 0.6, "st": 5, "el": "flux"}, {"t": 1.1, "chain": true, "r": 16.0, "d": 1.0, "st": 10, "el": "flux"}]}},
		"switch": {"r": 12.0, "d": 0.8, "st": 8, "kb": 0, "el": "flux", "chain": true}},
	"rei": {"name": "Rei Kurogane", "title": "Örs", "element": "physical", "role": "Koruyucu", "rarity": 4, "model": "shino", "weapon": "greatsword", "unlock": "ch1",
		"bio": "Karakolun öncü birliğinin en genç komutanı. Dev kılıcı bir zamanlar bir maden ekskavatörünün parçasıydı.",
		"base": {"hp": 1500, "atk": 80, "def": 90, "crit": 0.08}, "combo": "great",
		"skill": {"name": "Kale Duruşu", "cd": 12.0, "desc": "Takıma kalkan verir ve etrafı sarsar.", "move": {"anim": "Idle_Shield_Break", "speed": 1.2, "dur": 0.85, "shield": 0.25, "hits": [{"t": 0.35, "r": 6.0, "arc": 360, "d": 1.2, "st": 25, "kb": 6, "fx": "quake"}]}},
		"ult": {"name": "Tektonik Çöküş", "desc": "Yeri yararak sıra sıra şok dalgaları yollar.", "move": {"anim": "Sword_Attack", "speed": 1.0, "dur": 1.5, "hits": [{"t": 0.8, "r": 6.0, "arc": 360, "d": 2.0, "st": 40, "kb": 6, "up": 5, "fx": "quake", "heavy": true}, {"t": 1.0, "r": 9.0, "arc": 360, "d": 2.0, "st": 40, "kb": 6, "up": 5, "fx": "quake", "heavy": true}, {"t": 1.2, "r": 12.0, "arc": 360, "d": 2.0, "st": 40, "kb": 6, "up": 5, "fx": "quake", "heavy": true}]}},
		"switch": {"r": 5.0, "d": 1.4, "st": 20, "kb": 5, "fx": "quake"}},
	"mirelle": {"name": "Mirelle Sato", "title": "Fener", "element": "flux", "role": "Şifacı", "rarity": 4, "model": "victoria", "weapon": "staff", "unlock": "ch3",
		"bio": "Saray kütüphanesinden kaçan bir arşivci. Asasındaki küre, kaybolmuş bir yıldızın son ışığını taşıyor.",
		"base": {"hp": 1000, "atk": 70, "def": 58, "crit": 0.08}, "combo": "staff",
		"skill": {"name": "Yıldız Işığı", "cd": 11.0, "desc": "Takımı iyileştirir ve yakındaki düşmanlara hasar verir.", "move": {"anim": "Spell_Simple_Shoot", "speed": 0.8, "dur": 0.7, "heal": 0.22, "hits": [{"t": 0.25, "r": 6.0, "arc": 360, "d": 0.9, "st": 6, "kb": 2, "el": "flux", "fx": "heal"}]}},
		"ult": {"name": "Fener Çağrısı", "desc": "Takımı tamamen iyileştirir ve büyük bir ışık sütunu çağırır.", "move": {"anim": "Spell_Simple_Idle", "speed": 1.0, "dur": 1.3, "heal": 1.0, "hits": [{"t": 0.6, "r": 10.0, "arc": 360, "d": 3.0, "st": 30, "kb": 5, "el": "flux", "fx": "pillar", "heavy": true}]}},
		"switch": {"r": 5.0, "d": 0.6, "st": 6, "kb": 1, "el": "flux", "fx": "heal", "heal": 0.1}},
}

static func combo(kind: String) -> Array:
	match kind:
		"sword": return SWORD_COMBO
		"lance": return LANCE_COMBO
		"scythe": return SCYTHE_COMBO
		"pistol": return PISTOL_COMBO
		"great": return GREAT_COMBO
		_: return STAFF_COMBO

static func stats_for(id: String, level: int, gear: Dictionary) -> Dictionary:
	var c: Dictionary = CHARS[id]; var k = 1.0 + (level - 1) * 0.085
	return {"hp": int(c.base.hp * k * (1.0 + gear.get("armor", 0) * 0.06)), "atk": int(c.base.atk * k * (1.0 + gear.get("weapon", 0) * 0.06)),
		"def": int(c.base.def * k), "crit": c.base.crit + gear.get("core", 0) * 0.015, "crit_dmg": 0.5 + gear.get("core", 0) * 0.04}
