# 14. Balans generatorów

[Plan produkcji](README.md) · [GDD 3.0](../start/01-gdd.md)

LL-028–030, 041, 042, 054, 068. [Oferty](../solo/Lockpick-Lords-generator-zlecen.md) i [mapy](../solo/Lockpick-Lords-generator-map.md) korzystają ze wspólnego budżetu. Reguły liczbowe do kalibracji według #88.

## Od profilu do oferty

1. Zamroź wersje, seed, L, zapamiętaną rangę, H, F, serię porażek, środki i rezerwacje, dostęp do usług, historię celów i dzień. Rangi od 0/100/300/700/1500/3000 ograniczają K do 5/5/10/15/22/30. Utrata dopiero poniżej 85% progu. Dla progu 300 wartość 255 zachowuje rangę, 254 ją traci.
2. Pierwsze miejsce jedna wizyta bez zakupu na L−2 albo pomoc. Drugie L, trzecie zmienia cel lub metodę, czwarte L+2 albo L+3. Ogranicz do 1…limitu. Przy H≥75 maksymalnie trzy, bez nowych pilnych. Gdy L przekracza limit, drugie miejsce daje odrębny osiągalny cel na limicie. Po pięciu porażkach i przy L10, limit 5, H100 pierwsze dwie karty K5 muszą się różnić.
3. Na pozycję najwyżej osiem kandydatów łącznie z generowaniem układu. Licznik rośnie przed budową. Rozdziel strumienie typu, geometrii, obsady, wiedzy, pogody i dekoracji. Obrót zachowuje porty. Sprawdź spójność celu i powrotu, terminy, źródła wiedzy, dostępność narzędzi, koszt oraz legalność zwrotu przedmiotów klienta.
4. Najpierw sprawdź profil startowy i zbiór osiągalnych faktów. Każdy krok pozyskania informacji zużywa czas i koszt w kopii. Pełny świat służy do wykonania kandydata. Plan otrzymuje tylko informacje zdobyte do danego kroku. Oddzielny przebieg z pełną wiedzą służy pomiarowi prognozy.
5. Poszukuj do pięciu metod, do 30 kroków oraz trzech kart testowych na plan. Klucz metody obejmuje rodzinę wejścia, istotne punkty trasy, sposób osiągnięcia celu i wyjście. Zmiana samej godziny lub długości czekania nie tworzy metody. Przechowuj dowód każdego rozwiązanego wariantu.
6. Przyjmij po spełnieniu tabeli. Dla kolejnego odrzucenia usuń opcjonalny modyfikator, potem rozluźnij historię powtórek. Nigdy nie pomijaj kontroli wykonalności. Zatwierdź cały zestaw po ponownym sprawdzeniu rewizji. Nieudana rotacja zachowuje ważny zestaw i nie pobiera opłaty.

## Warunki odbioru kandydata

| K | Metody minimum | Przykład K | Cel trudności i przedział włącznie |
|---|---:|---:|---|
| 1–9 | 4 | 5 | 40, od 36 do 44 |
| 10–19 | 3 | 10 | 70, od 63 do 77 |
| 20–29 | 2 | 20 | 130, od 117 do 143 |
| 30 | 1 | 30 | 190, od 171 do 209 |

Wymóg max(1,4−floor(K/10)). W krytycznym oknie zachowaj zapas max(1,5−floor(K/8)) minut. Przy K10 wymagane są 4 minuty. Każda metoda wymaga co najmniej 23 sukcesów na 32 kompletne wykonania. Wyników 12 i 11 różnych planów nie sumuj. Dla trudności porównuj 9 × cel ≤ 10 × wynik ≤ 11 × cel, gdzie cel = 10 + 6K. Oddzielna ręczna pula LL-054 wymaga dwóch podejść na każdą lokalizację, nawet jeśli próg algorytmu jest niższy.

## Bank i diagnoza

NO_PLAN wyłącznie po wyczerpaniu przestrzeni dozwolonych metod. SEARCH_LIMIT oznacza brak dowodu w budżecie. Oba wyniki wykluczają publikację kandydata. Po ośmiu próbach wybierz ze zweryfikowanego banku lokalnego, minimum 200 ziaren na wspieraną kombinację typu, K i szablonu. Wymagaj zgodnej wersji, profilu i ponownej walidacji. Przy uszkodzeniu przejdź do minimalnej puli ratunkowej. Nie uruchamiaj próby dziewiątej. Jeśli również rezerwa zawiedzie, zachowaj dostęp do kryjówki, pokaż bezpieczny komunikat i zapisz błąd blokujący wydanie.

Każdy rekord banku zawiera wersje, kombinację, seed, skrót świata, metodę, plan, wymagane fakty i koszt, wyniki 32 prób oraz skrót śladu. Porównaj identyczność na ARM64 i x86_64. Raportuj odrzucenia na etap, rozkład K, typów i metod, użycie rezerwy i p95 czasu. Nie publikuj sekretnych przyczyn odrzucenia. Oddzielić ziarna kalibracyjne od kontrolnych.
