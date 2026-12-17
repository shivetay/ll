# LL-016 · Rozpoznanie zamku

W kryjówce wybierz **Rozpoznanie**. Scenariusz M1 ma własny zapis v2 w `user://save/recon/v2`. „Zaplanuj skok” w kryjówce nadal otwiera M0. Ten sam przycisk w notatniku prowadzi do planera ze stanem wiedzy M1.

## Próba odbiorowa na Androidzie

1. Zacznij ze 120 sztukami złota i terminem 48 h. Klient wskazuje księgę. Możesz od razu przejść do planera i wrócić bez wykonania skoku.
2. W „Źródłach” anuluj zakup. Saldo powinno pozostać bez zmian. Kup pogłoskę u pasera za 7. Przy ziarnie tego zamku pojawi się spór i zostanie 113 złota. Po wznowieniu gry sprawdź źródła i terminy obu relacji.
3. Potwierdź położenie linki rejestrem za 14 lub przejdź do „Zwiadu”. Wybierz bramę bez czekania i obserwuj przez 60 minut. Po zatwierdzeniu minie 12 h, zmęczenie wzrośnie o 6, południowe pole się odsłoni. Odtworzenie śladu nie pobiera kolejnej opłaty ani czasu.
4. Plan w archiwum kosztuje teraz 14 zamiast 21. Kup go i porównaj odsłonięte pola z planerem. Zwiad może zająć najwyżej dwa bloki, bo trzeba zostawić 24 h na skok i powrót.
5. Wykonaj skok i otwórz raport po wznowieniu. „Nowa próba M1” wymaga potwierdzenia. Wróć do kryjówki i sprawdź poprzedni szkic M0.

## Zakres

Jeden [zamek](../../game/data/castles/m1.json) z [trzema stanowiskami](../../game/data/castles/observations.json). Zdarzenie wymaga co najmniej 15 minut wspólnych z obserwacją. Mapa odsłania geometrię. Dowód położenia linki rozstrzyga spór w notatniku. Generator NPC i pełny katalog interakcji pozostają w kolejnych zadaniach.

Testy GUT obejmują [reguły](../../game/tests/gut/test_recon_rules.gd), [zapis i przebieg](../../game/tests/gut/test_recon_run.gd) oraz [ekran](../../game/tests/gut/test_recon_screen.gd). Instrukcja powyżej służy do osobnej kontroli na telefonie.
