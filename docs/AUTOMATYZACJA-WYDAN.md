# Automatyzacja wydań

[Android Debug APK](../.github/workflows/android-debug.yml)
buduje testowe APK ARM64 po pushu gałęzi lub ręcznie. Sprawdza start, testy podstawowe,
podpis i identyfikator pakietu. [Instrukcja pobierania](../README.md#apk-testowe-na-telefon-arm64).
Eksporty kontrolne nie publikują gry w Google Play.

## Podpis APK debug

- Środowisko GitHub `android-debug` dopuszcza tylko gałąź `main`. Sekrety `ANDROID_DEBUG_KEYSTORE_BASE64` (PKCS12, alias `androiddebugkey`) oraz `ANDROID_DEBUG_PASSWORD` trafiają do kroku podpisywania. Weryfikacja sprawdza odcisk SHA-256 certyfikatu przed udostępnieniem APK. Brak klucza blokuje build z `main`.
- Pozostałe gałęzie używają środowiska `android-preview` bez sekretów i klucza generowanego na runnerze. Klucz debug służy wyłącznie testom. Zmiana klucza przerywa zgodność aktualizacji. GitHub nie pozwala odczytać sekretu z panelu po zapisaniu.
- Kontrola `apk` wymagana na `main` obejmuje wszystkie etapy. Numer przebiegu ustala `versionCode` w kopii presetu na runnerze. Przed zastąpieniem workflow sprawdź ciągłość numeracji.

## Kontrolny AAB ARM64

[Android test AAB](../.github/workflows/android-bundle.yml) uruchamia się ręcznie oraz na PR zmieniającym preset, skrypty Androida lub ten workflow. Po kontroli obu CPU używa Godota 4.6-stable z szablonem Gradle, Temurin 17.0.18+8, platformy 35, Build Tools 35.0.1, NDK 28.1.13356709 i bundletool 1.18.3. Konfiguracja odpowiada [eksportowi Android Godota 4.6](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_android.html).

- Preset Android Release ma pakiet `pl.shivetay.lockpicklords`, minSdk 24, targetSdk 35 i wersję 0.1-test. Godot tworzy niepodpisany plik. CI używa jarsigner i sprawdza podpis względem osobnego certyfikatu testowego. Klucz PKCS12 jest tymczasowy i nie trafia do artefaktu.
- W przebiegu o numerze N powstają wersje 3N−2 i 3N−1 z tego samego kodu i z tym samym kluczem. [Bundletool](https://developer.android.com/tools/bundletool) sprawdza AAB i tworzy instalacyjne APK. Na świeżym emulatorze pierwsza wersja importuje profil v1 z 127 złota i 54 XP. Druga uruchamia się po aktualizacji przez `adb install -r`. Test wymaga odpowiednio numerów 3N−2 i 3N−1 odczytanych z Androida.
- W kontrolnym AAB flaga `ll031_probe` włącza potwierdzenie poprawnej inicjalizacji ProfileService. Po każdym starcie gra zapisuje skrót identyfikatora, rewizji i profilu odczytanego z pamięci. Skrypt usuwa potwierdzenie po odczycie i przed kolejnym startem wymaga jego braku. [Walidator](../scripts/android/check_update.py) sprawdza aktywny slot, sumy indeksu i manifestu, tożsamość rewizji, rozmiary i sumy state, visits oraz ledger. Porównuje też stan z profilem testowym i wyniki obu uruchomień. Lokalnie uruchom `python3 -B -m unittest discover -s scripts/android -p 'test_*.py'` z katalogu repozytorium.
- Pobierz ZIP z nowszym AAB i sumą kontrolną. Po rozpakowaniu uruchom `shasum -a 256 -c Lockpick-Lords-test.aab.sha256`. Artefakt jest dostępny przez 14 dni. Nie wysyłaj tego pliku do sklepu. Każdy przebieg używa innego klucza. Profil debug APK jest oddzielny.
- LL-004 i LL-031 pozostają otwarte. Przed pierwszą wysyłką trzeba potwierdzić konto, identyfikator i wymagania sklepu, przygotować stały klucz wysyłania z bezpieczną kopią, skonfigurować Play App Signing i sprawdzić aktualizację na telefonie przez Google Play. Próba LL-032 jest opisana poniżej.

## Próba dystrybucji wewnętrznej LL-032

1. Na `main` uruchom **Android test AAB** przez **Run workflow**. Po zielonych testach pobierz artefakt `LL032-internal-N`, sprawdź manifest, commit i numer wersji. Po rozpakowaniu uruchom `shasum -a 256 -c Lockpick-Lords-internal.aab.sha256`. Porównaj wynik z podsumowaniem CI.
2. Właściciel repozytorium po przeglądzie uruchamia **Android Internal Release** z chronionego `main`. Podaje **Run ID** z podsumowania pierwszego workflow oraz 64 małe znaki SHA-256 AAB. Numer N i Run ID są różnymi polami.
3. [Workflow akceptacji](../.github/workflows/android-internal.yml) pobiera wyłącznie kandydata z najnowszego ręcznego przebiegu na bieżącym `main`. Wymaga sukcesu i pierwszej próby. Sprawdza podpis, odcisk certyfikatu i wskazaną sumę. Bundletool odczytuje manifest Androida z pobranego AAB. Przed akceptacją workflow ponownie pobiera listę przebiegów i stan ochrony gałęzi, sprawdza commit, a następnie porównuje pakiet, wersję, SDK i ABI z wymaganiami przebiegu. Pole `simulated_track` w manifeście pokazuje planowaną treść [zmiany ścieżki Play](https://developers.google.com/android-publisher/api-ref/rest/v3/edits.tracks) dla jednej wersji na internal. Status completed jest częścią symulacji. Wynik `published=false` oznacza zakończenie próby bez wysyłki. Artefakt PR służy wyłącznie weryfikacji technicznej.
4. Po awarii uruchom **nowy** przebieg budowania. Ponowienie tego samego przebiegu z ponownym eksportem jest blokowane. Gdy zmienił się main albo wygasł artefakt, potrzebny jest aktualny build i nowa akceptacja.

[Decyzja o numeracji](adr/0017-internal.md) opisuje zakres dry-run. Wersja LL-032 jest trzecim eksportem z tego samego commita, podpisanym tym samym tymczasowym kluczem. Emulator sprawdza aktualizację, uruchomienie procesu, brak potwierdzenia LL-031 oraz zachowanie plików. Następnie otwiera planer, zmienia wejście na południowe i sprawdza, czy autozapis utworzył nową rewizję tego samego profilu ze zmienionym wejściem, 127 złota i 54 XP. Żaden workflow nie otrzymuje konta usługi Play ani stałego klucza.

## Projekt wzorcowy

Poniżej jest opis automatyzacji działającej w projekcie wzorcowym (Castle Defender,
Godot 4.7, Android, Supabase) i plan przeniesienia. Opis powstał z plików repozytorium; ustawień na
GitHubie (środowiska, sekrety, przebiegi) nie sprawdzano.

## Droga wydania w projekcie wzorcowym

```text
PR-y scalone do main
  → „Przygotuj wydanie” (ręcznie): changelog + nowa wersja + PR „Wydanie X.Y.Z”
  → merge tego PR (właściciel)
  → tag vX.Y.Z (tylko na prośbę właściciela)
  → „Wydanie”: testy → debug APK + GitHub Release → pack weryfikacji → AAB do Google Play
  → ręcznie: serwer produkcyjny, potem AAB w Play Console
```

Kolejność po tagu: najpierw test, potem serwer produkcyjny, na końcu telefony. Nowy klient nie trafia do
graczy, zanim serwer go obsłuży, a serwer musi działać także z poprzednią wersją gry ze sklepu.

## Stworzone workflowy

| Workflow (plik) | Kiedy rusza | Co robi |
|---|---|---|
| **CI** (`ci.yml`) | PR, push na `main`, ręcznie, wywołanie z „Wydania” | Testy Godota headless na 3 maszynach i testy bazy pgTAP |
| **Przygotuj wydanie** (`prepare-release.yml`) | ręcznie (`patch`, `minor`, `major`, `X.Y.Z`) | Changelog, podbicie wersji, gałąź `chore/wydanie-X.Y.Z` i PR |
| **Wydanie** (`release.yml`) | tag `v*.*.*`, ręcznie | Testy, debug APK, GitHub Release, pack weryfikacji bitew, podpisany AAB |
| **Wdrożenie Supabase** (`deploy-supabase.yml`) | test: merge do `main` zmieniający `supabase/`; produkcja: ręcznie | Migracje, potem Edge Functions |
| **Wtyczka Android** (`push-plugin.yml`) | zmiany w kodzie wtyczek lub skryptach budowy, ręcznie | Kompilacja wtyczek (push, logowanie Google, reklamy) do AAR |
| **Dependabot** (`dependabot.yml`) | raz w miesiącu | Jeden PR z aktualizacjami akcji GitHub |

### CI
- Dla zmian tylko w `*.md`, `docs/`, `.claude/`, `.cursor/` przy PR i pushu nie rusza.
- Kroki: zgodność wersji, testy narzędzi, import, kompilacja skryptów, test dymny (300 klatek), testy
  logiki, sprawdzenie packa weryfikacji. Test dymny jest oceniany po logu, nie po kodzie wyjścia.
- Nowszy przebieg na tej samej gałęzi anuluje starszy.

### Przygotuj wydanie
- `tools/changelog.py` robi wpis z każdego PR scalonego do `main` od ostatniego tagu. Tytuł PR to wpis.
- Podsekcję wybiera etykieta (`dodane`, `zmienione`, `naprawione`, `usuniete`) albo prefiks gałęzi
  (`feat/` → Dodane, `fix/` → Naprawione, reszta → Zmienione). `bez-changelogu` pomija PR.
- `tools/version.py` trzyma jedną wersję w `project.godot`, `export_presets.cfg` i `CHANGELOG.md`.
  Kod wersji Androida = `MAJOR*10000 + MINOR*100 + PATCH`.
- PR otwarty tokenem Actions nie uruchamia CI. Wymaga włączonego *Allow GitHub Actions to create and
  approve pull requests*.

### Wydanie
- Tag musi zgadzać się z wersją w repo, inaczej job kończy się błędem.
- **Debug APK** wskazuje bazę testową i ma testowe reklamy. Trafia do GitHub Release (wersje `0.*` jako
  pre-release, opis z changelogu).
- **AAB** wskazuje produkcję, jest podpisany kluczem wysyłania z sekretów i jest tylko artefaktem
  (30 dni). Do Play Console wgrywa się go ręcznie. Bez sekretów klucza job pomija AAB z ostrzeżeniem.
- **Pack weryfikacji** (`verify_<wersja>.pck` + SHA-256) to symulacja bitwy dla workera na serwerze.
  Starych packów się nie kasuje.
- Każdy job z bazą sprawdza, że adres wskazuje właściwe środowisko. Klucz i `google-services.json` są
  kasowane z runnera po budowie.

### Wdrożenie Supabase
- Test wdraża się sam, produkcja tylko ręcznie, z `main`, po zatwierdzeniu w środowisku `production`.
- Najpierw `supabase db push`, potem funkcje. `tools/deploy_functions.py` blokuje funkcje, gdy na
  projekcie brakuje migracji z repo.
- Przerwanie nie jest automatyczne (`cancel-in-progress: false`), żeby nie zostawić części funkcji
  w starej wersji.

## Skrypty

| Skrypt | Rola |
|---|---|
| `.github/scripts/run_checks.sh` | Pełna weryfikacja, lokalnie i w CI |
| `.github/scripts/run_tests_parallel.sh` | Testy logiki równolegle |
| `.github/scripts/run_pgtap.sh` | Migracje i testy bazy na tymczasowym Postgresie 16 |
| `.github/scripts/install_godot.sh` | Godot z przypiętą wersją i sumami SHA-512 |
| `.github/scripts/install_supabase_cli.sh` | Supabase CLI w przypiętej wersji |
| `.github/scripts/supabase_config.sh`, `android_sdk_config.sh` | Konfiguracja klienta i Android SDK na runnerze |
| `.github/scripts/build_*_plugin.sh` | Budowa wtyczek Androida |
| `.github/scripts/build_verify_pack.sh` | Eksport i sprawdzenie packa weryfikacji |
| `tools/version.py`, `tools/changelog.py` | Wersja i changelog |
| `tools/deploy_functions.py` | Wdrożenie Edge Functions |
| `tools/copy_test_config.py` | Konfiguracja z produkcji do testu, bez danych graczy |

## Sekrety i zmienne (same nazwy)

| Nazwa | Rodzaj | Do czego |
|---|---|---|
| `ANDROID_UPLOAD_KEYSTORE_BASE64`, `ANDROID_UPLOAD_KEY_ALIAS`, `ANDROID_UPLOAD_KEY_PASSWORD` | sekret | Podpis AAB |
| `GOOGLE_SERVICES_JSON` | sekret | Powiadomienia push |
| `SUPABASE_ACCESS_TOKEN`, `SUPABASE_DB_PASSWORD` | sekret (środowiska `test`, `production`) | Wdrożenie bazy i funkcji |
| `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `GOOGLE_WEB_CLIENT_ID` | zmienna (repo = produkcja, środowisko `test` = test) | Konfiguracja klienta |
| `ADMOB_APP_ID`, `ADMOB_REWARDED_UNIT` | zmienna | Reklamy w AAB |

Wartości nigdy nie trafiają do repo, PR ani issue.

## Czego automat nie robi

Merge'a i tagu, wgrania AAB do Play Console i etapowego wdrażania, aktualizacji workera na serwerze,
wpisu nowej wersji symulacji w bazie, progów wymuszenia aktualizacji i testu na telefonie.

## Przeniesienie do Lockpick Lords

| Kolejność | Co | Zadanie z backlogu |
|---|---|---|
| 1 | CI dla PR (import, start headless, testy) | LL-005 |
| 2 | Preset Android, podpisany AAB, klucze | LL-031 |
| 3 | Build wewnętrzny ze sklepu z rosnącym `versionCode` | LL-032 |
| 4 | Środowiska Supabase i ich wdrażanie | LL-043 |

Do zmiany przy kopiowaniu:

- Projekt leży w `game/`, więc polecenia Godota dostają `--path game`, a narzędzia wersji inne ścieżki.
- Godot 4.6.x: w `install_godot.sh` nowa wersja i sumy SHA-512, w `android_sdk_config.sh` nazwa pliku
  ustawień edytora.
- Zasoby w Git LFS: `actions/checkout` z `lfs: true`.
- Skrypty zawierają nazwy, adresy i identyfikatory projektu wzorcowego. Trzeba je zastąpić własnymi.
- LL-032 przewiduje automatyczne wysyłanie na ścieżkę wewnętrzną Play. Projekt wzorcowy tego nie ma.
- Wtyczki Androida i pack weryfikacji przenosić dopiero, gdy będą potrzebne.
