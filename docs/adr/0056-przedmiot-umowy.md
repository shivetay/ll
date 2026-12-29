# ADR 0056 · Konkretny przedmiot umowy

## Kontekst

W części 25 [LL-041](https://github.com/shivetay/ll/issues/41) zleceniodawca wymaga konkretnego egzemplarza. Dwie oferty z tej samej rodziny mogą wskazywać przedmioty takiego samego rodzaju. Samo dotarcie do strefy celu lub podniesienie łupu przed przerwaniem skoku nie wystarcza do wypłaty.

## Decyzja

- [Katalog](../../game/data/contract_items.gd) przypisuje rodzaj przedmiotu każdej z 12 rodzin. [Identyfikator](../../game/sim/maps/contract_item.gd) zależy od ziarna tablicy, generacji zachowanej karty, jej roli, rodziny, ziarna zadania i podpisu mapy. Losowanie przy podpisie zmieniałoby egzemplarz pokazany na tablicy. Gracz widzi nazwę i sześć znaków kodu, a rozliczenie porównuje cały identyfikator.
- Przy podpisie przypisujemy łup do stanowiska I0 w strefie celu. Sprawdzamy położenie i rodzaj stanowiska. Łup jest osobnym przedmiotem, dzięki czemu NPC może dalej używać wyposażenia. [Plan ręczny i automatyczny](0055-plan-gracza.md) prowadzą do tego samego egzemplarza.
- Próba i wykonanie sprawdzają tożsamość przy podniesieniu i wyniesieniu. [Rozliczenie](../../game/meta/offer_settlement.gd) wymaga zgodności z podpisaną umową i prawidłowym przebiegiem zakończonym wyjściem. Raport odróżnia pozostawienie przedmiotu, utratę po podniesieniu i dostarczenie.
- Profil zachowuje format v2. Przy najbliższym zapisie tablicy gracza manifest otrzymuje `offer_schema = 4`. Starszy czytnik odmawia otwarcia. [Odczyt](../../game/core/offline/store.gd) sprawdza poprzedni zapis przed migracją. Odtwarzamy cel z karty i zapisanej mapy, a wynik w czasie odliczania z już sprawdzonych kroków. Zachowujemy szkic i czas, bez ponownego losowania lub wypłaty. Zamknięte raporty historyczne pozostają bez dopisywania egzemplarza.
- Ziarno tablicy gracza musi zgadzać się z identyfikatorem właściciela. Kontekst prób obejmuje egzemplarz, więc wyniki dla dwóch różnych celów nie sumują się do progu K. Niepoprawny cel kończy planowanie kodem `MISSING_TARGET`.
- W wersji 4 identyfikator wykonania łączy dotychczasowy klucz symulacji z identyfikatorem egzemplarza. Zachowujemy ziarno symulacji. Dla wcześniejszych tablic (w tym wersji 3 z przedmiotami) najpierw sprawdzamy dawny identyfikator i sumę oczekującego raportu, a potem aktualizujemy identyfikator i sumę w pamięci. Przed wypłatą ponownie sprawdzamy tablicę, zamrożony świat i oczekujący wynik.
- Blokada do LL-053 pozostaje aktywna. Tylko testy ustawiają ukończenie szkolenia.

## Kontrole

[Testy świata](../../game/tests/gut/test_player_board_item_world.gd) sprawdzają stanowisko i przebieg skoku. [Testy umowy](../../game/tests/gut/test_player_board_item.gd) obejmują podmianę przedmiotu i rozliczenie. Osobne zestawy sprawdzają [migrację](../../game/tests/gut/test_player_board_item_migration.gd) oraz [interfejs](../../game/tests/gut/test_player_board_item_ui.gd).
