# 19. Automatyzacja testów

[Plan produkcji](README.md) · [GDD 3.0](../start/01-gdd.md)

LL-005, 006, 007, 010, 012, 015, 025, 030, 042, 057, 066. Poniżej rozdzielamy uruchamialną kontrolę dokumentacji i plan regresji gry. Uruchom z katalogu repozytorium polecenie `python3 docs/produkcja/sprawdz.py`. Skrypt używa tylko biblioteki standardowej, bez zapisu plików. Nie zastępuje Godota, solvera ani testu Androida.

## Zakres kontroli referencyjnej

Sprawdź liczbę i unikalność kluczy, nazwy PL i obecność EN, parametry, komunikaty, BOOT, odwołania do katalogów, główny akcent każdej karty i czas motywów. Kontrola [reguł](11-wzory.md) zawiera progi rang, sumę XP, kryzys L10 oraz sześć wariantów tempa. Test kwalifikacji otrzymuje liczby sukcesów niezależnych metod. Nie wyszukuje ich samodzielnie.

| Pomoc | Porażka | L5 | L10 | L15 | L20 | L25 | L30 | Złoto brutto do L30 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Tak | brak | 9 | 30 | 50 | 74 | 100 | 125 | 56 300 |
| Tak | co 5 | 11 | 37 | 62 | 92 | 123 | 153 | 54 395 |
| Tak | co 3 | 13 | 44 | 74 | 110 | 146 | 182 | 52 319 |
| Nie | brak | 9 | 30 | 50 | 75 | 100 | 125 | 55 850 |
| Nie | co 5 | 11 | 37 | 63 | 93 | 124 | 156 | 54 450 |
| Nie | co 3 | 13 | 46 | 79 | 124 | 170 | 244 | 55 011 |

W 1.0 obowiązują wiersze „Nie”. Wiersze „Tak” zachowują dawną premię za niską rangę dla porównania. Kolumny poziomów oznaczają liczbę zamkniętych kontraktów od L2. Większa kwota brutto przy wolniejszym dojściu nie dowodzi lepszego zarobku na dzień. Liczby końcowe są punktem porównania dla pełnego modelu z kosztami.

## Macierz regresji do wdrożenia

| ID | Przygotowanie i działanie | Oczekiwany rezultat |
|---|---|---|
| T01 | Czysty klon, import, Boot, testy fundamentów | Bez błędów w logu, test kontrolny z błędem zatrzymuje przebieg |
| T02 | Oryginał M0, mutacje 03, ponowny import | Kod i ścieżka błędu, ostatni dobry katalog pozostaje aktywny |
| T03 | Dwa wejścia, A bez pieczęci, B z pieczęcią | 80 s MISSING_STAMP, 90 s SUCCESS dla obu wejść |
| T04 | B z wait 89 i 90 | 179 dozwolone, 180 odrzucone. Termin świata 2400 dozwolony. |
| T05 | Zmiana tylko ukrytego g2 albo P | Identyczna jawna projekcja, próba, prognoza i komunikat |
| T06 | Ten sam seed na dwóch architekturach i przy różnym FPS | Ten sam ślad i stan po wizycie, raport pierwszej różnicy przy celowej mutacji |
| T07 | Ponowienie startu i odbioru z poczty | Jedna wizyta, jedno prawo, 100 + 25 daje 125 |
| T08 | Zakończenie procesu po każdym etapie manifestu | Pełne r lub r+1. Brak mieszania praw i salda. |
| T09 | Podwójna migracja, usunięcie, nowe użycie miejsca | Zero powtórzonych bonusów i brak przywrócenia usuniętej generacji |
| T10 | Przewijanie powtórki, utrata śladu | Brak kosztu i nowych zdarzeń. Raport nadal dostępny. |
| T11 | Osiem odrzuceń i błędny bank | Rezerwa bez dziewiątej próby i opłaty. Brak wycieku powodu. |
| T12 | 22/32, 23/32 oraz 12+11 różnych planów | Tylko 23 spełnia próg pojedynczej metody |
| T13 | Zmień PL/EN na 150%, cofnij modal | Zachowany krok, fokus, koszt, dostępna korekta bez gestu |
| T14 | Wyciszenie, utrata pomiaru czasu w 07 | Utrwalony raport bez zaległych sygnałów i zmiany kalendarza |
| T15 | Eksport i powtórny import edytora | Identyczne skróty, porty, wskazówki i kolejność kroków |
| T16 | Wydanie bez panelu i bez sieci | Brak narzędzi autorskich, działają szkolenie i powrót do H |

## Proponowana kolejność CI

Każdy PR sprawdza katalogi, import i logi, fundamenty, testy izolowane oraz mały zestaw planów. Oddzielny przebieg pełny odtwarza bank, porównuje platformy i bada migracje. Przed kandydatem do wydania dołącz pomiary [20](20-wydajnosc.md) i protokół dotykowy na telefonie. Testy T01–T16 mają właściciela w zgłoszeniu dotyczącym danej funkcji. Brak urządzenia lub niegotową funkcję oznacz „nie uruchomiono”.

Wzorzec wiąże case_id, seed, pełną wersję danych, skrót wejścia, skrót zdarzeń i wymagane skutki. Przy rozbieżności zachowaj oba wyniki oraz pierwszy różny tik, fazę i pole. Najpierw odtwórz błąd, potem popraw regułę. Zmiana oczekiwań wymaga opisu przyczyny i akceptacji w przeglądzie. Nie regeneruj wzorców automatycznie po błędzie.
