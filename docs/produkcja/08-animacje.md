# 08. Animacje i synchronizacja

[Plan produkcji](README.md) · [GDD 3.0](../start/01-gdd.md)

LL-014, 017, 024, 025, 026, 039. Zdarzenie ze [śladu](../solo/Lockpick-Lords-symulacja-skoku.md) określa pozycję i skutek. Wyświetlenie klatki nigdy nie wywołuje komendy gry. Warstwy ciała, stroju, sakwy i cienia korzystają ze wspólnej kotwicy stóp. Klatki w tabeli liczymy od 1.

| Stan | Klatki / kl./s | Zdarzenie i przejście |
|---|---|---|
| Spoczynek | 8 / 4 | Pętla oddechu 2 s, stopa nieruchoma. Polecenie przerywa od razu. |
| Chód | 8 / 8 | Kontakt 1 i 5, przeniesienie ciężaru 3 i 7. Na zakręcie ustaw kierunek przed następnym krokiem. |
| Skradanie | 8 / 6 | Krótszy krok, bark przed peleryną. Wysokość ciała zmienia się bez przesunięcia kotwicy. |
| Sięganie | 8 / 8 | Podejście 1–3, kontakt 4–5, wycofanie 6–8. Stan przedmiotu z osobnego zdarzenia. |
| Obrót / przysiad / oglądanie | 4 / 6 / 8 klatek przy 8 kl./s | Ustaw wzrok, barki, stopy. Zakończ na kierunku zapisanym w śladzie. |
| Czytanie / pakowanie / rozmowa | 6 / 8 / 6 klatek przy 6 kl./s | Zapętl środek. Ostatnie dwie klatki dopiero przy zakończeniu. |
| Wyjście / przerwanie | 6 / 3 klatki przy 8 kl./s | Priorytet zakończenia ze śladu. Porzuć oczekujące gesty i powróć do pozycji docelowej. |

## Odtwarzacz

1. Pobierz jawne zdarzenia wizyty według tick, phase, seq. Zbuduj indeks po aktorze i punkty kontrolne co 30 s symulacji jako proponowany cache. Niewidoczny aktor nie ma portretu, podpisu ani kanału audio.
2. Przy wejściu w przedział [a,b) wybierz klip według typu, kierunku i stroju. Dla b>a postęp wynosi (t−a)/(b−a). Przy zerowym czasie zastosuj stan końcowy bez pętli. Dla ruchu interpoluj odcinki trasy, zaokrąglaj dopiero piksel wyświetlany. Nie przecinaj narożnika na skróty.
3. Dłuższy odcinek powtarza środek. Krótki zachowuje pozę startową, kontakt i koniec, o ile wystarcza klatek. Przy spadku FPS preferuj stan końcowy. Przerwanie przed kontaktem nie zostawia obrazu sukcesu. Koniec wizyty ma pierwszeństwo przed dekoracją.
4. Pauza zatrzymuje wszystkie zegary prezentacji wizyty. Po przewinięciu odtwórz migawkę sprzed kursora i zastosuj różnice do celu bez emisji historycznych sygnałów. Przy ponownym odtwarzaniu rozpatruj tylko nowo przekroczone znaczniki. Zmiana ×1/×2/×4/×8 zachowuje pozycję.
5. Ograniczony ruch wyłącza kołysanie, migotanie i ruch kamery. Pokazuj zmianę pola, symbol i opis. Przy ukrytym wyniku wolno animować neutralne tło licznika. Nie inicjuj animacji konkretnego przebiegu.

## Pozostałe warstwy

Twarz rozmówcy zmienia się dopiero po potwierdzonym wyborze. Priorytet ma reakcja, następnie zapamiętany nastrój i spokój. Historia korzysta z ekspresji wpisu. W kryjówce odróżnij bezczynność, pracę, gotowość i odbiór. Ponowne otwarcie gotowej pracowni nie powtarza gestu odebrania. Przebudowa podmienia zestaw warstw po publikacji rewizji. Pogoda zmienia wyłącznie warstwę tła i okna.

## Kontrola synchronizacji

Dla [B](../start/06-prototyp.md) sprawdź sekundę 39, 40, 60, 70 i 90. Pieczęć widoczna po 40, księga po 70, koniec w 90. Porównaj zwykłe odtworzenie i skok z 89 do 39, potem do 70. Oczekuj tego samego obrazu świata i zerowej zmiany salda. Przy braku klipu użyj pozy neutralnej oraz podpisu. Pełne przypisania kart zawiera [rejestr audio](audio.csv).
