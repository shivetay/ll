# ADR 0058 · Odzyskanie własności

## Kontekst

W części 27 [LL-041](https://github.com/shivetay/ll/issues/41) gracz może odzyskać konkretny przedmiot i oddać go właścicielowi w jednej wizycie. Istniejące karty kradzieży mają już ustaloną cenę i [etapy](0057-etapy-umowy.md).

## Decyzja

[Tablica gracza](../../game/meta/player_offers.gd) oferuje odzyskanie przy generowaniu trzeciej karty. Pierwsza zachowuje gwarancję łatwej umowy lub Burzowej nocy. Stała pozycja ułatwia znalezienie nowego typu. Każda z 12 rodzin ma [przypisanego właściciela](../../game/data/contract_items.gd). Karta pokazuje przedmiot, odbiorcę, wymagany stan i automatyczny zwrot.

| Metoda | Zabranie | Zwrot klucza | Wyniesienie | Oddanie właścicielowi |
| --- | ---: | ---: | ---: | ---: |
| Z kluczem | 40% | 10% | 30% | 20% |
| Pozostałe | 40% | — | 40% | 20% |

Po udanym wyjściu symulacja automatycznie oddaje ten sam przedmiot w nienaruszonym stanie. Druga wizyta wymagałaby dodatkowego czasu i planu. Nie losujemy uszkodzeń. [Dowód zwrotu](../../game/sim/maps/contract_item.gd) musi zgadzać się z umową i śladem. Przerwanie przed wyjściem nie daje zwrotu. Wagi mierzą postęp. Pełny sukces daje 100% bazowego złota, 110% XP i 120% reputacji według [kalkulatora](../../game/meta/offer_pricing.gd).

## Zgodność i sprawdzenie

Zapis tablicy gracza przechodzi na schemat 5. Typ wynika z zapisanej wyceny. Dawna trzecia karta pozostaje kradzieżą do wymiany. Zachowujemy szkic, aktywną umowę, ukryty wynik i archiwum. Dostęp nadal wymaga szkolenia LL-053.

Schematy 1–4 dopuszczają na tablicy tylko kradzieże. Przed odtworzeniem przedmiotu ze śladu odrzucamy odzyskanie w takim zapisie. W prognozie do oceny etapów przekazujemy cały przedmiot, razem z warunkami zwrotu.

Nowa publikacja zapisuje poziom i rangę z chwili wyceny. Wszystkie widoczne karty muszą odpowiadać tym samym parametrom, również po późniejszym awansie lub utracie rangi. Dla wcześniejszych tablic bez tych pól sprawdzamy, czy istnieje wspólna para poziomu i rangi zgodna z widocznymi ofertami. Podpis uzupełnia brakujące pola tylko wtedy, gdy odtworzona tablica zgadza się z zachowaną.

[Testy zapisu](../../game/tests/gut/test_player_board_recovery.gd) obejmują starszą ofertę, awarię i próbę zmiany dowodu lub kwoty. [Testy symulacji](../../game/tests/gut/test_player_board_recovery_world.gd) sprawdzają rodziny, metody i przerwany skok. [Test widoku](../../game/tests/gut/test_player_board_item_ui.gd) sprawdza obie wersje językowe.
