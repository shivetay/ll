# ADR 0009 · Prognoza i próba M1

## Kontekst

[LL-022](https://github.com/shivetay/ll/issues/22) obejmuje zamek i dziedziniec z harmonogramem LL-021. Planer ma odpowiadać na dotyk podczas oceny. Próba ma być powtarzalna, bez rozliczenia zasobów, bez odczytu ukrytego świata i bez ujawniania losowań wizyty.

## Decyzja

- [Kolejka](../../game/core/plan_forecast.gd) czeka 300 ms po ostatniej zmianie. Każde zadanie WorkerThreadPool dostaje osobną kopię wiedzy i planów. Oblicza jedną próbkę albo parę A/B. Edycja unieważnia wersję i zatrzymuje dalsze zlecanie jej próbek. Rozpoczęta para może dokończyć obliczenia, a kolejka odrzuca wynik.
- Wersja zależy od wejścia, czasu, kroków, planu B i migawki wiedzy, w tym F, znanych reguł i pasma rozgłosu. Wybór karty na osi, strona i rozmiar tekstu nie przelosowują prognozy. A zachowuje intencje do zamknięcia planera. Po zmianie oba plany są liczone na aktualnej wiedzy i tych samych numerach próbek. Jeśli A utraci ważność, panel wyświetla brak oceny.
- Pierwsze podsumowanie następuje po 8 przebiegach, końcowe po 16. Po przekroczeniu budżetu 2,5 s można zobaczyć wynik częściowy z faktyczną liczebnością. [Model](../../game/sim/plan/forecast.gd) używa osobnej domeny losowań preview. W prognozie i próbie licznik rzutów jest osobny dla każdej pary akcji i celu. Próba pokazuje próbkę 0 i zatrzymuje się na nieobsłużonym limicie A01, żeby wskazać błąd. Prognoza uwzględnia też odwrót. Zegar wykonuje wszystkie fazy, pomija kodowanie prywatnego śladu i zbiera trasę gracza.
- Model korzysta z jawnych pól, oświetlenia i potwierdzonej linki. Po zwiadzie uwzględnia poznany odcinek patrolu. Poza odcinkiem warta nie otrzymuje ukrytego stanowiska ani obserwacji. W wariancie dziedzińca ze znanym wiatrem model uwzględnia psa i cywilów z profilu M1. Przed zwiadem ocena schwytania jest niedostępna. Wskaźnik niepewności uwzględnia spór, wiedzę o strefach i dowody. Dla jedynego poziomu K1 przed zwiadem przyjęto roboczo minutę jako granicę krótkiej ekspozycji. Nie doliczamy kary procentowej.
- Sukces, schwytanie, spóźnienie i użycie planu B mają osobne liczniki. Przedział Wilsona 95% dotyczy sukcesu w modelu. Nawet 16/16 nie daje gwarancji. Panel pokazuje do trzech wpisów. Najpierw podaje przyczyny porażek, następnie wyzwalacze planu B i zagrożenia, także przy sukcesie. Każde zagrożenie liczy raz na przebieg przy pierwszym wystąpieniu. Pokazuje też sukcesy po uruchomieniu planu B, medianę, najpóźniejszy koniec i minimum pozostałych narzędzi.
- W planerze z harmonogramem M1 raport próby pozostaje w pamięci. Powrót zachowuje zaznaczenie i historię edycji. Zwykły autozapis szkicu pozostaje aktywny. M0, starsze scenariusze bez harmonogramu oraz istniejące zamiary i raporty zachowują dawną ścieżkę odczytu. Rzeczywista wizyta nadal korzysta z zapisu atomowego.

## Rozważane opcje i konsekwencje

Mnożenie szans kart pomija czas, odwrót i reakcje NPC. Kopiowanie całego zamku do prognozy grozi ujawnieniem sekretów. Wybrany model przyjmuje wyłącznie migawkę wiedzy. W efekcie rzeczywisty wynik może się różnić od prognozy. Pełne wyposażenie i przyszłe premie trafią do modelu wraz z ich systemami. Pomiary na komputerze nie potwierdzają wydajności słabego telefonu.

## Kontrola na Androidzie

1. W Rozpoznaniu otwórz nowy plan. Przed zwiadem sprawdź „Brak oceny” przy schwytaniu. Po domyślnym zwiadzie sprawdź ponownie obie wersje zamku.
2. Wybierz „Ocena planu”, zapamiętaj A, wróć i przesuń start z 09:00 na 10:00. Porównaj godziny i wyniki. Spróbuj wrócić w chwili przejścia z 8 do 16 próbek.
3. Szybko zmień wejście kilka razy. Wyniki poprzedniego wariantu powinny zniknąć od razu. Na słabszym telefonie zmierz czas od końca przerwy 300 ms do 8 próbek. Cel wynosi 2,5 s. Sprawdź płynność przewijania.
4. Uruchom próbę dwa razy, wracając do tego samego kroku. Porównaj zdarzenia i zasoby. Wyślij aplikację do tła. Po zamknięciu procesu powinien pozostać szkic, bez nowej wizyty i bez raportu próby.
