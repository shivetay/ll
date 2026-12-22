# ADR 0028 · Przebrania, eliksiry i przynęta

## Kontekst

Druga część [LL-039](https://github.com/shivetay/ll/issues/39) rozszerza [scenariusz kluczy](0027-klucze.md) o [A19–A21](../solo/Lockpick-Lords-karty-akcji.md). [Zakres wydania 1.0](0002-zakres-solo.md) pozostaje przy A01–A14.

## Decyzja

- Jedna oś czasu obsługuje karty i kontrolę kluczy. Stan wizyty obejmuje aktywny strój, czasowe efekty, rozpoznanie przez konkretnego NPC i obiekty psów. Do kolejnej wizyty przechodzą w pamięci zapasy i blokady przypisane do lokacji. Format profilu jest bez zmian.
- A19 wymaga Przebiegłości III, a drugi przygotowany strój wymaga VI. Zmiana trwa 60 sekund. Weryfikujemy strój na obu końcach kroku. Po wygaśnięciu roli wygasa dostęp do stref, a karta wymagająca przebrania w tłumie traci warunek. Przy naruszeniu obowiązkowego „bez śladów” i czujności od 75 blokujemy noszony egzemplarz w danym miejscu na 4320 minut świata.
- Test rozmowy korzysta z [modelu garderoby](../solo/Lockpick-Lords-garderoba.md). Współczynnik NPC i premia stroju są w tysięcznych, a szansa rzutu w setnych procenta. Od H50 mnożnik rozpoznania wynosi 1,25. Scena przekazuje potwierdzenie tożsamości osobno od odmowy. Powtórzenie tej samej rozmowy zachowuje wynik. Potwierdzenie trafia do pamięci NPC i obowiązuje także po zmianie roli.
- A20 korzysta z trzech bazowych dawek z [laboratorium](../solo/Lockpick-Lords-laboratorium.md). Oddech smoka znosi kary F przez 600 s, Tonik Pewnej Ręki dodaje 15 pp do prób kieszonkowych przez 900 s, Skóra niedźwiedzia dodaje 1 udźwigu przez 900 s. Alchemia II wydłuża czas o 25%, V dopuszcza dwa różne efekty. Jawne odświeżenie zastępuje koniec efektu. Przyjmujemy po jednej jednostce masy na dawkę i przynętę oraz jeden slot na stos. Wygaśnięcie premii udźwigu zachowuje zawartość torby.
- A21 wykorzystuje psa z LL-020. Wymaga znanego, obecnego aktora i aktywnej interakcji. Po ukończeniu rozproszenie trwa 600 s. Dawka i przynęta schodzą po walidacji na starcie, także przy późniejszym przerwaniu.

## Rozważane warianty i skutki

Oddzielny zegar efektów wymagałby uzgadniania terminów z kontrolami kluczy. Wspólny zegar pozwala wskazać pierwszy niedozwolony tik i zachować parametry rozpoczętej akcji. W scenariuszach z dawkami źródłem premii jest A20. Starsze scenariusze kluczy zachowują parametr czasu działania używany w PR 1.

Poza tym PR pozostają ekrany, produkcja i jakość dawek, pełny katalog ubrań, rozliczenia LL-040 oraz dialogi A25–A26.

## Kontrola

[Przebrania](../../game/tests/gut/test_effect_disguise.gd), [eliksiry](../../game/tests/gut/test_effect_potion.gd) i [przynęta](../../game/tests/gut/test_effect_bait.gd) obejmują granice czasu, przerwania, ponowienia i izolację od publicznego planera.
