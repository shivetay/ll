# 31. Automatyzacja testów i eksportów

[Plan wydania](README.md) · LL-002, LL-005, LL-030, LL-031, LL-032, LL-064, LL-072, LL-074, LL-076

## Stan repozytorium

[pr-tests.yml](../../.github/workflows/pr-tests.yml) sprawdza PR do main bez dostępu do środowiska podpisującego. Po kontroli LFS, katalogów i modeli uruchamia [testy silnika](../../scripts/ci/test-godot.sh). GUT działa w jednym procesie dla wszystkich zestawów. Obowiązkowe kontrole main to `pr-tests` i `apk`. Administrator zachowuje możliwość obejścia reguł.

Workflow APK uruchamia ten sam zestaw Godota przed przygotowaniem podpisu. Osobny import projektu do eksportu odbywa się bez dodatku GUT i bez cache kopii testowej.

[android-debug.yml](../../.github/workflows/android-debug.yml) działa na push gałęzi i ręcznie. Runner Ubuntu 24.04 pobiera LFS, Godot 4.6 stable i szablony Androida. Instaluje build-tools 35.0.0 i platformę android-35. Wykonuje import, Boot, foundation.gd i eksport debug. Wymaga braku wpisów SCRIPT ERROR oraz ERROR: i potwierdzenia Foundation failures: 0. Sprawdza podpis, nazwę debug oraz arm64-v8a, zapisuje SHA-256 i archiwum na 14 dni. Nie publikuje AAB. Numer platformy zainstalowanej w CI nie dowodzi targetSdk gotowego pakietu.

## Projekt kolejnych zadań

| Etap i wyzwalacz | Kroki | Kiedy przerwać |
|---|---|---|
| Rozszerzenie testów PR | Dodać wzorce M0 wraz z symulacją | Brak źródła, błąd testu lub log silnika mimo kodu 0 |
| Seria pełna | Odtwórz bank seedów, porównaj ARM64 i x86_64, migracje i kompatybilność śladu | Pierwsza różnica albo brak wyniku wymaganej architektury |
| Debug | Zachowaj istniejący eksport i weryfikację, dopisz identyfikator wersji do raportu | Brak podpisu, inny pakiet lub architektura |
| AAB do testów | Chronione uruchomienie dla zaakceptowanego commita, przypięte SDK/JDK, szablon wydania, rezerwacja numeru, podpis upload, eksport symboli | Brak zgody, wersji narzędzia, zgodnego manifestu lub kontroli 16 KB |
| Internal | Sprawdź hash dostarczonego AAB. Wyślij tylko zatwierdzony artefakt po autoryzacji. Tester instaluje przez Play. | Inny hash, brak poprawnej aktualizacji lub aktywna blokada |
| Produkcja | Oddzielna decyzja dla konkretnej wersji, rynków i daty według 40 | Sam sukces CI nigdy nie rozpoczyna publikacji |

## Bezpieczeństwo procesu

Przy PR z obcego źródła uruchamiaj testy z minimalnymi uprawnieniami i bez sekretów. Kompilację wydania wykonaj z zatwierdzonego kodu w osobnym środowisku. Przypnij rewizje akcji oraz sumy pobieranych narzędzi. Nie uruchamiaj skryptów z artefaktów niezaufanego PR w kroku podpisującym. Klucz przesyłania pozostaje oddzielony od klucza podpisującego aplikację według [Play App Signing](https://developer.android.com/studio/publish/app-signing). Kopia klucza przesyłania w kontrolowanym magazynie, sprawdzony właściciel odzyskania, brak sekretów w logu.

Blokuj równoległą publikację tego samego pakietu. Przy braku odpowiedzi przed ponowieniem sprawdź ścieżkę, versionCode i status istniejącego przesłania. Nie wysyłaj automatycznie nowego pakietu. W razie niezgodności zatrzymaj krok i zachowaj dowody. Nie polegaj na 14-dniowej retencji debug dla archiwum produkcyjnego.

## Próby LL-005 i LL-032

Na gałęzi kontrolnej wymuś jeden nieudany test i potwierdź czerwony przebieg. Przywróć poprawny przypadek. Na czystym runnerze potwierdź obecność obu szablonów, brak lokalnych ustawień autora i wynik importu. W próbie wydania sprawdź zatrzymanie dla starego kodu, pustej sumy, cofniętej zgody i braku kraju. Test na urządzeniu musi wykazać instalację ze ścieżki wewnętrznej i zachowanie profilu. Opis wzorcowej innej gry w [planie automatyzacji](../AUTOMATYZACJA-WYDAN.md) nie jest dowodem działania tych etapów.
