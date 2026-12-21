# Lockpick Lords

Gra 2D o planowaniu średniowiecznych skoków, przeznaczona wyłącznie na [Androida](docs/adr/0003-android.md). Boot inicjalizuje lokalny profil. „Rozpoznanie” otwiera [osobny scenariusz M1](docs/produkcja/LL-016-rozpoznanie.md) ze 120 sztukami złota i terminem 48 h. Przycisk „Zaplanuj skok” otwiera [planer M0.1](docs/start/06-prototyp.md) w PL lub EN. „Próba” sprawdza szkic na podstawie wiedzy gracza. „Skok” wykonuje wizytę testową i wyświetla raport z opcją poprawienia kopii. Kolejne kroki opisuje [backlog GitHub](BACKLOG.md).

Na ekranie startowym **Kryjówka** prowadzi do stołu planów, poczty z ofertami i raportami, informacji, skrzyni, warsztatu i rozwoju postaci. Miasto i ekwipunek czekają na szkolenie LL-053. [Przejścia i kontrola LL-034 na telefonie](docs/adr/0019-kryjowka.md).

**Warsztat** w kryjówce pozwala wybrać własny wytrych na skok, naprawiać i sprzedawać narzędzia oraz wytwarzać je z materiałów. **Ćwiczenia → Trening** otwierają darmową salę I. [Zasady LL-035 i kontrola na telefonie](docs/adr/0020-gospodarka.md).

**Księga postaci** prowadzi do kreatora, statystyk i umiejętności. [Zasady LL-033 i kontrola na telefonie](docs/adr/0018-profil.md).

[Projekt solo 3.0 • zakres, architektura, dane, zapis, nawigacja i prototyp](docs/start/01-gdd.md)

Nowa próba M1 otwiera okno skoku na 30 minut i talię A01–A14. Strzałki przewijają karty. Dotknij wybranego kroku ponownie, żeby zmienić jego wariant. [Checklista LL-017 na telefon](docs/produkcja/LL-017-telefon.md) zawiera też test aktualizacji dotychczasowego zapisu.

W **Rozpoznanie → Wybierz dziedziniec** włączysz psa, wiatr i cywilów. Po zwiadzie sprawdź kierunek wiatru w planerze. [Zasady i kroki testu LL-020](docs/adr/0007-dziedziniec.md).

W nowym M1 dotknij punktu mapy, aby otworzyć talię. Po zwiadzie zmień godzinę skoku i sprawdź możliwe spotkania na liście kroków. [Harmonogram i test na telefonie LL-021](docs/adr/0008-planer-dotykowy.md).

W nowym M1 otwórz **Ocena planu**, zapamiętaj wariant A i zmień plan. Przycisk **Próba** odtwarza jedną stałą próbkę bez zapisywania wizyty. [Zasady i kroki testu LL-022](docs/adr/0009-ocena-planu.md).

Na ekranie startowym wybierz **Dźwięk**, aby zmienić muzykę, efekty, napisy i wibracje. [Audio M1 i kontrola na Androidzie](docs/adr/0013-audio.md).

W Godocie 4.6 wybierz **LL M1** na górnym pasku, aby otworzyć [edytor zamku](docs/adr/0014-edytor.md). Szkice i eksporty trafiają do `user://levels/`. Wtyczka działa wyłącznie w edytorze.

W **LL M1 → Świat autora** wybierz wariant zamku i **Znajdź plany**. [Bot LL-029](docs/adr/0015-solver.md) weryfikuje każdy plan na 32 ziarnach i osobno pokazuje progi dla wybranego K.

## Praca z agentem

Zacznij od [instrukcji agenta](AGENTS.md) i [rejestru lekcji](docs/LESSONS.md).

## Start

1. Przygotuj [Godot 4.6-stable](https://github.com/godotengine/godot/releases/tag/4.6-stable) (standard, GDScript) i Git LFS. Do eksportu użyj `Godot_v4.6-stable_export_templates.tpz` z tego samego wydania. [Instalator Android](scripts/android/install.sh) zawiera sumy SHA-512 edytora Linux x86_64 i szablonów. Dla archiwum `Godot_v4.6-stable_macos.universal.zip` SHA-256 wynosi `fc15ceb6280420f117ab4ef62332654db0088078faeeb9025dd814276185ed3b`.
2. W świeżym klonie sprawdź wersję i pobranie próbki LFS. Oczekuj `4.6.stable.official.89cea1439` oraz pustego wyniku `diff`. Próbka jest poza katalogiem gry.

```bash
godot --version
git lfs install --local
git lfs pull
git lfs pointer --file=.github/lfs-probe.txt | diff -u <(git show HEAD:.github/lfs-probe.txt) -
```

3. Zaimportuj [game/project.godot](game/project.godot) w Godot i uruchom projekt (F5). Po uruchomieniu zobaczysz kryjówkę z przyciskami „Rozpoznanie” i „Zaplanuj skok”.
4. Z katalogu repozytorium sprawdź start bez okna.

```sh
godot --headless --path game --editor --quit
godot --headless --path game --quit-after 2
godot --headless --path game --script res://tests/foundation.gd --quit-after 120
```

Docelowa platforma to Android w poziomie. Bazowy widok 1280×720, renderer Compatibility, filtrowanie nearest dla pixel artu. Boot nie wymaga kluczy ani logowania.

Ostatnie polecenie uruchamia samodzielny test bez dodatkowego frameworka. Oczekuj `Foundation failures: 0`, kodu 0 i braku błędów w logu. Test używa osobnego katalogu w `user://`.

## Kontrola PR

[Pull request tests](.github/workflows/pr-tests.yml) sprawdza wynik połączenia z `main` na czystym runnerze. Kontrola `pr-tests` działa bez sekretów wydania. Dla gałęzi w tym repozytorium push uruchamia też wymagany `apk`. Obecna konfiguracja nie uruchamia `apk` dla pushów do forków.

Testy Godota działają równolegle na ARM64 i x86_64. Każdy proces sprawdza własną architekturę i porównuje dwa ślady z tym samym [wzorcem SHA-256](game/tests/gut/test_determinism.gd). W logu wyszukaj `LL007`. Kontrola `pr-tests` wymaga sukcesu obu zadań. Oba formaty eksportu są przeznaczone dla Androida ARM64.

Uruchom z katalogu repozytorium po pobraniu LFS. Potrzebne są Bash, Python 3, Godot 4.6-stable, curl, unzip, rsync i shasum.

```bash
python3 docs/produkcja/sprawdz.py
python3 docs/mechaniki/proby.py
python3 docs/solo/Lockpick-Lords-systemy.py
python3 docs/wydanie/sprawdz.py
scripts/ci/test-godot.sh
```

[Skrypt](scripts/ci/test-godot.sh) sprawdza SHA-256 archiwum [GUT 9.6.1](https://github.com/bitwes/Gut/releases/tag/v9.6.1) ([MIT](https://github.com/bitwes/Gut/blob/c80954f47bed74a0a2c471d472c0389f98e0a8f6/addons/gut/LICENSE.md)). Opcjonalnie ustaw `GODOT` na ścieżkę do silnika i `GUT_ZIP` na lokalne archiwum przypiętego commita. Skrypt tworzy tymczasową kopię, importuje ją, uruchamia Boot, dotychczasowe testy fundamentów i GUT. Oczekuj kodu 0 oraz podsumowania GUT.

Nowe testy dodawaj według obszaru w [game/tests/gut](game/tests/gut) jako `test_*.gd` dziedziczące po `GutTest`. Plik `.gdignore` ukrywa je w zwykłym projekcie i przy eksporcie. Kopia testowa pomija ten plik. Każdy zestaw musi mieć wynik w raporcie JUnit. Błąd silnika w logu, nieudany lub pominięty test i brak raportu zatrzymują przebieg.

[Regresje LL-030](docs/adr/0016-regresje.md) sprawdzają 17 scenariuszy na obu CPU przed eksportem APK. Dokument opisuje raport pierwszej różnicy i akceptację zmian wzorców.

## APK testowe na telefon ARM64

1. Otwórz [Android Debug APK](https://github.com/shivetay/ll/actions/workflows/android-debug.yml). Każdy push gałęzi uruchamia testy, eksport, podpisanie i weryfikację APK. Aby zbudować nową wersję ręcznie, wybierz **Run workflow** i gałąź `main`.
2. W podsumowaniu zielonego przebiegu kliknij **Pobierz ZIP z APK i sumą SHA-256**. Pobieranie wymaga zalogowania do GitHuba. Artefakt jest dostępny przez 14 dni.
3. Rozpakuj ZIP i zainstaluj `Lockpick-Lords-debug.apk` na telefonie ARM64. Oczekiwany ekran to Lockpick Lords z komunikatem o stanie profilu.

**Aktualizacje z zachowaniem profilu** wymagają kolejnych buildów z `main`. Pakiet `pl.shivetay.lockpicklords.debug` używa wtedy stałego klucza debug. Każdy nowy przebieg otrzymuje `versionCode` równy numerowi workflow. Ponowienie tego samego przebiegu zachowuje numer.

Gałęzie robocze i starsze APK mają tymczasowe podpisy. Przy konflikcie podpisów odinstalowanie poprzedniej aplikacji usuwa jej lokalny profil. Do testów aktualizacji używaj wyłącznie APK z nowym podpisem z `main`.

## Kontrolny AAB ARM64

Po scaleniu wybierz **Actions → Android test AAB → Run workflow**. Pobierz pakiet i sumę SHA-256 z podsumowania. [Zasady podpisu i test aktualizacji](docs/AUTOMATYZACJA-WYDAN.md#kontrolny-aab-arm64) opisują ograniczenia tej próby. Do instalacji na telefonie pobierz APK z sekcji powyżej.

## Dystrybucja wewnętrzna · dry-run

[Instrukcja LL-032](docs/AUTOMATYZACJA-WYDAN.md#próba-dystrybucji-wewnętrznej-ll-032) prowadzi od budowy próbnego AAB do zatwierdzenia konkretnego SHA-256 na `main`. Wersja z PR ma tymczasowy podpis. Publikacja w Google Play pozostaje wyłączona.

## Fundament aplikacji

- Boot przez ProfileService wczytuje profil lub tworzy go przy pierwszym starcie. EventBus przekazuje wynik inicjalizacji. PlatformServices udostępnia adaptery offline bez wywołań sieciowych.
- [Zapis offline v2](docs/adr/0004-zapis-offline.md) w `user://save/v2` przechowuje indeks trzech miejsc. Boot otwiera miejsce 0. SaveService czyta stary `slot_0.json` i kopię `slot_0.bak` do jednorazowej migracji. Odzysk poprzedniej rewizji wymaga potwierdzenia. Nowszy nieobsługiwany format blokuje zapis.
- Szkic zapisuje się po 2 s bez edycji, przy wyjściu z planera i przejściu w tło. Po restarcie wybierz „Zaplanuj skok”, aby otworzyć szkic lub ostatni raport. „Popraw kopię” wraca do edycji. Zamek M0.1 zachowuje niezależne próby. Pełny wybór profilu, kreator i licznik LL-024 pozostają osobnymi zadaniami.
- Testy awarii to `game/tests/gut/test_offline_*.gd`. Na telefonie sprawdź zachowanie szkicu po zamknięciu procesu, wznowienie raportu i aktualizację z tym samym podpisem. Trwałość po nagłej utracie zasilania wymaga próby sprzętowej.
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
