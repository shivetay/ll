# 17. Diagnostyka deweloperska

[Plan produkcji](README.md) · [GDD 3.0](../start/01-gdd.md)

LL-005, 007, 010, 012, 022, 025, 030, 066, 067. Projekt lokalnego narzędzia dla testowego buildu. W wydaniu użytkowym wyklucz scenę, komendy i skróty z eksportu. Diagnostyka nie wymaga konta, serwera ani wysyłania logów. Pracuje na syntetycznej kopii w odrębnym katalogu. Nigdy nie otwiera do zapisu aktywnego profilu.

## Panele i zakres uprawnień

| Panel | Odczyt | Dozwolona operacja w kopii |
|---|---|---|
| Sesja | Commit, wersje schematu, treści, generatora i sim, architektura, identyfikator testu | Otwórz M0, utwórz wariant, przywróć bazę |
| Zegary | Minuty świata, tik i faza, pozycja licznika i kursora | Przesuń o tik, do zdarzenia albo do końca wizyty. Kalendarz przez legalną komendę. |
| Losowanie | Seed, domena, ID testu, liczba pobrań, skrót strumienia | Nowe ziarno tworzy nową sesję. Powtórzenie nie zmienia źródła. |
| Wiedza | Dwa wyraźnie opisane panele autor i gracz | Zmień tylko sekret, zestaw dostępne karty i prognozę. Nie udostępniaj pełnego modelu drzewu UI gracza. |
| Zdarzenia | tick, phase, seq, typ, poprzednik, skutek i skrót | Przejdź do pierwszej różnicy, pokaż 5 wcześniejszych i późniejszych zdarzeń |
| Gospodarka | Kwoty przed i po, prawa, rezerwacje, numer operacji | Ponów syntetyczny odbiór z tym samym ID, sprawdź saldo |
| Zapis | Generacja, rewizja, manifest, status kopii | Symuluj błąd zapisu w wybranym punkcie jednorazowo. Restart w tej samej kopii. |
| Wydajność | Czas głównego wątku, rysowanie, bufor audio, pamięć, kolejka | Rozpocznij i zakończ serię, eksportuj lokalne zestawienie |

## Procedura odtworzenia

1. Wybierz [m0.json](../../game/data/castles/m0.json), zaznacz B, przypnij wersje i uruchom dwukrotnie. Panel porównuje skrót danych wejściowych i śladu. Różne wejścia oznacz jako nieporównywalne.
2. Przy różnicy porównaj kolejno katalog, wygenerowaną geometrię, harmonogram, wiedzę, działania i wypłatę. Znajdź pierwszą różnicę w kolejności przebiegu, także przy brakującym końcu. Nie zakładaj, że późniejsze stany nigdy się nie zrównają.
3. Zamroź pozycję i odtwórz poprzedni punkt kontrolny. Przewijanie wykonuje odczyt. Ręczna zmiana wartości wymaga nowej kopii oznaczonej „zmodyfikowane”. Wyniki takiej kopii nie zastępują danych wzorcowych CI.
4. Przy wolnej prognozie wykonaj dwie edycje i przełącz bohatera. Zapisz czas anulowania oraz liczbę odrzuconych odpowiedzi. Wynik obcej sesji nie może zmienić fokusu ani kosztu.

## Eksport i kontrola

Proponowany bufor 2048 wpisów. Po przepełnieniu zapisuj licznik pominiętych i znacznik niepełnego śladu. Diagnostyka różnic korzysta z osobnego kompletnego śladu testowego. Do zestawienia CSV dopuszczaj tylko build, platformę, wersje, case_id, seed testowy, tick, fazę, kod i liczby. Bez nazw użytkownika, pełnego zapisu, ścieżek lokalnych i tokenów. Do zgłoszenia załącz syntetyczny przypadek, oczekiwany wynik i pierwszy rozbieżny krok.

Próby odbioru obejmują porównanie kopii przed i po próbie, zamknięcie panelu podczas obliczeń, sprawdzenie katalogów po restarcie i potwierdzenie braku sceny diagnostycznej w wydaniu. Pomiar końcowy czasu wykonuj z panelem wyłączonym.
