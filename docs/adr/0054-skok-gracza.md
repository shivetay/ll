# ADR 0054 · Wykonanie kradzieży z tablicy gracza

## Kontekst

W części 23 [LL-041](https://github.com/shivetay/ll/issues/41) uruchamiamy skok po [podpisaniu umowy](0053-podpis-gracza.md). Gracz może wcześniej spędzić czas w mieście, zmienić narzędzie albo odpocząć. Dostęp nadal wymaga ukończonego szkolenia. Do LL-053 korzystamy z profili testowych.

## Decyzja

- **Kryjówka → Stół → Wykonaj skok → Tak, ruszam.** W chwili potwierdzenia muszą pozostać 12 godzin na zwiad i 24 godziny na wizytę. Przy umowie na 48 godzin oznacza to start do 720. minuty włącznie. Obowiązuje również granica końca dnia 9999.
- [Wspólna symulacja](../../game/core/offline/offer_run.gd) korzysta z zapisanej mapy i metody. W kopii wizyty przesuwamy czas potwierdzenia bramy na koniec faktycznego zwiadu. Przy zmianie dnia wejścia wyliczamy obsadę dla tego dnia. Sprawdzamy bieżący sprzęt i zmęczenie oraz pierwszy plan spełniający próg gracza w 32 próbach. Brak planu pozostawia umowę i zegar bez zmian. Wykonanie ma osobne ziarno.
- [Zapis v2](../../game/core/offline/player_contract.gd) przed licznikiem zawiera wynik, sumę kontrolną oraz czas prezentacji obliczony z długości planu. Do odsłonięcia nie można porzucić umowy ani uruchomić następnego skoku. Licznik działa jak w LL-024. Po utracie ciągłości zegara korzystamy z zapisanego wyniku. Starszy podpis bez pola `theft` jest gotowy do startu w ramach tego samego terminu.
- [Rozliczenie](../../game/meta/offer_settlement.gd) stosuje zasady [ADR 0051](0051-rozliczenie-techniczne.md). Sukces oddaje łup i wypłaca wartości z podpisanej karty. Przerwanie oznacza ucieczkę z uwzględnieniem ochrony. Brak potwierdzenia schwytania wyklucza grzywnę i konfiskatę. Czas, zmęczenie, zużycie sprzętu i posiłku, dostawy, bilans, raport, zamknięcie oraz bezpłatna wymiana ofert zapisują się razem. Przy końcu kalendarza pozostaje bilans bez nowych ofert.
- [Ostatni raport](../../game/ui/boot/offer_result.gd) pokazuje czasy kroków, wynik, zużycie oraz salda przed i po skoku. Jest dostępny na stole po powrocie do ofert. Sam odczyt niczego nie wypłaca.

## Alternatywy i konsekwencje

Warunek startu w minucie podpisu z profilu technicznego wykluczałby przygotowania. Ponowne losowanie całej mapy zmieniłoby treść umowy. Przesuwamy więc wyłącznie wizytę i ponownie sprawdzamy wykonalność. Ręczne planowanie pozostaje osobnym etapem. Android zawiera symulację pojedynczej wizyty, a narzędzia autora pozostają poza eksportem.

## Kontrole

[Testy logiki i zapisu](../../game/tests/gut/test_player_board_visit.gd) sprawdzają granicę startu, zmianę dnia, deterministyczne wykonanie, sprzęt, Burzową noc, uszkodzenia i przerwanie zapisu. [Testy interfejsu](../../game/tests/gut/test_player_board_visit_ui.gd) obejmują PL/EN, podwójny dotyk, wznowienie licznika, ponowienie rozliczenia i odczyt raportu.

## Korekta po review #164

- Przy odczycie sprawdzamy pola wyceny potrzebne do startu i rozliczenia. W starszej umowie z identycznymi kopiami karty liczbę czaszek można odtworzyć z K. Nie przeliczamy wypłaty według obecnego poziomu bohatera. Niespójne kopie nadal wymagają standardowego odzysku zapisu.
- Po potwierdzeniu wyniku gracz otrzymuje jeden krok budowy biblioteki za zakończony skok, także przy ucieczce. Przerwanie zapisu, ponowienie, odczyt raportu oraz podgląd techniczny nie dodają kroków.
- Manifest v2 oznacza nowe zapisy tablicy przez `offer_schema = 1`. Suma kontrolna obejmuje raport i bilans. Nowe rozliczenia mają również identyfikator umowy i sumę wpisu w dzienniku operacji. Po zamknięciu umowy zapis nie może zmienić ani usunąć rozliczenia. Starsze raporty dostają sumę przy migracji po odczycie części sprawdzonych względem manifestu. Brak historycznego potwierdzenia nie pozwala wstecznie wykryć wszystkich wcześniejszych modyfikacji.
- Licznik skoku z tablicy ma osobny komunikat PL/EN o oczekiwaniu na raport. Nawigacja pozostaje zablokowana do rozliczenia. [Kontrole wyceny, migracji i historii](../../game/tests/gut/test_player_board_receipt.gd).
