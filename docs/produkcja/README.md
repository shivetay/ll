# Lockpick Lords • przygotowanie produkcji 07–20

Kontynuacja [projektu solo 01–06](../start/01-gdd.md) z [PR #90](https://github.com/shivetay/ll/pull/90). Dokumentacja i model referencyjny do przeglądu przed implementacją. Zakres gry pozostaje zgodny z [ADR 0001](../adr/0001-solo.md). Opisy komponentów, narzędzi, importu, pomiarów i testów telefonu określają oczekiwane zachowanie. Nie oznaczają ukończenia prac w silniku.

| Punkt | Rezultat |
|---|---|
| [07 • Komponenty interfejsu](07-ui.md) | Parametry, dotyk, fokus i stany 12 kontrolek |
| [08 • Animacje i synchronizacja](08-animacje.md) | Klatki, przejścia, przerwania i kursor powtórki |
| [09 • Produkcja grafiki](09-grafika.md) | Partie zasobów, kotwice, kierunki i odbiór |
| [10 • Produkcja dźwięku](10-audio.md) | Kanały, priorytety, przejścia, wyciszenie i odsłuch |
| [11 • Wzory i jednostki](11-wzory.md) | Jednostki, progi, losowanie i zaokrąglenia |
| [12 • Bilans gospodarki](12-gospodarka.md) | Księga operacji, kryzys i symulacja progresji |
| [13 • Porównanie dziewięciu ścieżek](13-sciezki.md) | Zestawy porównawcze oraz koszt alternatywny |
| [14 • Balans generatorów](14-generatory.md) | Kwalifikacja metod, zapas czasu i bank rezerwowy |
| [15 • Lokalizacja PL i EN](15-lokalizacja.md) | Klucze, parametry, odmiana i kontrola tłumaczeń |
| [16 • Komunikaty i odzyskiwanie](16-komunikaty.md) | Błędy, potwierdzenia, ponowienie i powrót |
| [17 • Diagnostyka deweloperska](17-diagnostyka.md) | Porównywanie śladów i syntetyczne dane testowe |
| [18 • Edytor zawartości](18-edytor.md) | Praca autora, import i ponowny eksport |
| [19 • Automatyzacja testów](19-testy.md) | Kontrole danych i 16 scenariuszy regresji |
| [20 • Wydajność na Androidzie](20-wydajnosc.md) | Budżet paczki, pamięć i protokół pomiarów |

Dalsze reguły i próby integracyjne zawiera [pakiet mechanik 21–25](../mechaniki/README.md).

## Materiały robocze

- [Grafika](grafika.csv) zawiera 382 wpisy planistyczne. Jednostkę określa kolumna unit. Nie utożsamiaj kompozycji ekranów z pojedynczymi plikami graficznymi.
- [Audio](audio.csv) łączy 32 efekty i 10 motywów z przeznaczeniem. Odtwarzalne szkice znajdują się w [projekcie oprawy #89](https://github.com/shivetay/ll/pull/89).
- [Teksty](teksty.csv) zawierają 238 par PL/EN. [Komunikaty](komunikaty.csv) określają 30 zachowań. Wartości są propozycją redakcyjną, w grze pozostają bieżące pliki PO.
- [Kontrola](sprawdz.py) sprawdza katalogi i wykonuje uproszczone obliczenia wzorcowe. Uruchom z katalogu głównego repozytorium polecenie `python3 docs/produkcja/sprawdz.py`. Interpretacja wyników w [19](19-testy.md).

## Kolejność wdrażania

M0 korzysta z podstaw 07, 11, 15–17 i prób T01–T06. M1 dodaje obraz, dźwięk i przerwania zapisu. Na poziomie M2 przygotuj edytor, solver i walidację pełnej puli. Pomiary 20 rozpocznij na pierwszym grywalnym buildzie, powtarzaj po zmianach zasobów i przed wydaniem. Progi wydajności i kryteria zadań w [backlogu](../../BACKLOG.md). Robocze koszty, liczebność prób, nazwy EN i budżety cząstkowe wymagają zatwierdzenia po pomiarach.

Źródła odniesienia obejmują [postać #84](https://github.com/shivetay/ll/pull/84), [obsługę #87](https://github.com/shivetay/ll/pull/87), [systemy #88](https://github.com/shivetay/ll/pull/88) oraz [katalog solo](../solo/README.md). Numer rozdziału nie identyfikuje widoku ani zgłoszenia.
