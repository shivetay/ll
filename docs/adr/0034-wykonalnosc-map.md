# ADR 0034 · Kontrola wykonalności tras w generatorze

## Kontekst

W trzeciej części [LL-041](https://github.com/shivetay/ll/issues/41) sprawdzamy [światy 12 rodzin](0033-swiat-lokacji.md). Bot LL-029 korzysta z konkretnych obiektów ręcznego zamku M1. Nowy [walidator](../../game/sim/maps/validation.gd) działa w narzędziu autora i w testach. Wynik OK potwierdza istnienie trasy dla zadanych warunków. Do dopuszczenia oferty pozostają m.in. wymagania zasobów, pełna symulacja 32 prób i progi K.

## Decyzja

- Dla każdej znanej bramy sprawdzamy na pełnej geometrii dojście do głównej interakcji w strefie celu i powrót tą samą drogą. Zajęte stanowiska NPC blokują przejście. Pozostałe interakcje mogą kończyć odcinek. Liczymy najwyżej jedną trasę na wejście. Wynik i ścieżki pozostają po stronie autora. Szkic gracza nie dostaje informacji o drożności ani o trasach.
- Źródłem wejść i potwierdzonych godzin pozostaje World.player. Powyżej K3 w tym wariancie wymagamy potwierdzenia dodatkowego wejścia. Opcja spotkania wymaga wizyty przy interakcji pierwszej osoby przed celem, podczas potwierdzonego pierwszego bloku pracy. Można poczekać do początku bloku. Praca po przerwie pozostaje niepotwierdzona.
- Domyślna umowa kontrolna zaczyna się o 05.00 wybranego dnia i trwa 48 godzin. Zwiad kosztuje 720 minut, wizyta 1440, czekanie przed wizytą do 1440. Zakończenie w terminie jest dozwolone. Ruch wewnątrz wizyty kosztuje 2 sekundy na kafel. Na potrzeby kontroli każda interakcja trwa jedną sekundę. Wyjście musi nastąpić przed końcem 1800 sekund. Zegara świata nie zwiększamy ponownie o czas ruchu.
- Tylko [warianty testowe](../../game/tests/gut/test_map_keys.gd) nakładają zamki na wszystkie wejścia do wskazanej strefy. Klucz leży przy głównej interakcji strefy źródłowej. Wszystkie podane klucze są wymagane. Sprawdzamy do trzech kluczy i sześciu kolejności pobrania zgodnych z zależnościami. Powrót odwraca przebytą trasę, klucze wracają kolejno do swoich źródeł. Termin due_s liczy się od początku wizyty, włącznie z ostatnią sekundą czynności zwrotu. Model nie uwzględnia kopii, udźwigu ani rzutów A15–A18.
- Raport check-1 rozróżnia m.in. brak wiedzy, nieobecność osoby w potwierdzonym oknie, cykl zależności, brak przejścia, przekroczenie czasu, spóźniony zwrot i przekroczenie limitu kluczy. NO_PLAN dotyczy badanej kolejności etapów i powrotu po własnej trasie. Inna metoda wyjścia może zmienić wynik.

## Sprawdzenie

W Godocie 4.6 otwórz **LL M1 → Generator map** i wybierz Pałac, K16, ziarno 0, dzień 1. Porównaj szkic, zwiad i rozmowę w raporcie autora. Suwak czasu przesuwa podgląd aktorów, a trzy scenariusze mają stałe godziny startu. Po przełączeniu na widok gracza raport znika. [Testy](../../game/tests/gut/test_map_validation.gd) wypisują w logu CI wiersze LL041 dla 12 rodzin. Generator i walidator pozostają poza eksportem Android. Bank ziaren i grywalna tablica pozostają w #41.

## Korekta po przeglądzie #144

Oba pola gniazda X rozpoczynają wspólne przeszukiwanie. Wybieramy krótsze dojście do pierwszego etapu, przy remisie pierwszeństwo ma pole 5. Powrót kończy się na wybranym polu. W raporcie pozostaje jedno podejście na bramę.

Wariant testowy wskazuje strefę pobrania klucza. Gdy źródłem jest strefa wejścia, musi ono być znane w chwili rozpoczęcia wizyty. Po oczekiwaniu do następnej doby obsadę wyliczamy z tego samego układu na dzień wejścia. Dowody ze zwiadu zachowują czas pozyskania i własne terminy ważności.

Przed odczytem pozycji porównujemy obsadę, obiekty stanowisk i wszystkie bloki z ponownie wygenerowanym wzorcem tego dnia. Przerwa zastępująca pracę na tym samym stanowisku i w tych samych godzinach oznacza niedostępność rozmówcy. Uszkodzone dane dają BAD_WORLD. [Testy regresji](../../game/tests/gut/test_validation_regressions.gd) obejmują obie sytuacje.
