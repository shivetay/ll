# 11. Wzory i jednostki

[Plan produkcji](README.md) · [GDD 3.0](../start/01-gdd.md)

LL-006, 007, 017, 022, 033, 040, 068. Centralne reguły dla planera, próby, wykonania i raportu. Źródła szczegółowe to [czas](../solo/Lockpick-Lords-czas-solo.md), [rangi](../solo/Lockpick-Lords-reputacja-solo.md), [progresja](../solo/Lockpick-Lords-progresja-solo.md) oraz projekt #88. Wersję reguł zamroź w migawce wizyty.

## Jednostki i zaokrąglenia

| Wielkość | Zapis i obliczenie | Próba |
|---|---|---|
| Czas świata m | dzień = 1 + floor(m/1440), zegar = (m+300) mod 1440 | 960 → D1 21.00, 1140 → D1 00.00, 1440 → D2 05.00 |
| Wizyta | 1 tik = 1 s, [start,end), koszt świata 1440 min raz przy rozliczeniu zwykłej wizyty | Wyjście 179 < 180, powrót 2400 ≤ termin 2400 |
| Licznik | clamp(10 + 3 × ceil(plan_s/60), 30, 180) sekund rzeczywistych | 1200 → 70, 1201 → 73. Użyj planu sprzed losowania. |
| Szansa | 1 p.p. = 10 jednostek w skali 1000. Dla testu losowego ogranicz do 50…950. | 670 + 60 − 30 = 700. Los 699 przechodzi, 700 nie. |
| Czas fizyczny | ceil(baza_s × iloczyn współczynników) raz na końcu | 101 × 1,05 → 107 s |
| Złoto i R | Pełne dodatnie nagrody do najbliższej, połówki w górę. Strata jako dodatni moduł, potem odejmij do minimum 0. | 22,5 → 23. Strata 3,5 z R2 daje 0. |
| Częściowe XP porażki | floor(baza × wykonana część × stawka) | 78 × 1/2 × 1/4 → 9 |
| Zakup | ceil(baza × (1 − min(rabat,0,20)) × właściwy narzut) przy neutralnym indeksie | H50, baza 100, rabat 10% → sklep 108, informator 180 |
| Awans | L1 kosztuje 100 XP. Od L2 koszt (30+12L) × 3 dla L2–5, × 4 dla 6–15, × 5 dla 16–29 | Suma do L30 = 28 204. Nadwyżka przechodzi przez każdy próg. |

Proponowany kontrakt liczb. Przechowuj współczynnik względny w tysięcznych, np. 1200 oznacza ×1,2. Typ q z 03 jest ograniczony do 1000 i dotyczy prawdopodobieństwa. Współczynnik powyżej jedności przechowuj jako n. Dla nieujemnego ułamka podziel licznik przez dodatni mianownik całkowicie. Przy zaokrągleniu handlowym dodaj 1, gdy reszta ≥ ceil(mianownik/2). Przy zaokrągleniu w górę dodaj 1 tylko przy reszcie. Redukuj wspólne czynniki przed mnożeniem, odrzuć przepełnienie int64. Nie korzystaj z zaokrąglonego opisu UI w kolejnym działaniu.

## Potok efektów

1. Sprawdź dostęp, cel i aktywność w chwili startu. Bez testu losowego nie pobieraj wartości RNG. Dla losowania 0…999 z PCG32 użyj odrzucania wartości od 4 294 967 000 włącznie przed modulo 1000. Zapisz liczbę pobrań w śladzie technicznym.
2. Usuń duplikat tej samej instancji, pogrupuj według parametru i grupy. Wyłączność wymaga wyboru przed zużyciem. Przy najsilniejszej korzyści remis rozstrzyga niższe ID. Oddzielna kara pozostaje.
3. Dodaj zmiany stałe, potem współczynniki względne, następnie limity parametru. Dla redukcji hałasu 61% przy limicie 55% pokaż 6 p.p. nadmiaru. Zapamiętaj listę składników i powód pominięcia.
4. Dla fizycznej karty progi F 50/75/90 oznaczają odpowiednio −3/−6/−10 p.p. i +5/10/15% czasu. Obowiązuje najwyższy osiągnięty próg. Siła V dzieli obie kary przez dwa. F52 i Siła V dają −1,5 p.p. i +2,5%, zatem 101 s trwa 104 s. Dialog i czekanie bez kary F.
5. Ustal parametry raz na początku czynności. Późniejsze wygaśnięcie premii nie przepisuje historii. Cel nadal musi być dostępny. Rozliczenie używa faktycznego wyniku, raport odtwarza zapisaną różnicę.

Testuj wartości o jednostkę poniżej, na i powyżej każdego progu, podwójne źródło premii, wymianę stroju i odtworzenie na obu architekturach. Różnica pomiędzy prognozą a wykonaniem jest dopuszczalna z powodu niepełnej wiedzy i losowania. Wzór dla tych samych wejść musi być wspólny.

## Kalibracja prognozy LL-022 i LL-068

Porównuj zmiany A/B na tych samych 8–16 próbkach podglądu. Pokaż osobno powodzenie, schwytanie, brak czasu oraz zakres niewiedzy. Po edycji odrzuć spóźnioną odpowiedź. Do odbioru dokładności przy pełnej wiedzy użyj niezależnego zbioru wykonań. Grupuj prognozy w przedziałach co 10 p.p. z ostatnim przedziałem domkniętym. W każdym porównaj średnią prognozę i odsetek faktycznych sukcesów. Podaj liczebność, błąd bezwzględny w p.p. i średni błąd ważony liczebnością. Proponujemy osobno oznaczać przedziały poniżej 400 prób jako niedostatecznie zbadane i raportować odchylenia powyżej 5 p.p. Wynik jednej wizyty i próg 23/32 generatora nie są dowodem dokładności prognozy. Test użyteczności LL-068 mierzy czas ułożenia 8–12 kroków przez nową osobę z celem do 90 s.
