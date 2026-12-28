# ADR 0042 · Odświeżanie tablicy w pamięci

## Kontekst

W części 11 [LL-041](https://github.com/shivetay/ll/issues/41) sprawdzamy [skład tablicy](0040-sklad-tablicy.md) i [wycenę](0041-wycena-ofert.md) po pobraniu opłaty. Zaufanie Maurycego jest parametrem próby. Nadal generujemy kradzież przedmiotu w 12 rodzinach.

## Decyzja

[Sesja](../../game/solver/board_session.gd) obejmuje jeden profil i kolejne publikacje. Ręczna zmiana kosztuje 20 × poziom, najwyżej trzy razy w dobie gry. Zegar świata liczy minuty od świtu, więc 1439 to 04:59, a 1440 to 05:00 następnego dnia. Przy zaufaniu 100 pierwsza zmiana w dobie jest darmowa i wykorzystuje jedno z trzech użyć.

Przy zaufaniu co najmniej 80 można zachować jedną dodatkową kartę. Ręczne odświeżenie zawsze zachowuje Burzową noc. Rezerwujemy rodziny przed losowaniem pozostałych pozycji. Karta zostaje na swoim miejscu z pierwotnym ziarnem, K i numerem próby. Sprawdzamy podpis układu i jeszcze raz wykonujemy próby dla aktualnego dnia, dostępnego sprzętu, terminu i portfela po odjęciu kosztu. Termin jest względny, ponieważ umowa nie została jeszcze przyjęta.

Zamknięcie umowy uruchamia bezpłatną wymianę całości raz dla danego identyfikatora. Nie zużywa ręcznej zmiany. W edytorze symulujemy to zdarzenie bez rozliczania umowy. Zdarzenie po odmowie można ponowić.

## Rozważane opcje

Pobranie opłaty z góry wymagałoby zwrotu przy każdej odmowie i przy anulowaniu. Zachowanie samej rodziny pozwoliłoby zmienić układ. Dlatego przeliczamy kandydatów na kopii stanu i publikujemy dopiero kompletny wynik. Gdy ponowna walidacja zachowanej karty zawiedzie, anulujemy całą operację. Nie zamieniamy jej po cichu.

## Konsekwencje

Warunkiem zmiany jest zgodność numeru generacji. Podczas pracy sesja odrzuca kolejne żądania. Anulowanie lub błąd pozostawia poprzednią publikację. Sesja przechowuje dziesięć ostatnich zestawów podpisów z czasem, numerem generacji, rodzajem operacji i opłatą. Identyfikatory zamknięć są niezależne od tej historii. Historia służy do kontroli, dobór według historii tytułów i celów wymaga katalogu ofert.

Parametry profilu i ziarna ustawiamy przed próbą. Ich edycja rozpoczyna nową symulację. Zamknięcie edytora kończy sesję. Trwały zapis, integracja z rzeczywistym zamknięciem umowy, bank LL-042 i ekran Androida pozostają poza tym etapem.

## Kontrola

W Godocie otwórz **LL M1 → Generator map → Tablica zleceń**. Ustaw L2, 80 złota, pięć porażek i sprawdź tablicę. Przy zaufaniu 80 zachowaj drugą kartę, odśwież i porównaj dwa pierwsze układy. Zostanie 40 złota. Ustaw zaufanie 100, wybierz następny świt i odśwież za zero. Sprawdź użycie 1/3 i bezpłatną symulację zamknięcia. [Testy sesji](../../game/tests/gut/test_board_refresh.gd) i [panelu](../../game/tests/gut/test_refresh_preview.gd) obejmują również ukrycie panelu i odmowę na końcu kalendarza.
