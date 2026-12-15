# 10. Produkcja dźwięku

[Plan produkcji](README.md) · [GDD 3.0](../start/01-gdd.md)

LL-024–026, 052, 057, 067. [Rejestr dźwięku](audio.csv) przypisuje 32 sygnały, 10 motywów oraz główny akcent każdej z 40 kart. ref_ms to długość referencji #89, dla muzyki 16 uderzeń przeliczone z BPM. Wersje produkcyjne mogą być dłuższe. Nie zapętlać pojedynczych uderzeń, kroków ani próbki S13.

## Sesja i priorytety

Master rozdziela Music oraz Effects. Pod Effects działają signal, ui, action, ambience. Dwa suwaki 0–100 i wyciszenie globalne. Napisy i wibracje mają własne flagi. Przy 0 całkowicie wyłącz sygnał. Zachowaj poziomy po wyciszeniu i zmianie sceny. Ustawienia odsłuchu nie modyfikują parametrów symulacji.

| Kolejność | Zastosowanie | Konflikt |
|---|---|---|
| 1 signal | Błąd S04, ujawniony cel S27, odmowa S26 | Jeden dominujący komunikat, muzyka −4 dB, powrót przez 350 ms |
| 2 ui | Potwierdzenie, ołówek, karta | S01 przy wyborze, przy wydatku czekaj na zapis. Zamiast sukcesu po odmowie tylko S04. |
| 3 action | Ruch i materiał, interakcje | Przy ×4/×8 łącz kroki aktora w oknie 300 ms. A03 wybiera S09/10/11 według podłoża. |
| 4 ambience | Miasto, dom, pogoda | Przy braku głosu wycisz najstarsze tło. Nie usuwaj napisu istotnego zdarzenia. |

Projekt dla słabego telefonu przewiduje osiem głosów efektów. Przepełnienie usuwa najstarszy głos najniższej ważności, jeśli nowy ma co najmniej tę samą ważność. Jedna operacja sprzedaży wielu pozycji uruchamia pojedynczy S07. W powtórce klucz stanowią sesja odtwarzania, przejście kursora, ID zdarzenia i warstwa. Przy skoku kursora odtwórz stan tła bez kolejki uderzeń. Na ekranie 07 wyłącz wszystkie sygnały przebiegu, również wibracje.

## Kompozycja i nagrania

- M01, M02 i M03 dzielą krótki motyw strunowy. W kryjówce zostaw oddech między frazami, w biednej dzielnicy niski burdon, na targu rytm odważników. M04 eksponuje drewno, M05 odpowiedzi smyczków, M06 niski rezonans podziemi.
- M07 to spokojny podkład planowania. M08 utrzymuje puls niezależny od sukcesu. M09 zostawia pogłos kamienia, M10 prowadzi do menu. Dla każdej pętli przygotuj 3–4 warianty po 16 taktów, wejście, wyjście i oddzielną warstwę otoczenia. Przy 4/4 i 60 BPM szesnaście taktów trwa 64 s.
- Panel nie restartuje utworu. Przy wejściu do wnętrza ścisz ulicę przez 400 ms. Zmiana dzielnicy na granicy taktu, przejście 1,5 s. Kolejna zmiana zastępuje oczekującą. Po powrocie z tła wznów tylko właściwe miejsce i bieżące ustawienia.
- Dla drewna, tkaniny i kroków nagraj po trzy warianty. Wybór kosmetyczny nie zużywa losowań rozgrywki. Dostarcz oryginał, licencję, ID, punkty pętli w próbkach i wersję miksu. Propozycja źródła WAV 48 kHz/24 bit, eksport krótkich efektów mono PCM 16 bit, muzyka OGG stereo. Porównać jakość oraz pamięć po imporcie.

## Odbiór

Przejść dwie granice każdej pętli w wyeksportowanym buildzie, sprawdzić trzaski i zanik końcówki. Zmierzyć szczyt sumy przy ośmiu głosach, proponowany zapas 1 dB poniżej pełnej skali. Porównać słuchawki i pojedynczy głośnik, tło Androida, ciszę, przejście 07 → raport oraz ponowne otwarcie raportu. Napisy w [słowniku](teksty.csv) muszą pozostać dostępne przy wyciszeniu.
