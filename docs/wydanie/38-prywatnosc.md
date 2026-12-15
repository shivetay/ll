# 38. Prywatność i wymagania sklepu

[Plan wydania](README.md) · LL-003, LL-004, LL-031, LL-032, LL-058, LL-059, LL-060, LL-061, LL-062, LL-063, LL-064, LL-065, LL-070, LL-071, LL-072, LL-076

Przegląd wymagań dla gry telefonicznej na 15 grudnia 2026. Lista robocza do potwierdzenia na koncie wydawcy oraz artefakcie RC. Nie jest oświadczeniem o zgodności, opinią prawną ani gotowym formularzem. Przy każdej wysyłce wpisz datę ponownej weryfikacji i dowód z właściwej Console.

## Sprawdzenia dystrybucji

| Zakres | Wymaganie i zastosowanie | Dowód |
|---|---|---|
| Konto | Ustal typ, datę utworzenia i stan weryfikacji. Dla osobistych kont utworzonych po 13.11.2023 Google wymaga przed wnioskiem o produkcję przynajmniej 12 testerów zapisanych w teście zamkniętym nieprzerwanie przez co najmniej 14 dni. [Wymagania testów](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) | Status i decyzja o dostępie. Zaproszenie lub pojedyncza instalacja nie potwierdza ciągłości. |
| System | Dla nowych aplikacji i aktualizacji telefonicznych od 31.08.2026 target API co najmniej 36. [Tabela Google](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en) | Odczyt z końcowego manifestu oraz raport Play. Minimalna wersja API 26 pozostaje założeniem projektu. |
| Biblioteki | Dla wersji 64-bitowej sprawdź obsługę stron 16 KB w silniku i wszystkich bibliotekach natywnych według [instrukcji Androida](https://developer.android.com/guide/practices/page-sizes). | Raport analizy pakietu, test na środowisku 16 KB i pełna wizyta |
| Dystrybucja | AAB, właściwy pakiet i Play App Signing według [instrukcji podpisu](https://developer.android.com/studio/publish/app-signing). | Odcisk publicznego certyfikatu, aktualizacja bez utraty profilu |
| Zawartość | Opisz grupy odbiorców, dostęp recenzenta, reklamy i treść. Wypełnij kwestionariusz klasyfikacji IARC dla faktycznej gry. [Przygotowanie do przeglądu](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en) | Zapisać odpowiedzi i otrzymane klasyfikacje. Nie przypisuj kategorii wiekowej na podstawie samego stylu grafiki. |

Sprawdź w szczególności humor, przestępczość w konwencji gry, symulowane zakłady w lokalu „Trzy Kości”, alkohol i poziom przedstawianej przemocy. Oceń rzeczywiste funkcje także w opcjonalnych dialogach. Nie deklaruj automatycznie gry dla dzieci ani określonej kategorii wiekowej. Weryfikuj każdą dołączoną bibliotekę, jej wersję, uprawnienia, przeznaczenie, wymagania wobec API i zmiany w scalonym manifeście.

## Przepływy danych i warianty

| Źródło | Wariant solo i kontrola | Co zmienia ocenę |
|---|---|---|
| Nazwa postaci, stan gry, historia, ślady | Docelowo lokalne. Trzy miejsca to projekt. Zweryfikuj miejsca składowania, kopie i faktyczne usuwanie. | Synchronizacja, wsparcie ze zrzutem, zewnętrzne SDK |
| Język, dźwięk, dostępność | Preferencje instalacji mogą pozostać po usunięciu bohatera. Udostępnij osobny reset ustawień. | Synchronizacja preferencji |
| Kontakt z pomocą | Użytkownik sam może skopiować podgląd 39. Kopiowanie nie jest wysłaniem. | Po wysłaniu e-maila wydawca otrzymuje adres i treść. Ustalić rzeczywistych odbiorców i retencję. |
| Błędy i pomiary | Bazowo lokalne testy. Osobno opisać raporty dostępne przez platformę. | LL-059 wymaga ponownego audytu SDK, zgód, zawartości i retencji. |
| Reklamy, płatności, konta | Poza proponowaną wersją podstawową bez IAP. Zwykła płatna dystrybucja to odrębny przepływ platformy. | Ponownie ocenić LL-060–063, dane transakcji, identyfikatory oraz dostawców. |

**Kopia urządzenia.** [Android Auto Backup](https://developer.android.com/identity/data/autobackup) domyślnie może objąć dane aplikacji. Sprawdź manifest, reguły kopii i transfer między telefonami dla docelowych wersji. Przetestuj przywrócenie po usunięciu bohatera. Nie obiecuj, że dane nigdy nie opuszczą urządzenia, dopóki te zachowania nie zostaną ustalone. Lokalna kopia slotu i kopia systemowa to odrębne mechanizmy.

## Ujawnienia i decyzja o publikacji

1. [Polityka danych użytkownika](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en) oraz [przegląd aplikacji](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en) wymagają dostępnej polityki także dla gry bez zbierania danych wrażliwych. Przygotować konkretną publiczną stronę HTML z ważnym HTTPS, bez logowania, ograniczeń geograficznych i edycji przez czytelników. Link w grze oraz sklepie. Wersja offline dostępna z 55. [Robocze teksty PL/EN](polityka-robocza.md) wymagają uzupełnienia.
2. [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en) sprawdź również dla testu zamkniętego. Wyjątku dla aplikacji dostępnej wyłącznie w testach wewnętrznych nie przenoś na inne kanały. Sprawdź wszystkie aktywne warianty i SDK. Nie zaznaczaj z góry „brak danych”.
3. Na czystym urządzeniu porównaj zachowanie przed wyborem, po odmowie, po włączeniu i wycofaniu każdej funkcji opcjonalnej. W projekcie LL-058 brak zgody pozostawia pomiary opcjonalne wyłączone. Brak usługi oznacza brak martwego przełącznika. Zapisz wyniki bez sekretów. Powtórz po aktualizacji SDK.
4. Usunięcie profilu lokalnego dotyczy także odpowiadających kopii i danych roboczych. Nie przywracaj usuniętej generacji. Jeżeli w przyszłości gra umożliwi tworzenie kont, uwzględnij ścieżkę usunięcia w grze i poza nią według [zasad Google](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en) oraz LL-063.
5. Przed LL-071 właściciel potwierdza tożsamość administratora, kontakt, dostawców, cele, retencję, podstawy i prawa dla wybranych rynków. Porównaj PL/EN, stronę, wersję w aplikacji i deklaracje ze stanem artefaktu. Każda niezgodność, nieustalony odbiorca albo brak adresu strony wstrzymuje wydanie.
