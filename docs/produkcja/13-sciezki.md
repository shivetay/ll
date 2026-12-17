# 13. Porównanie dziewięciu ścieżek

[Plan produkcji](README.md) · [GDD 3.0](../start/01-gdd.md)

LL-017, 033, 039, 055, 068. Badamy, czy każda inwestycja otwiera użyteczny sposób ukończenia umowy i ma koszt alternatywny. Pochodzenie, sprzęt i dostępna wiedza są odrębnymi zmiennymi. Nazwy i zakresy z projektu #84.

**Filtr wydania 1.0.** Tabela obejmuje pełny katalog. W LL-033 uwzględnij wyłącznie efekty dostępne w A01–A14 lub przygotowaniu. Dla każdej z 54 inwestycji pokaż różnicę przed i po zakupie. W szczególności sprawdź Przebiegłość bez przebrań, Zręczność bez kradzieży kieszonkowej i Alchemię bez karty A20. Próba każdej ścieżki ma działać na V bez zdolności z VI. Brak użytecznego efektu lub wymaganie odłożonej karty blokuje odbiór.

| Ścieżka | Test na randze I | Test na randze III | Po próbie mistrzowskiej, VI | Co mierzyć |
|---|---|---|---|---|
| Ukrywanie | Cichy krok, −15% hałasu ruchu | Czas pozostania w ukryciu | Pierwsze użycie Ducha i kolejne zdarzenie | Liczba przerw planu |
| Przebiegłość | Przyrost podejrzliwości wolniejszy o 15% | Dostęp do stroju i jedna reguła planu B (Spryt III) | Dwie tożsamości w jednej wizycie | Koszt przygotowania i liczba zgodnych rozmów |
| Siła | +20% udźwigu | Przeniesienie ciężkiego obiektu | Jeden przedmiot ponadgabarytowy | Zysk po odjęciu regeneracji i wartość pozostawionego łupu |
| Mechanizmy i pułapki | Rozpoznanie podczas zwiadu | Specjalistyczny wariant A11 | Jedno ponowienie testu | Nieudane akcje i koszt materiałów |
| Alchemia | Podstawowe receptury | Dodatkowa porcja z szansą 25% | Jedna wzmocniona mikstura | Użyteczne porcje, czas produkcji i koszt |
| Inteligencja | Dodatkowy fakt zwiadu | Jedna reguła planu B | Jedna kolejna reguła | Błąd prognozy i przydatne uruchomienia B |
| Charyzma | Informacje tańsze o 10% | Opcje perswazji | Dodatkowa próba rozmowy | Cena wiedzy i zmiana relacji |
| Ślusarstwo | +5 p.p. do właściwych testów | Dodatkowa próba w akcji | Automatyczny najłatwiejszy wariant | Czas kroku, liczba testów i zużycie |
| Zręczność | Dostępna premia kieszonkowa | Alternatywa dachowa | Unikalne przejście i reakcja | Długość planu i udział ofert z alternatywą |

## Plan porównania

- Porównaj dziesięć zestawów, dziewięć specjalizacji i jeden mieszany, dla dziewięciu pochodzeń. Testuj przy L5/10/15/20/25/30. To 540 komórek przed losowaniem map. Proponowana pierwsza seria po 32 wspólne ziarna daje 17 280 prób. Ten sam koszyk cen i rozkład rodzin. Odróżnij niedostępną rangę od przegranej.
- Dla każdej komórki wylicz rzeczywiście zdobyte PU. Zainwestuj maksymalnie w główną ścieżkę, resztę wydawaj według jednej ustalonej kolejności pozostałych. W mieszanej wybieraj najmniejszy koszt kolejnego dostępnego stopnia z rozstrzyganiem remisu po ID. Porównuj wyłącznie zestawy o równym wydatku. Niewydaną różnicę zaznacz i wyłącz taką parę z rankingu.
- Ranga III kosztuje łącznie 4 PU, VI 13 i wymaga próby. Całość 9 × 13 = 117. Z awansów 29, z wielokrotności pięciu 6 i z pierwszych rang gildii 5 daje 40. Odbudowa zestawu nie może wytwarzać punktów. Próby na VI bez dostępnego mistrzostwa prowadź wyłącznie jako izolowany test.
- Najpierw porównaj identyczny plan legalny dla obu postaci, potem pozwól każdej zmienić sposób realizacji w tym samym budżecie. Raz wyłącz synergie, drugi raz je uwzględnij. Raportuj różnicę osobno. Wyłączenie służy analizie w narzędziu deweloperskim.

## Interpretacja

Dla każdej pary zachowaj ofertę, wykonanie celu, złoto po kosztach, aktywne minuty planowania, minuty świata, XP, R, F, H i liczbę wyborów specyficznych dla ścieżki. Osobno raportuj zysk na minutę gry oraz dzień świata. Przy zerowym czasie nie dziel. Publikuj liczbę par, medianę i p90. Gdy niższa mediana dodatnia, porównuj (wyższa−niższa)/niższa. Dla zera lub straty podaj różnicę bezwzględną.

Różnica ponad 15% przez dwa kolejne progi to sygnał do przeglądu. Najpierw sprawdź dostępność ofert i koszt przygotowania. Następnie zbadaj jedną premię naraz na tych samych ziarnach i niezależnym zbiorze kontrolnym. Zablokuj zmianę, jeśli znika ostatnia dostępna metoda dla nowej postaci. Tabela definiuje eksperyment, wyniki wymagają symulatora.
