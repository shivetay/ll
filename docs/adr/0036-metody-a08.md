# ADR 0036 · Dwie metody A08 w generatorze

## Kontekst

W [próbach jednej wizyty](0035-proby-map.md) 276 z 454 instancji brakowało jednego podejścia. W piątej części [LL-041](https://github.com/shivetay/ll/issues/41) sprawdzamy osobny wariant zdobycia przedmiotu za zamkniętymi drzwiami. Zachowujemy progi LL-029 oraz zwykłe mapy rooms-2. Samo przesunięcie godziny, zmiana pola bramy lub powtórzenie planu nie tworzy nowego podejścia.

## Decyzja

- [Wariant a08-1](../../game/sim/maps/approaches.gd) działa w narzędziu autora i CI. Wybiera jedno istniejące wewnętrzne gniazdo I do strefy celu, preferując sąsiedztwo innej strefy niż wejście. Oba pola tworzą jedne drzwi. Pozostałe przejścia do celu są niedostępne dla gracza w tym wariancie. Przy braku gniazda, np. na Targowisku, zwracamy NO_DOOR. Nie zmieniamy oryginalnej geometrii ani bazowych harmonogramów NPC.
- W tym scenariuszu zwiad po 720 minutach jednocześnie ujawnia dodatkową bramę, drzwi i miejsce pobrania klucza. Korzystają z jednego terminu ważności. Wiedzę sprawdzamy przy planowaniu i podczas A08. Raport i oznaczenia są widoczne wyłącznie w trybie autora.
- [Klucz](../../game/sim/maps/door.gd) dla wersji zamka 1 czeka przy głównej interakcji jawnej bramy. Pomijamy w miarę możliwości ślepą sień bezpośrednio przy celu. Pobranie i zwrot trwają po 1 s. Domyślny kontrolny termin zwrotu to 1200 s od wejścia, włącznie z zakończeniem zwrotu. A08 przy drzwiach trwa 30 s, emituje hałas 200/1000 i nie zużywa narzędzia.
- Otwarcie siłowe trwa 60 s i emituje hałas 700/1000. Parametr uses oznacza liczbę dostępnych użyć zgodnego narzędzia. Zużywamy jedno przy rozpoczęciu. Po otwarciu pozostaje ślad, więc wymóg dyskrecji wyklucza tę metodę. Brak sprzętu i niezgodność klucza mają oddzielne przyczyny odmowy. Powrót przez te same drzwi nie powtarza A08.
- Dla każdej znanej bramy sprawdzamy kolejno klucz i siłę. Uruchamiamy 32 próby dla maksymalnie pięciu wykonalnych par bramy i metody. Szóstą pomijamy z kodem SEARCH_LIMIT. Raport rozróżnia pominięcie, odrzucenie przed wykonaniem oraz brak sukcesów lub zapasu. Każda para osobno wymaga 23/32 sukcesów i zapasu LL-029. Nie łączymy wyników zwykłej mapy z wariantem A08.

## Sprawdzenie i ograniczenia

W Godocie 4.6 otwórz **LL M1 → Generator map**. Wybierz Tawernę K1, ziarno 41, dzień 1 i wariant A08. Złoty okrąg oznacza klucz, pomarańczowe pola oznaczają drzwi. Porównaj liczbę podejść po włączeniu dyskrecji i po odebraniu narzędzia. Wróć do zwykłej mapy i porównaj skrót. [Testy wariantów](../../game/tests/gut/test_map_access.gd) wypisują wyniki LL041 A08, a [testy wykonania](../../game/tests/gut/test_door_methods.gd) obejmują m.in. zużycie, termin zwrotu i próbę pominięcia otwarcia.

Nie pobieramy sprzętu z profilu. Hałas jest wynikiem próby, reakcja straży pozostaje do wdrożenia. Model nie symuluje jeszcze pełnej talii, metody precyzyjnej ani oceny trudności LL-068. Generator pozostaje poza eksportem Androida. Bank ziaren i grywalna tablica są odrębnymi etapami.

## Korekta po przeglądzie #146

- Zdarzenie otwarcia wymaga przejścia z bieżącego pola na kolejne pole planu przez wskazane drzwi. Błąd współrzędnych przerywa próbę przed hałasem i zużyciem sprzętu.
- Pobranie klucza, A08 i zwrot wymagają wiedzy od chwili pozyskania do końca czynności, również przy jawnej bramie. Koniec ważności jest wyłączny. Zapas uwzględnia ważność wiedzy podczas zwrotu niezależnie od terminu oddania klucza.
- Próby zapisują wariant. Połączenie zwykłej mapy i A08 unieważnia cały zestaw przy liczeniu progów.
- Po sprawdzeniu świata i wiedzy każda metoda samodzielnie ocenia trasę. Nawet przy oknie 1 s raport wymienia przyczyny odmowy dla każdej pary bramy i metody. [Testy regresji](../../game/tests/gut/test_access_regressions.gd).
