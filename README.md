# AETHERFALL: Silver Meridian

**Godot 4.8** ile yapılmış, PC (Windows / Linux / macOS) ve mobil (Android) için 3D açık dünya **anime aksiyon RPG**.
Takım değiştirmeli hızlı dövüş, 4 kişilik takımın birlikte savaştığı saha mekaniği, fabrika/otomasyon sistemi ve sinematik bir ana hikâye içerir.

> Özgün bir projedir: karakter isimleri, dünya, hikâye ve sistemler bu oyun için yazılmıştır. Hazır modeller serbest lisanslı kaynaklardan gelir (bkz. [CREDITS.md](CREDITS.md)).

![Dövüş](docs/combat.png)

| Neo-Halcyon (gece) | Argent Sarayı | Meridyen Ağı |
|---|---|---|
| ![](docs/city_night.png) | ![](docs/palace.png) | ![](docs/factory.png) |

## İndir ve oyna
[**Releases**](../../releases) sayfasından:
- **Windows:** `Aetherfall-Windows.zip` → çıkart → `Aetherfall.exe`
- **Linux:** `Aetherfall-Linux.tar.gz` → çıkart → `./Aetherfall.x86_64`
- **Android:** `Aetherfall-Android.apk` → telefona yükle (bilinmeyen kaynaklara izin ver). 32 ve 64-bit cihazlarda çalışır; kurulum için en az ~2 GB boş alan gerekir. "Uygulama yüklenmedi" hatasında Ayarlar → Güvenlik → Otomatik Engelleyici'yi (Samsung) geçici olarak kapat.
- **macOS:** `Aetherfall-macOS.zip` (imzasız; ilk açılışta sağ tık → Aç)

Önerilen: Vulkan destekli ekran kartı. Grafik kalitesi menüden ayarlanır (Düşük / Orta / Yüksek).

## Özellikler
**Dövüş**
- Silah stiline göre değişen kombolar: kılıç, mızrak, tırpan, çift tabanca, dev kılıç ve asa.
- Yetenek (E) ve enerjiyle dolan nihai saldırı (Q). Nihai sırasında sinematik kamera ve karakter cut-in'i görünür.
- **Yarık Zamanı:** Düşman saldırmadan hemen önce altın bir parıltı çıkar. Tam o anda kaçarsan zaman yavaşlar.
- Karakter değiştirme (1-4). Savaşta değiştirdiğin karakter düşmanın arkasına ışınlanıp saldırır.
- Element tepkileri (Erime, Aşırı Yük, Süper İletken, Çöküş), sersemletme barı, isabet anında kısa donma ve ekran sarsıntısı.
- Fazları olan 3 patron.

**Saha ve fabrika**
- 4 kişilik takımın hepsi sahada. Kontrol etmediğin üyeler yapay zekâyla savaşır.
- **Meridyen Ağı:** Çıkarıcı, konveyör, eritici, montajcı, ayırıcı, güç direği ve depo.
  Üretim zinciri: Cevher → Külçe → Parça → Eter Hücresi → Gümüş Çekirdek.
- Üretilenler karakter geliştirmede ve hikâye görevlerinde kullanılır.

**Hikâye ve dünya**
- 4 bölüm ve bir son söz. 6 oynanabilir karakter: Kael, Lyra, Seraphine, Nyx, Rei, Mirelle.
- Üç bölge: neon şehir **Neo-Halcyon**, sınırdaki sanayi kolonisi **Meridyen Karakolu** ve gümüş saray **Argent Sarayı**.
- Yaklaşık 1 km²'lik açık dünya. Fotogerçekçi PBR arazi, HDRI gökyüzü, gece-gündüz döngüsü, su, hacimsel sis, SDFGI global aydınlatma, SSR ve SSAO.
- Açık dünya aktiviteleri: Eter Yarıkları (dalga savaşları), düşman kampları, sandıklar, ışınlanma noktaları ve bir dükkân.

**Çevrimiçi:** İsteğe bağlı WebSocket sunucusu (`server/`) üzerinden diğer oyuncuları görebilir ve sohbet edebilirsin.

## Kontroller
| PC | Gamepad | İşlev |
|---|---|---|
| WASD / Fare | Sol / Sağ çubuk | Hareket / Kamera |
| Sol tık | X | Kombo |
| E / Q | Y / RB | Yetenek / Nihai |
| Shift, Sağ tık | B | Kaçınma (basılı tutulursa koşu) |
| Boşluk | A | Zıpla |
| 1-4 | — | Karakter değiştir |
| T / Tab | R3 | Hedef kilidi |
| F | LB | Etkileşim |
| B, R, X | — | İnşa, döndür, yıkım |
| C / M / I / J / G / Esc | Start / Back | Menüler |

Mobilde dokunmatik kontroller var: solda joystick, sağda aksiyon butonları; ekranı sürükleyerek kamerayı çevirirsin.

## Geliştirme
```bash
# Godot 4.8 ile projeyi aç
godot -e --path .
# Komut satırından dışa aktarma
godot --headless --path . --export-release "Windows Desktop" exports/windows/Aetherfall.exe
godot --headless --path . --export-release "Linux" exports/linux/Aetherfall.x86_64
godot --headless --path . --export-debug "Android" exports/android/Aetherfall.apk
# Otomatik test: hikâyeyi baştan sona oynayan bot
godot --headless --path . -- --q=low --new --bot
```
Bir `v*` etiketi push edildiğinde `.github/workflows/build.yml` tüm platformlar için derleme yapar ve Releases sayfasına ekler.

### Çevrimiçi sunucu
```bash
cd server && npm install && npm start   # ws://SUNUCU:8080
```
Oyunda **Menü → Ayarlar → Çevrimiçi** bölümünden adresi girip bağlanabilirsin.

## Klasörler
```
scripts/  game.gd (ana döngü), world/ (arazi, gökyüzü, bölgeler, bitki örtüsü), actors/ (karakterler, düşmanlar),
          combat/ (hasar, VFX), factory/, story/, ui/, net/, data/ (karakter, düşman, hikâye verileri), dev/ (test botu)
shaders/  arazi, gökyüzü, su, slash, yarık, hologram, konveyör
assets/   characters (VRM), animations (UAL), kits (Quaternius), env (Poly Haven), audio
addons/   godot-vrm + MToon (V-Sekai)
server/   WebSocket relay
```

## Lisans
Kod: MIT. Asset'ler kendi lisanslarıyla dağıtılır (CC0 / VRoid serbest kullanım / CC-BY müzik). Ayrıntılar [CREDITS.md](CREDITS.md) dosyasında.
