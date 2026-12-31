# ADR 0059 · Kosztowności na tablicy gracza

## Kontekst

W części 28 [LL-041](https://github.com/shivetay/ll/issues/41) zlecenie dotyczy wyniesienia kosztowności o wartości co najmniej 50 × K. [Trzecia pozycja](0058-odzyskanie-wlasnosci.md) nadal służy odzyskaniu własności. Czwarta pozycja jest wyzwaniem i znika przy rozgłosie od 75.

## Decyzja

Nowe wyzwanie dostaje typ `valuables`. Wszystkie 12 rodzin korzysta z jednego [katalogu](../../game/data/contract_items.gd). Na K1 zachowujemy preferencję Targowiska dla trzeciej oferty. Na wyższych K Targowisko może też trafić na czwartą pozycję.

| Przedmiot | Wartość w złocie | Masa |
| --- | ---: | ---: |
| Pierścień | 30 × K | 3 |
| Monety | 20 × K | 3 |
| Łańcuch | 25 × K | 4 |
| Puchar | 35 × K | 5 |
| Sygnet klienta | 70 × K | 1 |

Sygnet jest zastrzeżony. Nie wolno go zabrać ani doliczyć do wartości. Te liczby są początkowym ustawieniem do strojenia w LL-068.

[Automat](../../game/sim/maps/valuables.gd) wybiera najlżejszy dopuszczalny zestaw, przy remisie pierwszy według numeru zestawu. Sprawdza osiągalność już przy bazowym udźwigu 10. W planie uwzględniamy premie postaci, zaokrąglając w dół do pełnej jednostki. Przy podnoszeniu kosztowności klucz zajmuje 1 jednostkę, narzędzie do wyważenia 2. Zużyta wcześniej przynęta nie obciąża torby. Gracz może zmienić skład lub wrócić do automatu niezależnie od bramy i przystanku.

W tej wersji przedmioty są w jednym miejscu I0. Zabranie całego zestawu jest pojedynczą akcją. Rozłożenie przedmiotów po komnatach wymagałoby planowania przejść między wieloma celami. Zestaw ma własny identyfikator zależny od umowy i składu. Próba, wykonanie i rozliczenie sprawdzają ten sam wybór, wartość i wyniesienie. Zebranie daje 60% postępu, zwrot klucza 10%, wyjście 30% lub 40% bez klucza. Tylko sukces daje nagrodę w wysokości 80% bazowego złota, 100% XP i 100% reputacji z dotychczasowymi modyfikatorami. Łup trafia do klienta. Nadwyżka nie podnosi nagrody.

## Zapis i sprawdzenie

Profil pozostaje w wersji 2. Schemat ofert 6 przechowuje wybór poza podpisaną ofertą. Brak ręcznego wyboru oznacza automat. Zapis wyboru jest atomowy, zamknięcie umowy usuwa go z aktywnego planu. W schematach do 5 kosztowności nie występują. Dawna czwarta karta pozostaje kradzieżą do wymiany. Dostęp nadal wymaga szkolenia LL-053.

[Testy profilu](../../game/tests/gut/test_player_board_valuables.gd) obejmują awarię, podmianę dowodu, wznowienie, ukrytą kartę, udźwig i wcześniejszy schemat. [Testy generatora i symulacji](../../game/tests/gut/test_player_board_valuables_world.gd) obejmują dobór, próby i przerwanie przed wyjściem. [Interfejs](../../game/tests/gut/test_player_board_item_ui.gd) jest sprawdzany po polsku i angielsku.
