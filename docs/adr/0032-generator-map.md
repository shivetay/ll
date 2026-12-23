# ADR 0032 · Układy lokacji z ziarna

## Kontekst

Pierwsza część [LL-041](https://github.com/shivetay/ll/issues/41) służy do sprawdzania geometrii przed połączeniem generatora z tablicą ofert. [Katalog projektowy](../solo/Lockpick-Lords-prefaby.md) opisuje 48 modułów, każdy w dwóch wariantach. [Projekt map](../solo/Lockpick-Lords-generator-map.md) rozdziela dostępność na kaflach od skuteczności planu w symulacji.

## Decyzja

- Model w [sim/maps](../../game/sim/maps/generator.gd) korzysta z osobnych strumieni PCG32 dla grafu, prefabów, celu i wejścia odkrywanego podczas zwiadu. Klucz zawiera wersję rooms-1, rodzinę, K, ziarno i numer podejścia 0–7. Edytor pokazuje podejście 0. Skrót obejmuje wynik układu, warianty, obroty, kafle, główne stanowiska i wybór celu oraz wejścia. Język interfejsu nie uczestniczy w obliczeniach.
- Zamiast przenosić uproszczone losowanie z makiety HTML, budujemy najpierw graf rodziny. Tawerna ma salę między dwiema izbami, Warsztat dwie pracownie ze wspólnym składem, Dom kupca obieg wokół podwórza. Dla każdej strefy wybieramy zgodną maskę i obrót. K określa skalę, bez certyfikatu trudności. Tawerna i Warsztat obsługują K1–10, Dom kupca K1–22.
- Każdy moduł ma 12 × 12 kafli. Maska domyka nieużywane gniazda. Walidator porównuje pary przejść, kolizje i dojścia przy zajętych stanowiskach. Od widocznego wejścia do strefy celu prowadzą dwie trasy. Mogą dzielić fragmenty, ale druga omija przynajmniej jedno połączenie pierwszej. Cel zajmuje główne stanowisko jednej z najgłębszych zgodnych stref.
- Katalog geometrii pochodzi z [danych projektowych](../solo/Lockpick-Lords-prefaby.json). Po zmianie uruchom `python3 scripts/ci/map_catalog.py --write`. CI sprawdza zgodność. Wszystkie 48 modułów można złożyć w testach. Trzy rodziny używają tylko pasującej części katalogu. Schody i inne moduły wymagające dodatkowych mechanik pozostają poza tymi układami.

## Podgląd w Godocie 4.6

Otwórz **LL M1 → Generator map**. Wybierz rodzinę, K i ziarno. Dla ziarna 41 i K1 każda rodzina ma dziewięć stref i trzy wejścia. Przełącz trasę najkrótszą i alternatywną, następnie zmień ziarno i wróć do 41. Porównaj skrót i położenie celu. **Wróć do M1** zachowuje formularz edytora. Podgląd autora pokazuje także wejście ukryte przed graczem.

## Konsekwencje

Generator i dane robocze pozostają poza APK i AAB. Nie zmieniamy profili, ofert, ręcznych map ani zasad M1. Obsada, źródła wiedzy, czas zwrotu kluczy, bank zatwierdzonych ziaren, pełne testy bota i włączenie do gry pozostają w #41. [Testy katalogu](../../game/tests/gut/test_map_catalog.gd), [układów](../../game/tests/gut/test_map_layout.gd) i [podglądu](../../game/tests/gut/test_map_preview.gd) działają niezależnie.

## Korekta po przeglądzie PR #142 · rooms-2

Wersja rooms-2 zastępuje rooms-1 w podglądzie autora. Ten sam numer ziarna może dać inny układ niż we wcześniejszej wersji PR. Zmiana nie dotyczy zapisów M0 i M1.

- Dobór funkcji pomieszczeń sprawdza wymagane sąsiedztwo przez otwarte przejścia. Przy konflikcie generator cofa wybór i sprawdza kolejnego kandydata z wcześniej ustalonej listy. W Warsztacie zachowuje miejsce z dwoma przejściami dla izby wagi.
- Po przypisaniu funkcji generator porównuje odległość od najbliższego wejścia dla wszystkich pomieszczeń odpowiedniego typu, także stałych. Losowanie rozstrzyga remis.
- Walidacja zaczyna się od struktury i typów. Sprawdza też sąsiedztwo, głębokość celu, wersję, numer próby oraz liczbę stref i wejść dla rodziny i K. Skrót uwzględnia teraz ziarno i numer próby. Kolejność współrzędnych jest stała, najpierw według X, następnie Y. Zmiana kolejności wpisów słownika ani listy wejść nie zmienia oceny mapy.
- [Regresje](../../game/tests/gut/test_map_regressions.gd) obejmują m.in. brak pól interakcji, zamianę sąsiadów izby wagi, pominięcie stałej kuchni, duplikat wejścia i podmianę K lub skrótu.
