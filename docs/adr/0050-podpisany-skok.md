# ADR 0050 · Wykonanie podpisanej umowy na profilu technicznym

## Decyzja

W części 19 [LL-041](https://github.com/shivetay/ll/issues/41) autor może wykonać podpisaną kradzież w edytorze Godota. Operacja jest dostępna tylko w katalogu profili podglądu. [Skok próbny w Debug](0049-skok-probny.md) i wykonanie umowy korzystają z [tej samej symulacji pojedynczego skoku](../../game/sim/maps/single_visit.gd).

[Wykonanie](../../game/solver/signed_visit.gd) używa zapisanej mapy, obsady, obiektów i potwierdzenia bramy. Sprawdza zegar, termin, zmęczenie po zwiadzie i aktualny sprzęt z uwzględnieniem szkoleniowego narzędzia. Umowa określa metodę, ale nie wskazuje konkretnego wejścia. Wybieramy pierwsze wejście spełniające próg planu dla tej metody w kolejności generatora. Brak planu blokuje wykonanie. Sam wynik pochodzi z osobnego ziarna i może oznaczać porażkę.

[Archiwum](../../game/solver/board_vault.gd) odczytuje opublikowaną umowę i zapisuje raport w dzienniku operacji v2. Suma kontrolna obejmuje umowę i raport. Przerwanie przed publikacją pozwala ponowić wykonanie. Po publikacji ponowienie zwraca zapisany wynik bez symulacji i kolejnej rewizji. Starsza umowa bez wyniku nadal może zostać wykonana.

Raport pokazuje przebieg i użycie sprzętu. Rozliczenie czasu, ekwipunku, pieniędzy i nagród pozostaje osobnym etapem. Umowa pozostaje aktywna do ręcznego zamknięcia w edytorze. Zamknięcie usuwa raport z widoku aktywnej umowy, zachowując wpis w dzienniku.

## Zgodność i kontrola raportu

Przy pierwszym wykonaniu starszej umowy sprawdzamy ziarno według wersji układu zachowanej w mapie i tablicy. Starszy układ musi nadal spełniać reguły struktury, obsady i metody. Zwykła walidacja nowych map wymaga aktualnej wersji generatora.

Przed publikacją oraz przy odczycie sprawdzamy tożsamość umowy, wejście, metodę, czas i sprzęt. [Wspólny walidator przebiegu](../../game/sim/time/zone_run.gd) kontroluje kolejność kroków, czasy akcji z uwzględnieniem zmęczenia, powód przerwania i zużycie sprzętu. Raport niespójny z umową jest odrzucany także po przeliczeniu sumy kontrolnej.

Podczas aktywnej umowy porównanie tablic jest wyłączone, aby zachować połączenie przycisku wykonania z otwartym profilem. Po zamknięciu umowy porównanie znów jest dostępne.

## Kontrola w edytorze

1. Na próbnej tablicy wybierz ofertę i użyj **Przyjmij i zapisz**.
2. Wybierz **Wykonaj podpisaną umowę**. Sprawdź wynik, wejście, metodę, czasy oraz blokadę ponownego wykonania.
3. Po restarcie wybierz **Wczytaj próbę**. Porównaj przebieg i zamknij próbną umowę.

[Testy tras](../../game/tests/gut/test_signed_routes.gd) obejmują 12 rodzin i cztery metody. [Testy zapisu](../../game/tests/gut/test_signed_visit.gd) sprawdzają awarie, ponowienie, integralność oraz izolację profilu.
