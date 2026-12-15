# Lockpick Lords

Mobilna gra 2D o planowaniu średniowiecznych skoków. Boot inicjalizuje lokalny profil i wyświetla stan w PL lub EN. Kolejne kroki opisuje [backlog GitHub](BACKLOG.md).

[Projekt solo 3.0 • zakres, architektura, dane, zapis, nawigacja i prototyp](docs/start/01-gdd.md)

## Praca z agentem

Zacznij od [instrukcji agenta](AGENTS.md) i [rejestru lekcji](docs/LESSONS.md).

## Start

1. Przygotuj [Godot 4.6-stable](https://github.com/godotengine/godot/releases/tag/4.6-stable) (standard, GDScript) i Git LFS. Do eksportu użyj `Godot_v4.6-stable_export_templates.tpz` z tego samego wydania. [Workflow Android](.github/workflows/android-debug.yml) zawiera sumy SHA-512 edytora Linux x86_64 i szablonów. Dla archiwum `Godot_v4.6-stable_macos.universal.zip` SHA-256 wynosi `fc15ceb6280420f117ab4ef62332654db0088078faeeb9025dd814276185ed3b`.
2. W świeżym klonie sprawdź wersję i pobranie próbki LFS. Oczekuj `4.6.stable.official.89cea1439` oraz pustego wyniku `diff`. Próbka jest poza katalogiem gry.

```bash
godot --version
git lfs install --local
git lfs pull
git lfs pointer --file=.github/lfs-probe.txt | diff -u <(git show HEAD:.github/lfs-probe.txt) -
```

3. Zaimportuj [game/project.godot](game/project.godot) w Godot i uruchom projekt (F5). Oczekiwany widok to złoty napis „Lockpick Lords” na granatowym tle.
4. Z katalogu repozytorium sprawdź start bez okna.

```sh
godot --headless --path game --editor --quit
godot --headless --path game --quit-after 2
godot --headless --path game --script res://tests/foundation.gd --quit-after 120
```

Docelowa platforma to Android w poziomie. Bazowy widok 1280×720, renderer Compatibility, filtrowanie nearest dla pixel artu. Boot nie wymaga kluczy ani logowania.

Ostatnie polecenie uruchamia samodzielny test bez dodatkowego frameworka. Oczekuj `Foundation failures: 0`, kodu 0 i braku błędów w logu. Test używa osobnego katalogu w `user://`.

## APK testowe na telefon ARM64

1. W GitHub Actions wybierz [Android Debug APK](.github/workflows/android-debug.yml) i zielony przebieg dla swojego commita. Każdy push gałęzi uruchamia build. Po dodaniu workflow do gałęzi domyślnej dostępny będzie też przycisk Run workflow.
2. W sekcji Artifacts pobierz `Lockpick-Lords-Android-arm64-<numer>` w ciągu 14 dni. Rozpakuj ZIP. Zawiera APK oraz sumę SHA-256.
3. Przenieś `Lockpick-Lords-debug.apk` na telefon i otwórz instalator Androida. Oczekiwany ekran to Lockpick Lords z komunikatem o stanie profilu.

Pakiet `pl.shivetay.lockpicklords.debug` używa tymczasowego podpisu na każdy build. Przy konflikcie podpisów odinstalowanie poprzedniej wersji debug usuwa jej lokalny profil. Do testów aktualizacji z zachowaniem danych potrzebny będzie stały klucz testowy. Workflow nie publikuje gry w Google Play.

## Fundament aplikacji

- Boot przez ProfileService wczytuje profil lub tworzy go przy pierwszym starcie. EventBus przekazuje wynik inicjalizacji. PlatformServices udostępnia adaptery offline bez wywołań sieciowych.
- SaveService używa `user://save/slot_0.json` i kopii `slot_0.bak`. Schemat 1 dotyczy tylko początkowych liczników profilu. Pełny schemat §16.2 i migracje pozostają do wdrożenia. Uszkodzonego zapisu bez poprawnej kopii ani nowszego schematu gra nie nadpisuje. Zapis tymczasowy używa flush, odczytu kontrolnego SHA-256 i zmiany nazwy. Trwałość po zaniku zasilania wymaga osobnej weryfikacji fsync na urządzeniu.
- GameClock przesuwa czas jawnie o całkowitą liczbę sekund. Dla niezależnych strumieni PCG32 twórz instancje `preload("res://core/rng.gd").new(initial_seed, stream_id)`. Test sprawdza wzorzec PCG32, nie pełną symulację skoku.

## Układ repozytorium

`game/` odpowiada `res://` z §6.2 dokumentacji v2.4. Katalogi oznaczone przez `.gitkeep` rezerwują miejsce na przyszłe moduły.

| Katalog | Odpowiedzialność |
| --- | --- |
| game/core, core/services | Zegar, zapis, profil i interfejsy usług |
| game/sim/{plan,recon,ai} | Typowany GDScript, symulacja bez scen i UI, stała precyzja i jawny seed |
| game/procgen, solver, editor | Generator, walidacja planów i narzędzia autorów |
| game/meta, net, pvp | Progresja, komunikacja online i rywalizacja |
| game/ui, view, assets | Ekrany, prezentacja symulacji, grafika i audio |
| game/data, tests | Dane, tłumaczenia i plany wzorcowe |
| server/supabase | Migracje, testy bazy i Edge Functions |
| server/verifier | Weryfikacja przebiegów tym samym rdzeniem co klient |

Makiety i wcześniejszy prototyp przeglądarkowy są lokalnymi materiałami referencyjnymi poza projektem silnika. Do repozytorium nie dodawaj danych uwierzytelniających ani kluczy podpisu.
