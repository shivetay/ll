# ADR 0053 · Podpis i porzucenie umowy gracza

## Kontekst

W części 22 [LL-041](https://github.com/shivetay/ll/issues/41) gracz po szkoleniu może przyjąć jedną kradzież ze [stołu](0052-tablica-gracza.md). Do LL-053 dostęp sprawdzamy na profilach testowych. Skok i wypłata pozostają w części 23. Gracz musi móc zwolnić miejsce na inną umowę także przed wdrożeniem skoku.

## Decyzja

- **Stół → Podpisz → Tak, podpisuję**. Przed potwierdzeniem pokazujemy termin, skutki porzucenia i informację o niedostępnym skoku. Potwierdzenie zajmuje inne miejsce niż przycisk otwierający pytanie. Aktywna umowa wyklucza drugą umowę główną, K4 i rzeczywisty skok M1.
- [Podpis](../../game/core/offline/player_contract.gd) wymaga aktualnej rewizji, właściwego slotu i tej samej wyceny. Odtwarzamy jeden układ z ziarna, wersji, rodziny, K i numeru próby. Sprawdzamy podpis układu i plan dla wybranej metody, faktycznego sprzętu, zmęczenia i dnia wizyty. Obowiązuje próg dla jednego planu gracza w 32 próbach. Pełny próg mapy nadal sprawdza CI. Odmowa pozostawia tablicę i ochronę bez zmian.
- W jednej rewizji v2 zapisujemy kartę, etap, świat z obsadą, mapą i faktem o bramie, termin 48 godzin oraz zwiększony licznik przyjęć. Wejście przypada po 12 godzinach zwiadu. Sam podpis nie przesuwa zegara. Pierwsze trzy przyjęcia są chronione. [Odczyt](../../game/core/offline/board_record.gd) wiąże świat z kartą i dniem wejścia. Po restarcie Stół otwiera tę samą umowę, bez ponownego generowania świata. Interfejs nie pokazuje tajnych danych.
- **Porzuć → Tak, porzucam**. Koszt reputacji uwzględnia K oraz ochronę z chwili podpisu i bieżące saldo. Burzowa noc pozostaje bez kary. Jak przy rezygnacji przed wizytą w K4, seria porażek pozostaje bez zmian. Nie zwracamy wykorzystanej ochrony. Księga, zamknięcie i nowa generacja tablicy zapisują się razem. Nie pobieramy złota i nie zużywamy dziennego odświeżenia. Po ostatnim możliwym starcie pozostaje zamknięcie bez nowych ofert.
- Po utracie odpowiedzi sprawdzamy zapisaną operację na dysku. Zmiana katalogu nie zmienia aktywnej umowy. Przy jej zamknięciu nowe oferty korzystają już z aktualnego katalogu.

## Alternatywy i konsekwencje

Przechowywanie wyłącznie ziarna wymagałoby odtworzenia dawnych wersji generatora po aktualizacji. Zapis całego świata zajmuje więcej miejsca, ale zachowuje obsadę i układ. Android zawiera wspólną symulację pojedynczej mapy, reguły progów i dwa pliki danych. Lista dozwolonych zasobów jest kontrolowana w [weryfikatorze Androida](../../scripts/android/bundle.py). Wyszukiwanie ofert, testy i narzędzia autora pozostają poza paczką.

## Kontrola

[Testy logiki i awarii](../../game/tests/gut/test_player_board_contract.gd) obejmują zmianę katalogu, obcą mapę, koniec kalendarza, przerwanie publikacji oraz cztery kolejne podpisy. [Testy interfejsu](../../game/tests/gut/test_player_board_sign_ui.gd) sprawdzają PL/EN, restart, blokadę przed szkoleniem, utratę odpowiedzi i stare przyciski. W obu wariantach eksportu należy sprawdzić obecność danych map także po zastosowaniu filtra wtyczki edytora.

## Korekta po review #163

- Od minuty terminu włącznie zapis przesunięcia czasu zamyka umowę gracza jako `expired`. Rozliczenie, zwolnienie miejsca i bezpłatna wymiana ofert należą do tej samej rewizji. Ochrona z podpisu zmniejsza karę. Upływ terminu przed wizytą zachowuje serię porażek. Przy otwarciu starszego profilu zaległa umowa jest rozliczana raz. [Testy terminu i awarii](../../game/tests/gut/test_player_board_expiry.gd).
- Przy odczycie sprawdzamy strukturę zapisanej mapy oraz jej ziarno. Na tej mapie wyliczamy oczekiwane obiekty, obsadę dnia wizyty, dane klienta i fakt o bramie do porównania z zapisem. Zmiana reguł obsady lub danych map będzie wymagała zachowania zgodnego walidatora albo migracji.
- Zapis postępu i ukończenie treningu odświeżają otwartą tablicę i anulują poprzednie potwierdzenie. Komunikat blokady M1 rozróżnia umowę z tablicy i Sygnaturę cechu. [Testy interfejsu PL/EN](../../game/tests/gut/test_player_board_resume_ui.gd).
