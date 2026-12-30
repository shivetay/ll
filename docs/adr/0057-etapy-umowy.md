# ADR 0057 · Etapy umowy kradzieży

## Kontekst

W części 26 [LL-041](https://github.com/shivetay/ll/issues/41) gracz ma znać warunki umowy przed podpisaniem i widzieć, który etap udało się wykonać. [Dowód wyniesienia](0056-przedmiot-umowy.md) nadal decyduje o dostarczeniu przedmiotu.

## Decyzja

[Graf jednej wizyty](../../game/sim/contract_stages.gd) wynika z metody zapisanej na karcie. Każdy etap ma identyfikator zdarzenia, numer wizyty, wagę i listę poprzedników. Wagi dotyczą postępu, a wypłata wymaga zgodnego wyniku i ukończenia całej umowy.

| Metoda | Zabranie | Zwrot klucza | Wyniesienie |
| --- | ---: | ---: | ---: |
| Klucz | 60% | 10% | 30% |
| Siłowo, po cichu, odwrócenie uwagi | 60% | pominięty | 40% |

- ALL wymaga wszystkich poprzedników. ANY łączy równoważne warianty o wspólnych wymaganiach i jednej wadze. Każdy wariant prowadzi wyłącznie do tego połączenia. Pierwszy ukończony wariant blokuje pozostałe. Dla obecnych kradzieży metoda jest ustalona przy podpisie. ANY sprawdzamy na grafie testowym.
- Walidacja odrzuca m.in. cykle, nieznanych poprzedników, powtórzone identyfikatory i sumę inną niż 100% po jednokrotnym policzeniu każdej grupy. Zdarzenie przed spełnieniem zależności nie zalicza etapu. STOP kończy naliczanie.
- [Próby](../../game/sim/maps/trials.gd) sprawdzają egzemplarz, zwrot klucza A08 najpóźniej w sekundzie 1200 oraz wyjście z łupem. Próg 23 z 32 i wymagany zapas czasu pozostają bez zmian. [Wykonanie](../../game/sim/maps/single_visit.gd) sprawdza te same dowody.
- [Rozliczenie](../../game/meta/offer_settlement.gd) wylicza wynik ze sprawdzonego śladu przed zmianą sald. Przerwanie po zwrocie daje 70% i brak nagrody. W karcie i planerze widać wagi, w raporcie uzyskane punkty oraz sumę. Blokada do LL-053 pozostaje.

## Alternatywy i konsekwencje

Osobne pole profilu wymagałoby migracji i uzgadniania procentu ze śladem. Zamiast tego zachowujemy profil v2 oraz format tablicy 4. Starsze raporty korzystają z zapisanych kroków bez powtarzania symulacji i wypłat. Jeśli w przyszłości zmienią się wagi istniejących metod, trzeba zachować obecną interpretację zapisanych wizyt.

## Kontrole

[Graf](../../game/tests/gut/test_player_board_stages.gd), [12 rodzin i granice czasowe](../../game/tests/gut/test_player_board_item_world.gd), [wypłata](../../game/tests/gut/test_player_board_item.gd) i [widoki PL/EN](../../game/tests/gut/test_player_board_item_ui.gd).
