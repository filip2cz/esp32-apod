# Kontext projektu pro AI agenty

## Povinná aktualizace dokumentace

Při každé změně kódu, konfigurace, závislostí, hardwarových předpokladů nebo pracovního postupu vždy aktualizujte také tento soubor `AGENTS.md` tak, aby odpovídal novému stavu projektu. Aktualizaci dokumentace zahrňte do stejné změny jako související úpravu. Pokud změna nemění žádné informace popsané zde, ověřte to a ponechte soubor beze změny.

## Účel

`esp32-apod` je firmware pro ESP32, který po připojení k Wi-Fi stáhne aktuální obrázek NASA Astronomy Picture of the Day (APOD), uloží jej do LittleFS a zobrazí na barevném TFT displeji ILI9341. Po prvním zobrazení se aktualizace opakuje přibližně každých 24 hodin.

Repozitář je záměrně malý: neobsahuje oddělené moduly, automatizační skripty, správcem závislostí uzamčený seznam knihoven ani konfigurační soubor pro PlatformIO. Hlavní implementací je jediný Arduino sketch.

## Soubory

- `esp32-apod.ino` – celý firmware: Wi-Fi, HTTP(S), parsování odpovědi, LittleFS, dekódování JPEG a vykreslení displeje.
- `display_case.scad` – parametrický OpenSCAD model krabičky s čelním průhledem pro displej, bočním výřezem USB-C a samostatným zadním víkem.
- `hardware/ILI9341.pdf` – dodaný datasheet řadiče ILI9341; neobsahuje mechanický výkres desky displeje.
- `README.md` – stručný popis hardwaru a zapojení.
- `LICENSE` – licence MIT.
- `AGENTS.md` – tento orientační dokument pro agenty a přispěvatele.

Při změně chování hledejte implementaci v `.ino`; není zde další vrstva aplikace ani skrytý generátor kódu.

## Hardware a zapojení

README uvádí ESP32-WROOM-32D a displej LaskaKit 2,2" 240×320 s řadičem ILI9341 a SPI. Sketch nastaví rotaci `1`, takže pracuje s plochou 320×240 (na šířku). Používá hardwarové SPI ESP32 a následující piny:

| Signál displeje | ESP32 |
| --- | --- |
| CS | GPIO 5 (D5) |
| DC | GPIO 21 (D21) |
| RESET | GPIO 22 (D22) |
| MOSI / SDI | GPIO 23 (D23) |
| SCK | GPIO 18 (D18) |
| MISO / SDO | GPIO 19 (D19) |
| VCC | VIN |
| GND | GND |
| LED | 3V3 |

MOSI, SCK a MISO nejsou v kódu nastavovány samostatně; přebírají výchozí piny hardwarového SPI dané platformy ESP32. Při jiné desce nebo zapojení ověřte její výchozí SPI piny i napájecí požadavky displeje.

OpenSCAD návrh předpokládá displejový modul 66 × 40 × 5 mm, čtyři montážní otvory s roztečí 61 × 35 mm a průměrem 3 mm, přední panel 55 × 40 mm a microSD slot na zadní straně podle podkladů/fyzického měření. ESP32 deska má 54 × 28 × 10 mm, rozteč montážních otvorů 47 × 23 mm s průměrem 3 mm a USB-C uprostřed krátké strany; konektor vyčnívá přibližně 2 mm od PCB. ESP32 se montuje kolmo za displej na vnitřní horní stěnu, s komponenty ke stěně a piny do vnitřku krabičky; USB-C vystupuje bočním výřezem vlevo. Rozměr 28 mm desky leží ve směru hloubky; vnitřní hloubka krabičky je 40 mm. Tělo má hloubku 42 mm a víko přidává 2 mm. Jeden ze čtyř šroubovacích sloupků víka je přesunut od levého horního rohu k horní hraně vpravo od ESP32, aby nepřekážel USB-C ani kolmé desce. Model je orientován čelní stranou v rovině XY a hloubkou v ose Z; `part` volí náhled sestavy (`assembly`) nebo samostatné díly (`body`, `lid`). Zadní víko se připevňuje šrouby M2.5. Lokální `hardware/ILI9341.pdf` je datasheet řadiče, nikoli mechanický výkres modulu.

## Knihovny a sestavení

Sketch zahrnuje tyto knihovny:

- `WiFi.h`, `HTTPClient.h`, `WiFiClientSecure.h`, `SPI.h`, `LittleFS.h` – součást balíčku Arduino pro ESP32.
- `ArduinoJson.h` – parsování JSON; zápis `JsonDocument` odpovídá ArduinoJson 7.
- `Adafruit_GFX.h`, `Adafruit_ILI9341.h` – kreslení a ovládání displeje.
- `TJpg_Decoder.h` – dekódování JPEG po blocích.

Pro sestavení použijte Arduino IDE/CLI s nainstalovanou podporou ESP32 a uvedenými knihovnami. Repo neurčuje konkrétní model desky v konfiguraci buildu, verze závislostí, partition scheme ani příkaz sestavení; vyberte variantu ESP32 odpovídající skutečné desce. V projektu nejsou automatické testy ani CI konfigurace.

Před nahráním nahraďte v `esp32-apod.ino` hodnoty `SSID` a `PASSWD` skutečnými přihlašovacími údaji Wi-Fi. Sketch je obsahuje přímo ve zdrojovém souboru, proto je do verzované kopie nedoplňujte skutečnými tajnými údaji.

## Struktura a tok programu

### Inicializace: `setup()`

1. Spustí sériovou konzoli na 115200 baud, inicializuje TFT a nastaví orientaci na šířku.
2. Vymaže displej a zkusí připojit LittleFS voláním `LittleFS.begin(true)`. Argument `true` dovoluje automatické formátování oddílu při selhání připojení; při takové situaci může dojít ke ztrátě jeho obsahu.
3. Zahájí připojení k Wi-Fi a čeká ve smyčce, dokud stav nebude `WL_CONNECTED`. Čekání nemá timeout ani obrazovku s průběžným stavem.
4. Nastaví `TJpgDec.setSwapBytes(false)` kvůli pořadí barev a zaregistruje callback `tft_output`.
5. Zavolá `fetchAndDisplayAPOD()` pro první stažení a zobrazení.

Pokud připojení LittleFS selže, `setup()` zobrazí chybu a skončí. Samotné `return` ale nezastaví běh desky: Arduino později volá `loop()`, která po prodlevě zkusí APOD načíst znovu. Wi-Fi se při výpadku znovu nepřipojuje explicitní logikou.

### Pravidelná aktualizace: `loop()`

`loop()` nejprve blokujícím `delay(86400000)` čeká 24 hodin a poté znovu zavolá `fetchAndDisplayAPOD()`. Další čekání začíná až po dokončení stahování a vykreslení, takže interval mezi začátky aktualizací je 24 hodin plus doba operace. Nejde o přesné plánování podle času ani o probouzení z hlubokého spánku.

### Načtení API: `fetchAndDisplayAPOD()`

1. Zobrazí stav „Fetching APOD API…“.
2. Odešle GET na `https://science.nasa.gov/wp-json/wp/v2/apod-basic` přes `WiFiClientSecure` a povolí přesměrování.
3. TLS kontrola certifikátu je vypnutá voláním `client.setInsecure()`. HTTPS je tedy šifrované, ale firmware neověřuje identitu serveru.
4. Při HTTP 200 zapíše tělo odpovědi nejprve do `/apod.json` v LittleFS. Komentář v kódu uvádí jako důvod podporu chunked transfer encoding. Poté soubor znovu otevře a přes ArduinoJson filtr načte pouze `title`, `hdurl` a `url` z položky s indexem 0.
5. Jako obrázek upřednostní `hdurl`; pokud je prázdné nebo odpovídá řetězci `null`, použije `url`.
6. Z URL odstraní část od prvního `?` a připojí `?w=320&h=240&fit=clip`. To předpokládá, že server poskytuje obrázek po přidání těchto parametrů. Parametry se přidají bez ohledu na původní hostitele či typ odkazu.
7. Zavolá `downloadFile()` pro uložení obrázku do `/apod.jpg`.
8. Po úspěšném stažení zjistí rozměry JPEG z LittleFS, nastaví měřítko dekodéru na 1 a obrázek vykreslí od středu obrazovky, s oříznutím záporných počátečních souřadnic na nulu. Nakonec přes horní okraj obrázku vykreslí černý pruh a název APOD.

Očekávaná odpověď API je JSON pole, jehož první prvek obsahuje `title` a alespoň jednu z hodnot `hdurl`/`url`. Sketch nepoužívá oficiální NASA APOD API ani API klíč. Změna formátu či endpointu může vyžadovat úpravu filtru a extrakce polí.

### Stažení souboru: `downloadFile(url, filename)`

Funkce vytvoří vlastní zabezpečený Wi-Fi klient, také vypne kontrolu certifikátu, stáhne URL metodou GET s povoleným přesměrováním a při HTTP 200 zapíše tělo přímo do souboru LittleFS. Vrátí `true`, pokud HTTP status odpovídá OK a soubor šlo otevřít; výsledek zápisu všech bajtů zvlášť nekontroluje. Při jiném statusu nebo chybě otevření vrátí `false`.

### Vykreslení JPEG: `tft_output(x, y, w, h, bitmap)`

Callback používaný `TJpg_Decoder` vykreslí dekódovaný blok přes `tft.drawRGBBitmap()`. Pokud `y` už leží pod výškou displeje, vrátí `false`; jinak vykreslí blok a vrátí `true`. Neprovádí vlastní kontrolu levého/pravého okraje ani úplného rozsahu bloku; změny rozlišení či dekodéru je třeba ověřit s ohledem na hranice displeje.

## Displej a provozní chování

- Rozlišení očekávané při stažení je 320×240; `TJpgDec.setJpgScale(1)` obrázek nezmenšuje.
- Název se vykresluje jedinou volbou `println` velikostí písma 1 přes horní část obrázku. Dlouhý titul může přesahovat šířku nebo se zalomit.
- Při selhání stažení obrázku se zobrazí „Failed to download image.“.
- Chyba parsování JSON a chybový HTTP kód API se vypíší na sériovou konzoli; pro tyto chyby není vždy nastavena samostatná chybová obrazovka.
- HTTP požadavky, Wi-Fi připojení a denní prodleva jsou blokující. Kód nemá nastavenou aplikační politiku opakování, timeout Wi-Fi ani obnovu spojení.
- `/apod.json` a `/apod.jpg` jsou dočasné/poslední stažené soubory v LittleFS. Sketch se při startu nepokouší zobrazit dříve uložený obrázek bez přístupu k síti.

## Pokyny pro změny

- Zachovejte nastavení pinů v souladu s tabulkou zapojení v README, nebo aktualizujte současně dokumentaci i firmware.
- Při změně rozměrů displeje upravte nejen URL s `w`/`h`, ale také výpočet pozice, kreslení horního pruhu a callback dekodéru.
- Při změně endpointu zkontrolujte JSON strukturu, JSON filtr, fallback URL i to, zda cílové URL podporuje přidávané parametry.
- Při práci s TLS mějte na paměti, že oba klienti explicitně volají `setInsecure()`. Bezpečnější ověřování vyžaduje dodání a správu důvěryhodné CA/certifikátu.
- Změny práce se soubory berou v úvahu, že LittleFS může být formátován při chybě inicializace a soubory mají pevné cesty `/apod.json` a `/apod.jpg`.
- Nová závislost nebo build/test workflow by měla být zaznamenána v README a doplněna do odpovídající konfigurace projektu, pokud bude zavedena.
- Změny OpenSCAD modelu krabičky aktualizujte také v README a v části souborů/hardwaru tohoto dokumentu; fyzickou kompatibilitu ověřte podle skutečné revize desky před tiskem.

