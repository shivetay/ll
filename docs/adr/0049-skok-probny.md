# ADR 0049 · Pojedynczy skok próbny w Debug

## Decyzja

W części 18 [LL-041](https://github.com/shivetay/ll/issues/41) do [prognozy](0048-proba-stref.md) dodajemy **Wykonaj skok próbny**. Przycisk wymaga gotowego szkicu po zwiadzie i wyznaczonej trasy. Próg 23/32 nadal określa ocenę prognozy. Słaby wynik sam w sobie nie blokuje próby. Brak trasy blokuje ją przed wejściem.

[Generator](../../game/solver/trial_reports.gd) uruchamia symulację tej samej trasy i obsady z osobnym ziarnem zależnym od oferty, wejścia, metody i czasu startu. Odrzuca kolizję z dowolnym ziarnem prognozy. Dziennik włącza wyłącznie dla dodatkowego wykonania. Symulator odnotowuje chwile rozpoczęcia i zakończenia ukończonych czynności. Stan sprzętu pochodzi z wyniku wykonania, ponieważ akcja przerwana w trakcie może zużyć wabik lub narzędzie.

Do Debug trafia identyfikator planu, uporządkowana lista jawnych czynności z czasem od wejścia, wynik i informacja o zużyciu. Przerwy obejmują ruch i oczekiwanie. Przy cichym podejściu dojście do przedmiotu tworzy osobny krok. Ostatni krok obejmuje drogę powrotną albo czas do przerwania. Rozkład NPC, ziarna, geometria i trasy pozostają w generatorze.

[Ekran](../../game/debug_board/zone_playback.gd) odkrywa kolejne kroki na żądanie. Po ostatnim pokazuje skutki i pozwala powtórzyć ten sam przebieg. Wstecz prowadzi do prognozy, a powrót do szkicu zachowuje wybory. Odtwarzanie nie podpisuje umowy, nie uruchamia licznika, nie przyznaje nagród i nie zmienia profilu. Release wyklucza cały katalog podglądu.

## Kontrola na telefonie

1. W Debug otwórz **Kryjówka → Tablica próbna → Magazyn**. Po zwiadzie wybierz A1, klucz i **Sprawdź plan → Wykonaj skok próbny**.
2. Przejdź sześć kroków. W pierwszym zestawie zwrot klucza kończy się po 4 min 1 s, wyjście po 4 min 21 s. Powtórz skok i porównaj czasy.
3. Wróć do szkicu. Przy E2 sprawdź blokadę wykonania. Zmień na A1, dodaj narzędzie i wybierz wyważenie. Podsumowanie powinno wykazać jedno użycie.
4. Na Targowisku porównaj ciche podejście z odwróceniem uwagi po dodaniu wabika. Sprawdź Wstecz, saldo, czas i wyposażenie po powrocie do kryjówki.

[Testy wykonania](../../game/tests/gut/test_trial_execution.gd) sprawdzają także przerwanie przy zwrocie klucza i po zużyciu wabika. [Testy ekranu](../../game/tests/gut/test_trial_playback.gd) obejmują PL/EN, dotyk, powrót, skutki porażki i niezmieniony profil.

## Korekta po review #159

Generator porównuje zapas właściwego zasobu przed akcją i po niej. Dla przerwania w trakcie czynności zapisuje też sekundę jej rozpoczęcia. Dzięki temu raport rozróżnia koniec czasu podczas dojścia i po zużyciu zasobu. Jeśli ciche podejście zakończyło się przed przerwanym zabraniem, pozostaje w historii.

Przy odczycie sprawdzamy kolejność, czas czynności, granicę 1200 s zwrotu klucza, działanie wabika i zgodność powodu przerwania z etapem. Czasy dotyczą obecnych przykładów bez spowolnienia zmęczeniem. Podgląd i symulator współdzielą [parametry czasu](../../game/sim/time/zone_timing.gd). Przycisk działa wyłącznie w instancji ekranu, na której powstał. Dotyczy to także ponownego odtworzenia tego samego planu.
