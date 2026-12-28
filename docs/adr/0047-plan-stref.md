# ADR 0047 · Planowanie na szkicu stref

## Kontekst

W części 16 [LL-041](https://github.com/shivetay/ll/issues/41) planujemy jedną wizytę po przedmiot na [szkicu rozpoznania](0046-rozpoznanie-probne.md). Widok pokazuje tylko znane punkty. Połączenie ich linią mogłoby sugerować, że istnieje przejście. Dlatego pokazujemy ponumerowane czynności pod szkicem. Znacznik celu i wybrana brama odpowiadają współrzędnym w planie.

## Decyzja

- [Planer](../../game/debug_board/zone_panel.gd) jest dostępny w Debug przez **Kryjówka → Tablica próbna → Rozpoznanie → Zaplanuj skok**. Wybierz bramę dotykiem. Wejście i wyjście korzystają z tej samej strefy. Zmiana bramy aktualizuje oba kroki.
- [Szkic](../../game/debug_board/zone_plan.gd) ma własny wybór metody i wyposażenia. W budynkach klucz wymaga pobrania, otwarcia i zwrotu. Wyważenie wymaga sprawnego narzędzia. Na Targowisku można podejść cicho lub odwrócić uwagę, jeśli jest wabik i potwierdzony blok pracy przecina 30-minutowe okno skoku. Samo przecięcie nie potwierdza, że gracz zdąży dotrzeć do stoiska.
- Wszystkie przykłady zaczynają z pustym wyposażeniem. Można włączyć próbne narzędzie albo wabik wyłącznie w szkicu. Odłożenie sprzętu usuwa zależną metodę. Nie ma zakupu, podpisu, rozliczenia ani zmiany w profilu.
- Szkic można zacząć z informacjami klienta. Do skompletowania wymagamy aktualnej wiedzy ze zwiadu, znanego wejścia, dostępnej metody i 24 godzin na wizytę. Koniec dokładnie w terminie jest dozwolony. Nie sprawdzamy ścieżki, czasu dojścia ani zwrotu klucza. Wykonanie i raport pozostają osobnym etapem.
- Każde źródło oferty ma oddzielny szkic w pamięci otwartej kryjówki. Powrót do niepustego szkicu przywraca etap rozpoznania. Bez szkicu wracamy do informacji klienta. Wyjście z kryjówki zamyka tę sesję.
- „Cofnij” przywraca do 32 zmian bieżącego etapu. „Wyczyść” usuwa decyzje, próbny sprzęt i historię danej oferty. Zmiana czasu kasuje historię i usuwa niedostępne wybory. O świcie trzeciego dnia brama jest jeszcze znana, ale na wizytę zostało 16 godzin. O 09:00 wygasa też wiedza o bramie.

## Sprawdzenie

1. W Magazynie przed zwiadem wybierz A1 i klucz. B3 powinno być niewidoczne. Wróć do rozpoznania i wykonaj zwiad.
2. Wybierz B3, dodaj próbne narzędzie i wyważenie. Cofnij zmianę metody i sprawdź powrót kroków pobrania i zwrotu klucza.
3. Na Targowisku po zwiadzie wybierz E2. Sprawdź odwrócenie uwagi bez wabika i po jego dodaniu. Wróć do Magazynu i sprawdź poprzedni wybór.
4. Przesuń czas do świtu, a potem do 09:00. Sprawdź komunikat o terminie i brak możliwości odzyskania B3 przez cofnięcie.

[Testy reguł](../../game/tests/gut/test_trial_zone_plan.gd) oraz [ekranu](../../game/tests/gut/test_trial_zone_screen.gd) obejmują 15 ofert, obie wersje językowe, powrót, brak zmian rewizji i stanu profilu oraz izolację ofert. Eksport Release wyklucza cały katalog podglądu.

## Korekta po review #157

Szkic zachowuje niezależną kopię oferty. Zmiana jej treści przy tym samym identyfikatorze unieważnia szkic i historię. Model sam ustala zakres wiedzy z danych swojej oferty. Przy ocenie czasu sprawdza aktualny etap i ważność informacji w planowanej minucie. Podanie późniejszej godziny nie zastępuje zwiadu, a wcześniejsza nie przywraca wygasłego wejścia.

Pola dotyku bram mają nadal 110 × 110 px. Jeśli punkt leży w kilku polach, wybieramy najbliższy środek. Przy remisie pierwszeństwo ma wcześniejsza kolumna, potem wcześniejszy wiersz. Testy klikają po obu stronach granicy i na jej środku dla Warsztatu K5 z ziarnem 13 oraz Tawerny K5 z ziarnem 12.
