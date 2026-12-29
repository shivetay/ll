# ADR 0037 · Dwa wyniki próby A08

## Kontekst

W [LL-041](https://github.com/shivetay/ll/issues/41) mapa ma dawać wybór metod. Gracz bez narzędzia może na tej samej mapie mieć dobrą drogę z kluczem. Wymaganie od niego pełnego zestawu wykluczyłoby nawet darmowe zlecenie w Tawernie K1. Obniżenie progu dla samej mapy pozwoliłoby przyjąć układ bez wymaganej różnorodności.

## Decyzja

[Porównanie](../../game/sim/maps/map_profiles.gd) uruchamia dwie niezależne oceny [wariantu z drzwiami](0036-metody-a08.md). Wynik łączny wymaga obu zaliczeń. Obie oceny dotyczą jednej wizyty po przedmiot. Targowisko bez drzwi zwraca NO_DOOR w obu ocenach.

- Mapa zachowuje pełny próg K i dotychczasową próbę z jednym użyciem narzędzia po zwiadzie od świtu.
- Gracz potrzebuje jednego podejścia. Każde podejście w obu ocenach musi osiągnąć przynajmniej 23/32 sukcesów i wymagany zapas K. Mieszany zestaw nie daje zaliczenia.
- Górną granicę wyznacza niższy z limitów L+3 i utrzymanej rangi gildii. Test dotyczy dostępności pojedynczego wyzwania. Dobór K na konkretną pozycję przyszłej tablicy pozostaje oddzielny.
- Migawka korzysta z poziomu, salda, zapisanej rangi, minuty świata, zmęczenia i wybranego narzędzia warsztatowego. Narzędzie od 10 punktów stanu pozwala na próbę siłową. Raport pokazuje stan po jednym użyciu według LL-035. Zapasowy sprzęt w skrzyni pozostaje w skrzyni. Sprawdzenie nie pobiera złota ani nie zmienia stanu narzędzia.
- Można przekazać potwierdzenie konkretnej bramy z czasem uzyskania i ważnością 1440 minut. Sprawdzamy jego zgodność z mapą. Bez użytecznego dowodu możemy wykonać od bieżącej minuty darmowy zwiad za 720 minut i 6 zmęczenia. Po zmianie dnia obowiązuje obsada z dnia wejścia. Wizyta kosztuje 1440 minut. Koniec dokładnie w terminie jest dozwolony.
- Zmęczenie przy wejściu modyfikuje czas fizycznej karty A08 według LL-007 w planie i wykonaniu. Krok modelu dróg nadal trwa 2 s. Wariant nie wymaga premii pochodzenia, zakupów ani eliksirów.

## Sprawdzenie i konsekwencje

W Godocie otwórz **LL M1 → Generator map → A08 · Porównaj profile**. Przy Tawernie K1, ziarnie 41 i dniu 1 ustaw stan narzędzia kolejno na 0 i 10. Porównaj metody oraz przewidywany stan po użyciu. Zmniejsz pozostały czas do 1440 minut i przełącz darmowy zwiad na świeży dowód. W trybie wiedzy gracza pola autora i wyniki znikają.

Edytor tworzy przykład z zerowym saldem. Nie otwiera plików gracza. [Testy profili](../../game/tests/gut/test_map_profiles.gd), [wiedzy i czasu](../../game/tests/gut/test_map_profile_time.gd) oraz [panelu](../../game/tests/gut/test_profile_preview.gd) korzystają z tej samej logiki. Raport pozostaje poza eksportem Androida. Nie potwierdza jeszcze balansu, reakcji straży ani pełnej wykonalności innych typów zleceń. Tablica, bank LL-042 i zapis kontraktu nie są tu podłączone.

## Korekta po przeglądzie #147

- Ponowna ocena przypisuje planowi kontekst bieżącej wizyty i usuwa wcześniejszą prognozę trwałości. Zestaw musi dotyczyć tej samej mapy, chwili wejścia, wiedzy i warunków próby. Kontekst osobisty uwzględnia też migawkę parametrów gracza, wyposażone narzędzie, termin i wybór zwiadu.
- Zapisana ranga musi być zgodna z reputacją według reguły utrzymania rangi. Formularz autora podstawia próg zdobycia wybranej rangi.
- Każda próba zaczyna z takim samym stanem narzędzia. Zużycie zależy od faktycznego rozpoczęcia otwarcia. Raport pokazuje skrajne wartości, jeśli próby dały różne wyniki.
