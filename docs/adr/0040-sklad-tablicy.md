# ADR 0040 · Skład tablicy zleceń

## Kontekst

W dziewiątej części [LL-041](https://github.com/shivetay/ll/issues/41) łączymy [wybór układu](0038-kandydat-a08.md) i [wariant otwarty](0039-targowisko-a04.md) w jeden podgląd autora. Przed wprowadzeniem trwałego zapisu i katalogu zleceń potrzebujemy sprawdzić, czy jednocześnie da się zapewnić łatwe zlecenie i odrębną ofertę na limicie rangi.

## Decyzja

[Generator board-1](../../game/solver/map_board.gd) pobiera ziarno profilu, numer generacji, parametr Gabinetu informatora II i wspólny bezwzględny termin w minutach. Zamraża dane profilu przed pierwszą próbą. Poziom K ogranicza do przedziału od 1 do limitu zapisanej rangi z [LL-033](0018-profil.md). Sprawdza zgodność rangi z reputacją, także przy utrzymaniu rangi poniżej progu awansu.

| Pozycja | K przed ograniczeniem | Warunek |
|---|---|---|
| Łatwa | L−2 | Jedna wizyta bez zakupów |
| Burzowa noc | L−3 | Zastępuje łatwą od trzeciej porażki |
| Zwykła | L | Gdy L przekracza limit, gwarantujemy drugą, odrębną ofertę na limicie bez zakupów |
| Alternatywa | L | Inna rodzina, w miarę możliwości inna metoda |
| Wyzwanie | L+2 lub L+3 | Równe szanse |
| Gildia | L do L+2 | Od Mistrza cienia |
| Informator | L do L+2 | Włączony parametr Gabinetu II |

Przy rozgłosie od 75 pozostają pierwsze trzy pozycje po uwzględnieniu pomocy i bonusów. Wszystkie próby obejmują jedną niepilną wizytę po przedmiot, z bezpłatnym zwiadem. Od czwartej porażki profil próbny dostaje wytrych szkoleniowy wyłącznie na wizytę pomocową. Od piątej Borys podaje kolejność działań z zaliczonej metody. Używamy [poziomu pomocy LL-040](0031-burzowa-noc.md). W symulacji map wybór wytrycha odblokowuje próbę siłową. Premia do rzutu i pogoda pozostają w wykonaniu M1.

### Dobór układów

- Zamiast niezależnych losowań z powtórzeniami wybieramy z posortowanej listy zgodnych, jeszcze niewykorzystanych rodzin. W obecnym katalogu wystarcza ich dla każdego poziomu i rangi. Pierwsze miejsce preferuje wnętrze, a trzecie Targowisko, o ile zakres K na to pozwala i nie zajęło go drugie miejsce. Powyżej K15 alternatywą jest inna lokacja z wariantem A08.
- Oddzielne strumienie PCG32 poziomu i rodziny korzystają z wersji składu i ziarna pozycji. Ziarna map zachowują zasady selektora. Dodatkowe pozycje nie zmieniają wcześniejszych.
- Każde wywołanie advance sprawdza najwyżej jeden układ. Każda pozycja zachowuje limit ośmiu prób, pełny próg mapy i jeden zaliczony plan gracza. Po wyczerpaniu prób zwracamy wymagania rezerwy LL-042 z rolą, gwarancją i poziomem pomocy. Lista ofert pozostaje pusta do czasu potwierdzenia całego zestawu.

## Kontrola i konsekwencje

W Godocie 4.6 otwórz **LL M1 → Generator map → Tablica zleceń**. Wybierz Mistrza cienia, Gabinet informatora II, rozgłos 74 i przycisk **Sprawdź tablicę**. Przejrzyj sześć map. Ustaw rozgłos 75 i serię pięciu porażek. Ponów sprawdzenie. Zostaną trzy oferty, pierwsza z zestawem szkoleniowym i wskazówką Borysa. Po zmianie pozostałego czasu na 1440 min brakuje czasu na zwiad i wizytę. Panel pokaże potrzebę rezerwy. Zmiana parametrów lub ukrycie panelu anuluje pracę. Wybór gotowej karty nie powtarza symulacji.

Testy obejmują [skład](../../game/tests/gut/test_board_composition.gd), [weryfikację wszystkich pozycji](../../game/tests/gut/test_board_selection.gd) i [panel PL/EN](../../game/tests/gut/test_board_preview.gd). Narzędzie pozostaje poza APK. Parametr generacji służy do sprawdzania kolejnych zestawów. Płatne odświeżanie z zachowaniem pomocy, zapis, przyjmowanie ofert, ochrona pierwszych umów, wyceny, pełne typy i interfejs gracza pozostają do kolejnych etapów.

## Kontrola po przeglądzie PR #150

Migawka zachowuje badania biblioteki potrzebne do walidacji rozpoczętego treningu mistrzowskiego. Przy odmowie generator przypisuje numer sprawdzanej pozycji również przed pierwszą próbą. Panel potrafi pokazać sam powód, gdy numeru brakuje. Bez mapy ukrywa zegar i usuwa czas poprzedniej wizyty.

Na każdej karcie autor widzi metodę z zaliczonego planu gracza. Na trzeciej pozycji preferujemy metodę inną od zalecanej na drugiej. Jeżeli dostępna jest tylko ta sama metoda, opis i podpowiedź wskazują zmianę miejsca oraz brak drugiej potwierdzonej metody. Nie zmieniamy K, ziaren, progów ani liczby prób.
