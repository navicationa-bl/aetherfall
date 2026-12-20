class_name StoryDB
## Main story — original tale mixing an anomaly-haunted metropolis, a frontier industrial colony and a silver dynasty.
const NPCS := {
	"hale": {"name": "Komutan Iris Hale", "title": "Meridyen Karakolu · Hologram", "x": 6.0, "z": -12.0, "holo": Color(0.3, 0.85, 1.0), "anim": "Idle_FoldArms", "idle": "Karakol senin sayende ayakta. Fabrikayı büyütmeye devam et; enerji her şeydir."},
	"pim": {"name": "Tüccar Pim", "title": "Malzeme & Teçhizat", "x": -16.0, "z": -6.0, "model": "vivi", "anim": "Idle_Talking", "shop": true},
	"rook": {"name": "Bekçi Rook", "title": "Neo-Halcyon Muhafızı · Hologram", "x": 286.0, "z": -22.0, "holo": Color(0.4, 0.6, 1.0), "anim": "Idle_Rail", "idle": "Şehir asla uyumaz. Yarıklar da öyle."},
	"elden": {"name": "Yaşlı Elden", "title": "Kül Sınırı Kampı · Hologram", "x": -136.0, "z": 196.0, "holo": Color(1.0, 0.7, 0.3), "anim": "Idle_Lantern", "idle": "Kül her zaman yeniden filizlenir, evlat."},
	"vael": {"name": "Hizmetkâr Vael", "title": "Argent Kapısı · Hologram", "x": -244.0, "z": -158.0, "holo": Color(0.75, 0.5, 1.0), "anim": "Idle_No", "idle": "Saray... artık daha sessiz."},
}
const ME := "Sen"
const CHAPTERS := [
	{"id": "prologue", "title": "Başlangıç: Düşen Yıldız", "steps": [
		{"type": "dialog", "lines": [
			["???", "Hey... hey! Gözlerini aç. Kanıyorsun ama yaşıyorsun, bu iyiye işaret."],
			["Kael Ardent", "Adım Kael. Kargo gemin Kül Sınırı'nın üstünde parçalandı. Enkazdan bir tek seni ve şu garip pusulayı çıkarabildim."],
			[ME, "(Elindeki pusula titreşiyor. İğnesi kuzeyi değil... havadaki görünmez bir yarığı gösteriyor.)"],
			["Kael Ardent", "O bir Eter Pusulası. Kim olduğunu hatırlıyor musun?"],
			[ME, "...Hayır. Sadece bir isim: \"Meridyen\"."],
			["Kael Ardent", "O zaman doğru yerdesin. Burası Meridyen Karakolu. Ama önce şu Oyuklar'dan kurtulalım — sesleri yaklaşıyor."]]},
		{"type": "tutorial", "key": "move"},
		{"type": "kill", "text": "Karakol kapısındaki Oyukları temizle", "spawn": [{"type": "husk", "n": 3, "lvl": 1, "at": [4.0, -66.0]}], "tag": "pro1", "tutorial": "combat"},
		{"type": "dialog", "lines": [
			["Kael Ardent", "Fena değil. Ve sen saldırıları önceden görebiliyorsun, değil mi?"],
			["Kael Ardent", "Bir saldırıdan hemen önce altın parıltıyı gördüğün an kaç. Tam zamanında yaparsan dünya yavaşlar. Buna \"Yarık Zamanı\" diyoruz."],
			["Kael Ardent", "Hadi, Komutan Hale seninle konuşmak isteyecektir."]]},
		{"type": "talk", "npc": "hale", "text": "Komutan Hale ile konuş"},
		{"type": "dialog", "lines": [
			["Komutan Iris Hale", "Demek gökten düşen yolcu sensin. Pusulan Protokol Çekirdeği'mizle rezonansa girdi. Bunu on yıldır görmedim."],
			["Komutan Iris Hale", "Talvera'da üç güç var: yarıklarla boğuşan Neo-Halcyon şehri, burada bizim sınır kolonimiz... ve tepede Argent Sarayı'nın gümüş hanedanı."],
			["Komutan Iris Hale", "Yarıklar her gün büyüyor. Onları kapatmak için enerji, enerji için cevher lazım. Baş mühendisim seni ağa tanıştıracak."],
			["Lyra Voss", "Merhaba yeni gelen! Ben Lyra. Meridyen Ağı benim bebeğim: çıkarıcılar, konveyörler, eriticiler... hepsi Çekirdek'ten güç alır."],
			["Lyra Voss", "Kuzeydeki fabrika alanına git ve [B] ile inşa modunu aç. Çekirdeğin menzili dar; cevher yataklarına ulaşmak için Güç Direği kurman gerekecek."]]},
		{"type": "join", "char": "lyra"},
		{"type": "build", "building": "pylon", "n": 1, "text": "Fabrika alanına bir Güç Direği kur", "tutorial": "build"},
		{"type": "build", "building": "extractor", "n": 2, "text": "Cevher yataklarına 2 Çıkarıcı kur"},
		{"type": "build", "building": "smelter", "n": 1, "text": "Bir Eritici kur"},
		{"type": "build", "building": "depot", "n": 1, "text": "Bir Depo Girişi kur ve konveyörlerle bağla"},
		{"type": "produce", "item": "ferrium_ingot", "alt": "aurite_ingot", "n": 5, "text": "Depoya 5 külçe ulaştır (Ferrit veya Aurit)"},
		{"type": "dialog", "lines": [
			["Lyra Voss", "İşte bu! Çark dönüyor. Bu külçelerle karakterlerini geliştirebilirsin. [C] menüsüne bak."],
			["Komutan Iris Hale", "Şimdi asıl iş. Güneydeki Kül Sınırı'nda yeni bir yarık açıldı. Pusulan onu görebilir. Kapat onu."]]},
		{"type": "reward", "credits": 800, "items": {"ferrium_ingot": 10, "aurite_ingot": 5}, "xp": 300}]},
	{"id": "ch1", "title": "Bölüm I: Kül Sınırı", "steps": [
		{"type": "goto", "target": [-140.0, 190.0], "r": 14.0, "text": "Kül Sınırı Kampı'na git"},
		{"type": "talk", "npc": "elden", "text": "Yaşlı Elden ile konuş"},
		{"type": "dialog", "lines": [
			["Yaşlı Elden", "Yine Meridyen'den biri. Bu kamp üç kez yandı. Her seferinde yarıktan gelen o paslı dev yüzünden."],
			["Yaşlı Elden", "Ona Brakk diyoruz. Bir zamanlar bir maden mekaniğiydi; yarık onu yuttu, geri tükürdü. Şimdi yaşayan pas."],
			["Kael Ardent", "Önce yarığı kapatalım. Brakk oradan güç alıyorsa zayıflar."]]},
		{"type": "rift", "id": "rift_a", "text": "Kül Sınırı'ndaki Eter Yarığı'nı kapat"},
		{"type": "kill", "text": "Kamp çevresindeki yaratıkları temizle", "spawn": [{"type": "husk", "n": 4, "lvl": 3, "at": [-160.0, 230.0]}, {"type": "trilobite", "n": 1, "lvl": 3, "at": [-168.0, 240.0]}], "tag": "ch1a"},
		{"type": "dialog", "lines": [
			["Yaşlı Elden", "Yer titriyor... Geliyor! Batı tepelerine, eski kazı alanına doğru!"],
			["Kael Ardent", "Hazır ol. Saldırıdan önce yanıp sönen o altın parıltıyı izle."]]},
		{"type": "boss", "boss": "colossus", "lvl": 6, "at": [-190.0, 285.0], "text": "Pas Devi Brakk'ı yen"},
		{"type": "dialog", "lines": [
			["???", "O hurda yığınını devirmek için iyi bir takım lazım. Benim gibi birine ihtiyacınız var."],
			["Rei Kurogane", "Rei Kurogane. Karakolun öncü birliğinden. Brakk'ın içinde kendi eski ekskavatörümün parçalarını tanıdım... Bu iş kişisel oldu."],
			["Rei Kurogane", "Ama dikkat ettiniz mi? Brakk'ın çekirdeğinde gümüş damarlar vardı. Saray işi. Biri yarıkları besliyor."]]},
		{"type": "join", "char": "rei"},
		{"type": "reward", "credits": 2000, "items": {"ferrium_ingot": 15, "aurite_ingot": 10, "component": 4}, "xp": 1200}]},
	{"id": "ch2", "title": "Bölüm II: Neon Gölgeler", "steps": [
		{"type": "dialog", "lines": [
			["Komutan Iris Hale", "Neo-Halcyon'dan yardım çağrısı var. Şehrin merkezindeki Eter Kulesi kontrolden çıkmış."],
			["Komutan Iris Hale", "Doğuya git. Şehir muhafızı Rook seni bekliyor. Kael... biliyorum, orada hoş karşılanmıyorsun."],
			["Kael Ardent", "...Şehir beni kovdu, ben şehri değil. Gidelim."]]},
		{"type": "goto", "target": [290.0, -40.0], "r": 18.0, "text": "Neo-Halcyon Meydanı'na git"},
		{"type": "talk", "npc": "rook", "text": "Bekçi Rook ile konuş"},
		{"type": "dialog", "lines": [
			["Bekçi Rook", "Kael Ardent. Ölmedin demek. ...Neyse, şu an kimseyi seçecek lüksümüz yok."],
			["Bekçi Rook", "Kule'yi \"Yaldızlı Tarikat\" denen saray yanlıları ele geçirdi. Gözcü dronları her yerde. Ve bir hacker kızı kovalıyorlar."],
			["???", "O \"hacker kız\" duyuyor, biliyorsun! Ve şu an üç dronla çatıdan sarkıyor! YARDIM?!"]]},
		{"type": "kill", "text": "Nyx'i kovalayan dronları yok et", "spawn": [{"type": "drone", "n": 5, "lvl": 8, "at": [300.0, 10.0]}, {"type": "knight", "n": 2, "lvl": 8, "at": [306.0, 16.0]}], "tag": "ch2a"},
		{"type": "dialog", "lines": [
			["Nyx Ibarra", "Phew! Nyx Ibarra, \"Statik\". Hayatımı kurtardınız, size bir borcum var. Ve bilgi! Bol bol bilgi!"],
			["Nyx Ibarra", "Tarikat Kule'ye bir \"gümüş çapa\" yerleştirdi. Yarığı sabit tutuyor, şehri yavaş yavaş Saray'a bağlıyor."],
			["Nyx Ibarra", "Çapayı bozmak için Kule'ye saf enerji vermemiz lazım: Eter Hücreleri. 3 tane. Fabrikanız var, değil mi? Montajcı kurun!"],
			["Lyra Voss", "Montajcı: 2 Ferrit Külçe → Mekanik Parça. Sonra Parça + Aurit Külçe → Eter Hücresi. Montajcıya tıklayarak tarifini değiştirebilirsin."]]},
		{"type": "join", "char": "nyx"},
		{"type": "build", "building": "assembler", "n": 2, "text": "Karakolda 2 Montajcı kur"},
		{"type": "produce", "item": "aether_cell", "n": 3, "text": "3 Eter Hücresi üret (Depoya ulaştır)"},
		{"type": "goto", "target": [282.0, -40.0], "r": 14.0, "text": "Hücreleri Eter Kulesi'ne götür"},
		{"type": "dialog", "lines": [["Nyx Ibarra", "Hücreler takıldı... aşırı yükleme başlıyor... 3... 2..."], ["Bekçi Rook", "Bir şey çıkıyor! Yarığın içinden — BÜYÜK bir şey!"]]},
		{"type": "boss", "boss": "titan", "lvl": 12, "at": [300.0, -16.0], "text": "Yarık Titanı Ossuar'ı yen"},
		{"type": "dialog", "lines": [
			["Bekçi Rook", "...Kule stabil. Şehir hâlâ ayakta. Kael, ben... teşekkür ederim."],
			["Kael Ardent", "Bana değil, pusulaya teşekkür et. O olmasa yarığın kalbini bulamazdık."],
			["Nyx Ibarra", "Çapa kırılınca bir sinyal izledim. Batıya, dağlara gidiyor... Argent Sarayı'na."]]},
		{"type": "reward", "credits": 4000, "items": {"aether_cell": 2, "argentum_ingot": 4, "component": 8}, "xp": 3000}]},
	{"id": "ch3", "title": "Bölüm III: Gümüş Taht", "steps": [
		{"type": "goto", "target": [-250.0, -160.0], "r": 14.0, "text": "Argent Kapısı'na giden yola tırman"},
		{"type": "talk", "npc": "vael", "text": "Kapıdaki hizmetkârla konuş"},
		{"type": "dialog", "lines": [
			["Hizmetkâr Vael", "Saray ziyaretçi kabul etmiyor. Naip Aurel'in emri. ...Ama bir misafir sizi bekliyor."],
			["???", "Sonunda. Pusulanın sesini kilometrelerce öteden duydum."],
			["Seraphine Argent", "Seraphine Argent. Bu sarayın meşru varisi... ve amcam Aurel'in sürgün ettiği kişi."],
			["Seraphine Argent", "Aurel, hanedanın gümüş kanını yarıklarla besleyerek ölümsüz olmak istiyor. Neo-Halcyon'daki çapa onun eseriydi. Brakk da."],
			["Seraphine Argent", "Pusulan, ilk yarığı açan Meridyen Projesi'nin anahtarı. Sen de o projenin son yolcususun. Hafızanı o aldı."],
			[ME, "(Pusula ilk kez sıcak geliyor. Bir ses, bir yüz... Meridyen.)"]]},
		{"type": "join", "char": "seraphine"},
		{"type": "kill", "text": "Saray yolundaki Yaldızlı Muhafızları alt et", "spawn": [{"type": "knight", "n": 4, "lvl": 14, "at": [-268.0, -192.0]}, {"type": "drone", "n": 3, "lvl": 14, "at": [-276.0, -188.0]}], "tag": "ch3a"},
		{"type": "dialog", "lines": [
			["???", "Bekleyin! Vurmayın! Ben... kütüphaneden kaçtım. Aurel arşivi yakmadan önce bu kayıtları kurtardım."],
			["Mirelle Sato", "Mirelle Sato, saray arşivcisi. Kapının mührü sadece bir Gümüş Çekirdek ile açılır."],
			["Lyra Voss", "Gümüş Çekirdek: 2 Gümüş Külçe + 1 Eter Hücresi. Argentum yatakları fabrika alanının kuzeydoğusunda!"]]},
		{"type": "join", "char": "mirelle"},
		{"type": "produce", "item": "silver_core", "n": 1, "text": "Bir Gümüş Çekirdek üret"},
		{"type": "goto", "target": [-280.0, -224.0], "r": 16.0, "text": "Saray avlusuna gir"},
		{"type": "dialog", "lines": [
			["Solgun Naip Aurel", "Seraphine. Küçük yeğenim. Ve... Meridyen'in kayıp yolcusu. Ne kadar zarif bir tesadüf."],
			["Solgun Naip Aurel", "Sen yıldızların arasındaki kapıyı açan anahtarsın. Seni teslim et, ben de bu çürüyen dünyaya ebediyet vereyim."],
			["Seraphine Argent", "Ebediyet değil bu, amca. Açlık. Ve bugün doyacağın son gün."]]},
		{"type": "boss", "boss": "regent", "lvl": 18, "at": [-280.0, -250.0], "text": "Solgun Naip Aurel'i yen"},
		{"type": "dialog", "lines": [
			["Solgun Naip Aurel", "Gümüş... soğuyor... Ama yarıklar kapanmayacak, Meridyen. Onları ben açmadım. Sadece... dinledim."],
			["Seraphine Argent", "Bitti. Saray artık özgür."],
			["Mirelle Sato", "Arşivde bir kayıt var: \"Meridyen Projesi, Yolcu-0\". Gökyüzündeki ilk yarık hâlâ açık... ve bir şey ona doğru geliyor."],
			["Komutan Iris Hale", "(Telsiz) Hepinize iyi iş. Ama pusulanın gösterdiği yer... daha bitmedi, değil mi?"],
			[ME, "(Pusula yukarıyı gösteriyor. Yıldızlara.)"]]},
		{"type": "reward", "credits": 10000, "items": {"silver_core": 2, "aether_cell": 5}, "xp": 8000}]},
	{"id": "epilogue", "title": "Son Söz: Meridyen'in Ötesi", "steps": [
		{"type": "dialog", "lines": [
			["Lyra Voss", "Ana hikâye bitti ama Talvera hâlâ yarıklarla dolu. Tüm yarıkları kapat, kampları temizle, sandıkları bul!"],
			["Nyx Ibarra", "Ve çevrimiçi sunucuya bağlanırsan diğer yolcuları da görebilirsin. Ayarlar menüsüne bak!"]]},
		{"type": "free", "text": "Serbest keşif: Yarıkları kapat, kampları temizle, fabrikanı büyüt"}]},
]
const TUTORIALS := {
	"move": {"pc": "WASD: hareket · Fare: kamera · Boşluk: zıpla · Shift basılı: koş", "touch": "Sol taraf: hareket joystick'i · Sağ taraf: kamera"},
	"combat": {"pc": "Sol tık: kombo · E: yetenek · Q: nihai · Shift/Sağ tık: kaçınma · Altın parıltıda kaç = Yarık Zamanı! · 1-4: karakter değiştir · T: kilit", "touch": "Saldırı, Yetenek, Nihai ve Kaçınma butonları sağ altta. Altın parıltı anında kaçın!"},
	"build": {"pc": "B: inşa modu · Alttan bina seç · Sol tık: yerleştir · R: döndür · X: yıkım · Sağ tık: kaldır · WASD: kamera", "touch": "İnşa butonuna dokun, binayı seç ve alana dokunarak yerleştir."},
}
