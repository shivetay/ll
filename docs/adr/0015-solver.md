# ADR 0015 · Wyszukiwanie planów dla zamku M1

## Kontekst

[LL-029](https://github.com/shivetay/ll/issues/29) obejmuje zamek 7 × 3 z [LL-028](0014-edytor.md) i wariant z dziedzińcem. Autor potrzebuje powtarzalnego przykładu przejścia poziomu i informacji o granicach poszukiwań. Podstawą odbioru M1 jest jedna potwierdzona metoda. [Progi generatora](../produkcja/14-generatory.md) sprawdzamy osobno.

## Użycie

W Godocie 4.6 otwórz **LL M1 → Świat autora**, zatwierdź pola formularza, wybierz **Zamek** lub **Dziedziniec**, ustaw K od 1 do 30 i kliknij **Znajdź plany**. U dołu przewiń raport, aby odczytać wszystkie metody. Start podano w minutach od godziny 05.00 pierwszego dnia. Przedział zwiadu liczony jest od rozpoczęcia bloku po ewentualnym odpoczynku. Wybrany wariant służy wyłącznie temu sprawdzeniu.

Przycisk **Przerwij**, zmiana dokumentu lub przejście do widoku gracza usuwa bieżące wyszukiwanie. Zapis, plan kontrolny i profil gracza pozostają bez zmian. Testy GUT uruchamiają tę samą logikę przez `Search.solve`. Preset Android i kontrola gotowego APK wykluczają skrypty bota.

## Decyzja

- [Przygotowanie](../../game/solver/preparation.gd) działa na kopiach. Rozważa start bez zwiadu, jedną obserwację z dojściem, opóźnienie do okna wydarzenia, koszt źródła i bezpłatny odpoczynek przy zmęczeniu co najmniej 50. Zachowuje 1440 minut na wizytę. Przyjmuje najwcześniejszy dopuszczalny start po przygotowaniu, z uwzględnieniem godziny autora. Gdy wybrana godzina minęła, wyszukiwanie korzysta z bieżącej minuty na kopii. Odpoczynek zachowuje daty wiedzy i sam nie odsłania patroli ani wiatru. Zamek treningowy nie określa wypłaty, więc bot korzysta ze źródeł terenowych i pakietu klienta. Nie zakłada budżetu na zakup akt.
- [A*](../../game/solver/frontier.gd) działa na punktach dostępnych w projekcji wiedzy. Rozwija drogi do pieczęci, księgi i wyjścia, z wariantami ruchu, czekania i interakcji. Koszt uwzględnia czas, przygotowanie, hałas i ryzyko. Oszacowanie pozostałego czasu sumuje minimalne czasy interakcji i odległości przy biegu. Karty wycenia wspólny model gry. Plan ma do 30 kroków i do trzech kart z testem. Wariant z liną może zabrać obejście A12 jako plan B.
- [Weryfikacja](../../game/solver/evidence.gd) dobiera torbę, sprawdza dowody i wykonuje plan w pełnym świecie na 32 ziarnach. Minimum to 23 sukcesy pojedynczego planu. Odkrycie nieznanej pułapki, wygaśnięcie wymaganego dowodu lub spóźniony powrót wyklucza sukces. Każda próba przechowuje ziarno, wynik, sekundę zakończenia i SHA-256 śladu. Dla kart bez losowania wszystkie wyniki mogą być takie same. Miara dotyczy badanej mapy i jej mechaniki.
- [Budżet](../../game/solver/search.gd) wynosi domyślnie 480 rozwinięć, 14 pełnych ocen kandydatów i do dwóch ocen danej metody dla każdego wariantu przygotowania. Po potwierdzeniu metoda liczy się tylko raz. Szukamy do pięciu metod. Klucz obejmuje wejście, przejście zwykłe lub po linie, sposób poradzenia sobie z wartą i wyjście. Samo czekanie lub przesunięcie startu nie zwiększa liczby metod. To ograniczone wyszukiwanie, bez gwarancji optimum.
- Zapas jest najmniejszą liczbą sekund od sukcesu do obowiązkowego odwrotu w sekundzie 600. Dla K10 co najmniej trzy metody muszą mieć po cztery minuty zapasu. Zakres 63–77 jest docelowym pasmem trudności. Punktacja wygenerowanych ofert i bank poziomów należą do LL-041 i LL-042.

## Interpretacja i konsekwencje

| Wynik | Znaczenie |
|---|---|
| SOLVED | Co najmniej jeden plan przeszedł próg. Limit dalszych prób może oznaczać niepełną listę. |
| NO_PLAN | Termin wyklucza wizytę albo brakuje koniecznego połączenia nawet w grafie dopuszczającym przejście po linie. |
| INSUFFICIENT_KNOWLEDGE | Brakuje jawnego celu, wejścia lub ważnego potwierdzenia. |
| SEARCH_LIMIT | Nie potwierdzono planu w sprawdzonym zakresie. Inna metoda może istnieć. |
| INVALID_DATA | Paczka lub parametry nie spełniają warunków sprawdzenia. |

Odrzuciliśmy powtarzanie sześciu kroków szablonu jako test wykonalności. Wariant z dziedzińcem wymaga innego podejścia. Ponowne odtworzenie przykładu i porównanie skrótów na obu architekturach zabezpieczają [testy świadectw](../../game/tests/gut/test_solver_evidence.gd).
