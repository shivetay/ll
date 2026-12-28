# ADR 0039 · Targowisko i odwrócenie uwagi

## Kontekst

W pomiarze [selektora](0038-kandydat-a08.md) wszystkie 30 przypadków Targowiska kończyło się ośmioma odmowami NO_DOOR. Do stoiska P02 prowadzą przejścia plenerowe. Wstawienie drzwi zmieniłoby układ i wymagałoby klucza.

## Decyzja

- [Selektor](../../game/solver/map_candidate.gd) stosuje wersję market-a04-1 dla Targowiska K1–15. Wersja uczestniczy w wyprowadzaniu ziarna mapy i żądaniu rezerwy. Pozostałe rodziny zachowują A08 i dotychczasowe ziarna. Brak drzwi w wariancie A08 nadal jest błędem.
- [Stoisko](../../game/sim/maps/market.gd) ma dwa podejścia. Cicha trasa dochodzi do przedmiotu od strony przeciwnej do stanowiska NPC. Trasa boczna wymaga A04 tuż przed wejściem na pole celu. Obie wracają tą samą drogą do swojej bramy i wymagają ważnego dowodu ze zwiadu. Gracz bez wabika zachowuje cichą trasę.
- [Próba](../../game/sim/maps/trial_visit.gd) odczytuje z karty A04 zużycie jednego wabika, czas bazowy 6 s i hałas 600/1000. Zmęczenie wpływa na czas. Wariant dyskretny wyklucza hałas wabika. Na tym etapie reakcja dotyczy obsługi stoiska. W chwili efektu i zabrania przedmiotu osoba musi pracować przy stoisku według harmonogramu danej próby. Przerwa i nieobecność wykluczają reakcję. Wabik pozostaje zużyty. Efekt trwa 60 s. Próba nie zmienia zapisu.
- Profil wzorcowy ma jeden wabik. Po zwiadzie o 17:00 czeka 930 min do 08:30 następnego dnia, gdy oba warianty obsady pracują. Łącznie ze zwiadem i wizytą potrzebuje 3090 min. Profil gracza ma własny termin, godzinę, stan zmęczenia i liczbę wabików z hero.kit.lure (domyślnie zero). Nie dziedziczy wyposażenia ani oczekiwania wzorca. Edytor pozwala zasymulować jeden wabik.
- Zachowujemy [progi](0035-proby-map.md), najwyżej pięć planów i wspólny limit ośmiu układów. Liczymy raz każdą parę bramy i metody. Porównanie wymaga pełnego progu wzorca i jednego ważnego planu gracza.

## Kontrola i konsekwencje

W Godocie otwórz **LL M1 → Generator map → Targowisko**. Ustaw K1, dzień 1 i ziarno 41. Wybierz A04, następnie porównaj profile przy domyślnej godzinie i bez wyposażenia. Włącz jeden wabik. Liczba podejść gracza rośnie z trzech do pięciu. Sprawdź wybór kandydata i widok gracza po zwiadzie. Raport autora powinien zniknąć.

CI sprawdza [metody i profile](../../game/tests/gut/test_market_access.gd), [wykonanie i dyżury](../../game/tests/gut/test_market_visit.gd) oraz [edytor PL/EN](../../game/tests/gut/test_market_preview.gd). Zakres obejmuje symulację jednej wizyty i narzędzia autora. Tablica gry, bank LL-042 i kalibracja LL-068 pozostają osobno.

## Kontrola po przeglądzie PR #149

Dla A04 zapas obejmuje także czas od zabrania przedmiotu do najbliższej przerwy lub końca pracy w danej próbie. Wykonawca sprawdza dojście bez wcześniejszego przechodzenia przez stanowiska i powrót po tej samej trasie. Podsumowanie weryfikuje 32 różne ziarna, kontekst, bramę, metodę, K, liczbę sukcesów i najmniejszy zapas. Odmowa zachowuje wersję wariantu również przed rozpoczęciem szukania trasy. Gdy brakuje potwierdzonej wizyty gracza, wzorzec pozostaje do wglądu autora, a gracz widzi tylko szkic klienta.
