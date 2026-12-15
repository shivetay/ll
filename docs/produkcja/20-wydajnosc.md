# 20. Wydajność na Androidzie

[Plan produkcji](README.md) · [GDD 3.0](../start/01-gdd.md)

LL-013, 014, 022, 026, 041, 042, 066, 067. Plan odbioru na urządzeniach. Progi wydajności z LL-067 mają pierwszeństwo. Podział pamięci, wielkości paczki i częstotliwość próbkowania poniżej są propozycją do sprawdzenia na pierwszym buildzie.

## Budżety i pomiar

| Cecha | Cel | Początek i koniec |
|---|---|---|
| Słaby telefon | Stabilne 30 FPS, budżet 33,33 ms | Klatki podczas przewijania mapy, zmian osi i odtwarzania |
| Średni telefon | 60 FPS, budżet 16,67 ms | Te same wejścia, skala i ziarna |
| Próba | ≤300 ms na słabym | Od przyjęcia gotowego szkicu do widocznego wyniku próby |
| Ocena | ≤2500 ms na słabym | Od zatwierdzenia żądania do publikacji kompletu próbek |
| Generowanie | p95 ≤1500 ms na słabym | Od przyjęcia profilu do zwalidowanego wariantu, w tym odrzucenia i użycie rezerwy |
| Instalacja podstawowa | <150 MB | Zainstalowana paczka bazowa, osobno raportuj transfer, dane użytkownika i cache |

Roboczy podział 145 MB w jednostkach dziesiętnych obejmuje 40 MB silnika i bibliotek, 48 MB tekstur, 30 MB audio, 12 MB treści i tłumaczeń, 5 MB krojów oraz 10 MB rezerwy. To hipoteza do korekty po pomiarze pustego eksportu. Nie licz rozmiaru APK jako zainstalowanych danych. Wyklucz katalogi dokumentacji i narzędzi.

W pamięci 2048 × 2048 × 4 daje 16 MiB bazowego RGBA8 bez dodatkowych kopii. Trzy takie strony to 48 MiB. Proponowany limit aktywnych tekstur 64 MiB na słabym telefonie. Wczytuj widoczną rodzinę miejsca, aktorów, UI oraz bieżący arkusz twarzy. Muzykę strumieniuj, efekty ogranicz zgodnie z 10. Mierz oddzielnie szczyt podczas zmiany scen, pamięć po zwolnieniu i koszt dekodowania. Nie wyprowadzaj całej pamięci procesu z rozmiaru atlasu.

## Scenariusze pomiarowe

1. Wskaż realny model słaby i średni, RAM, GPU, wersję Androida, odświeżanie, tryb zasilania, temperaturę początkową, commit i preset ARM64. Porównuj tę samą wersję treści, stan profilu i scenariusz dotyku. Osobno start zimny i powrót z tła. Nie mieszaj wydania z debug.
2. Przeprowadź 10 rozgrzewek i 100 właściwych generacji na każdym urządzeniu, trzy serie. Posortuj czasy i pobierz element ceil(0,95 × N) liczony od 1. Dla N=100 to 95. wynik. Osobno przypadki użycia banku i awarie. Nie usuwaj wolnych prób. Timeout to błąd, nie brak próbki.
3. Planer z 12 krokami, przesuwanie mapy, zamiana kroku oraz natychmiastowa kolejna edycja. Zmierz opóźnienie UI, próbę i ocenę przy 8 oraz 16 próbkach. Raportuj medianę, p95 i maksimum. Limit próby i oceny sprawdzaj dla każdego poprawnie zakończonego pomiaru.
4. Najcięższy dostępny replay ×8 z opadami, ośmioma głosami oraz napisami. Wykonaj 20 przejść H → M → P → R → H na zapisie testowym. Raportuj liczbę klatek ponad budżetem i najdłuższą serię, p95/p99 czasu klatki, przyrost pamięci oraz liczbę aktywnych scen. Powtórz po 15 minutach obciążenia.
5. Przy pogorszeniu najpierw ogranicz cząstki, cienie i odbicia, następnie liczbę jednocześnie rezydujących atlasów. Przenieś obliczenia projekcji poza główny wątek na kopii danych. Sprawdź zgodność śladu, wiedzy, czasu, nagrody i napisów przed oraz po. Nie zmniejszaj wymagań solvera na słabszym sprzęcie.

## Dowód odbioru

Wiersz raportu zawiera build, model, ustawienia, run_id, seed testowy, scenę, wariant banku, liczbę prób i błędów, p50/p95/p99/max w ms, klatki spóźnione, szczyt pamięci MiB i rozmiar instalacji w bajtach. Zaznacz, które pomiary są niedostępne. W przypadku regresji dołącz kroki reprodukcji oraz porównanie z ostatnim dobrym buildem. Zielony eksport APK nie potwierdza tych budżetów.
