# ADR 0023 · Biblioteka miejska i Poufne sprawy

## Kontekst

Pierwsza część [LL-037](https://github.com/shivetay/ll/issues/37) uzupełnia [mapę Ravengradu](0021-ravengrad.md). Sformułowanie „od początku” oznacza pierwsze wejście do miasta po szkoleniu. W APK do LL-053 nadal obowiązuje blokada miasta. Warianty M1 noszą nazwy Zamek i Dziedziniec.

## Decyzja

- Biblioteka ma próg 0. Helena i Samuel są obecni od 08 do 17. Zastępca obsługuje zwykły katalog poza dyżurem. Kronika i odpisy dwóch podstawowych receptur są bezpłatne. Koszt wytworzenia odczytujemy z danych warsztatu. Historia miejsca kosztuje 15 złota raz na wariant. Kaucja za jeden tom wynosi 100 złota na 2880 minut. Zwrot przed terminem oddaje kaucję raz. Spóźnienie zamyka lekturę.
- Plan Samuela korzysta z istniejącego zakupu MAP w Rozpoznaniu. Źródłem sektorów jest archiwum. Płaci sakiewka bieżącego M1 tylko za brakujące wpisy. Okres ważności określa termin M1, niezależny od czasu miasta. Z [Echa](0022-echa.md) można czytać katalog danego miejsca. Ten skrót nie pozwala obciążać bieżącego M1.
- Poufne sprawy w łaźni „Pod Czerwoną Latarnią” od 100 reputacji. Klara i Hugo pracują od 17 do 02. Klara pobiera bazowo 20 złota za relację ważną 720 minut. Klucz źródła łączy rodzaj wpisu i miejsce. Po wygaśnięciu wpis pozostaje w historii. Nie zmienia wiedzy planera. Przy H ≥ 50 mnożnik ×2 stosujemy raz po rabacie.
- Hugo proponuje bezpłatną, opcjonalną umowę o odzyskanie księgi w wybranym wariancie. Przyjęcie wymaga potwierdzenia, nie uruchamia M1. Przez 48 godzin odpis i tablica pozostają dostępne również po spadku reputacji. Do czasu LL-038 wizyta jest rozliczana według miejsca i czasu powrotu. Pierwszy nowo rozliczony sukces z alarmem poniżej 2 przed terminem daje 20 złota raz i dostęp do archiwum. Alternatywny dostęp daje zaufanie Heleny 60. Po niepowodzeniu nowa oferta najwcześniej od kolejnego świtu.
- Profil przechowuje zakupy, odpis i kaucję. Stare zapisy bez katalogu są poprawne. Rozliczenie używa istniejącego potwierdzenia wizyty właściciela. Daty pokazują dyżury i ostrzegają o terminach kolidujących z dobą wizyty.

## Granice i alternatywy

Osobne płatne kopie planów powodowałyby powtórne obciążenia. Zachowujemy jeden notatnik M1 i dwa zegary. Wartości usług i premii są robocze do LL-068. Prywatna biblioteka, badania, tomy kolekcji i manuskrypty pozostają w drugim PR. Pełny generator nie jest częścią tej zmiany.

## Kontrola

[Reguły](../../game/tests/gut/test_library_rules.gd), [zapis i awarie](../../game/tests/gut/test_library_save.gd), [interfejs](../../game/tests/gut/test_library_ui.gd). Po LL-053 na telefonie sprawdzić w obu językach odczyt po powrocie z tła, zwrot kaucji, dostęp po utracie rangi, powrót z Ech i rozmiar elementów przy powiększonym tekście.
