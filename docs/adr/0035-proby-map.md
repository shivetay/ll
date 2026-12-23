# ADR 0035 · Próby jednej wizyty na wygenerowanej mapie

## Kontekst

Część czwarta [LL-041](https://github.com/shivetay/ll/issues/41) sprawdza powtarzalność planów z [kontroli tras](0034-wykonalnosc-map.md). Bot ręcznego zamku M1 zakłada konkretne obiekty i akcje. Dla 12 rodzin stosujemy osobny [przebieg wizyty](../../game/sim/maps/trial_visit.gd) i wspólne [progi LL-029](../../game/solver/evidence.gd). Samo istnienie drogi nie potwierdza terminowego zakończenia całej sekwencji.

## Decyzja

- [Raport](../../game/sim/maps/trials.gd) uruchamia po 32 próby każdego planu dopuszczonego przez walidator. Jedna brama daje najwyżej jedno podejście niezależnie od pola startowego. Badamy przejście po przedmiot i powrót tą samą drogą. Rozmowa i klucze występują w wariantach testowych. Brak planu zachowuje kod odmowy walidatora.
- Każda próba ma osobny stan. Ziarno trials-1 zależy od skrótu mapy, dnia wizyty i indeksu próby. Każdy NPC ma własny strumień PCG32. Wszystkie plany na tej samej mapie danego dnia dostają te same 32 zestawy zmian. Losujemy przesunięcie od −2 do +2 minut względem nominalnego początku zmiany. Zachowujemy drogi, długości bloków i stałe stanowiska z dnia rozpoczęcia wizyty.
- Zegar lokalny postępuje co sekundę. Krok kosztuje 2 s, interakcja 1 s. Gdy w chwili wejścia na kafel zajmuje go idący NPC, gracz czeka na zwolnienie pola. Model nie rozstrzyga zamiany miejsc na jednej krawędzi. Nie przeliczamy drogi w trakcie próby.
- Wymagamy podjęcia przedmiotu w wyznaczonym miejscu i wyjścia przed końcem okna. Sprawdzamy ważność wiedzy o ukrytej bramie przy powrocie i przy operacjach z kluczem w jej strefie. Rozmowa musi zmieścić się we wspólnej części poznanego i rzeczywistego bloku pracy. Zwrot w ostatniej dozwolonej sekundzie nadal się liczy. Spóźnienie unieważnia próbę również po podjęciu celu.
- Liczymy sukcesy osobno dla każdego planu. Minimum to 23/32 oraz najmniejszy zapas z udanych prób co najmniej max(1, 5 − floor(K/8)) minut. Zapas uwzględnia wyjście, ważność ukrytej bramy przy użyciu, koniec rozmowy i terminy zwrotu. Wymagamy max(1, 4 − floor(K/10)) odmiennych podejść. Przy K1 trzy bramy dają najwyżej trzy z czterech podejść. Raport pokazuje brak. Nie zaliczamy innej godziny startu jako nowej metody.

## Sprawdzenie i ograniczenia

W Godocie 4.6 otwórz **LL M1 → Generator map** w widoku autora. Porównaj Tawernę K1 i Zamek K30 dla ziarna 41, dzień 1. Pierwsze trzy wiersze pokazują statyczną kontrolę. Poniżej są wyniki prób po zwiadzie dla poszczególnych bram, zapas w sekundach i brakujące podejścia. Raport jest przeliczany przy generowaniu, poza widokiem wiedzy gracza. CI wypisuje wiersze LL041 trials z [testów rodzin](../../game/tests/gut/test_map_trials.gd). [Testy zdarzeń](../../game/tests/gut/test_map_trial_events.gd) sprawdzają też rozrzut dyżuru, wygasanie faktu oraz spóźniony zwrot.

THRESHOLD_MET dotyczy powyższych progów. Ocena trudności wymaga kalibracji LL-068. Straż, pełna talia M1, bank ziaren i grywalna tablica pozostają poza tym etapem. Eksport Androida nadal pomija generator, narzędzia autora i solver.

## Korekta po przeglądzie #145

- Próba zaczyna się przed bramą. Zajęte pole startowe wymusza czekanie od sekundy zero. Czas ten wchodzi do terminów wizyty i czynności. Pole entry_tick zapisuje faktyczną sekundę wejścia lub −1, jeśli do niego nie doszło.
- Wykonawca porównuje zdarzenia z wymaganiami zapisanymi przy tworzeniu wizyty. Pobranie wszystkich wymaganych kluczy i wymagana rozmowa poprzedzają podjęcie celu. Każdy klucz trzeba oddać do jego źródła z zachowaniem pierwotnego terminu, również gdy droga ominęła zamek.
- Progi sukcesów i zapasu sprawdzamy łącznie dla każdego planu przed usunięciem powtórzeń. W obsługiwanej metodzie pieszej liczymy jedną zaliczoną próbę podejścia na bramę, bez względu na kolejność wyników. [Regresje](../../game/tests/gut/test_trial_regressions.gd) obejmują także bezpośrednie wywołania wykonawcy i podsumowania.
