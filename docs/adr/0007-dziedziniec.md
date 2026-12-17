# 0007 · Dziedziniec w M1

## Kontekst

[LL-020](https://github.com/shivetay/ll/issues/20) rozszerza symulację zamku o psa, wiatr i cywilów. Właściciel potwierdził grywalny wariant M1, efekt A21 wyłącznie w symulacji i testach oraz pozostawienie przebrań na później. To rozstrzyga różnicę między pierwotnym opisem #20 a zakresem 1.0 w backlogu.

## Decyzja

- W notatniku rozpoznania gracz może włączyć Dziedziniec albo wrócić do prostego zamku. Potwierdzenie zmienia wersję wiedzy i opcjonalne pole `location.courtyard = 1` w jednej operacji. Zachowuje szkic, zwiad, czas i saldo. W trakcie skoku i w raporcie wybór jest zablokowany. Nowa próba zaczyna się w prostym zamku.
- Wariant wymaga zabezpieczeń LL-019 i okna 1800 s. Starsze zapisy bez znacznika działają na swoich zasadach. Zwiad zamku ujawnia kierunek wiatru dla wybranej minuty. Zmiana wariantu nie usuwa wyniku zwiadu.
- Na każdym przebytym polu zostaje zapach 1000. Profil testowy odejmuje 20 na minutę gry. Model obsługuje podwójny zanik w deszczu i wyzerowanie w wodzie. Na mapie M1 obowiązuje suchy teren. Pogoda dekoracyjna telefonu nie zmienia symulacji.
- Pies sprawdza trop co 5 s. Z wiatrem wykrywa źródło w zasięgu 4 pól w głównym stożku bez zasłaniających ścian. Poza stożkiem wybiera sąsiednie pole z silniejszym śladem. Początek tropienia wywołuje szczeknięcie 800/1000 i co najmniej alarm 1. A21 zawiesza reakcję jednego psa na 600 s. Talia pozostaje A01–A14.
- Wiatr w tym profilu odwraca się co 10 minut, pierwszy raz minutę po starcie domyślnej próby. To umożliwia porównanie obu kierunków dostępnym przełącznikiem godziny.
- Służąca, pisarz N20 i dozorczyni N23 mają osobne identyfikatory, zajęcia i pamięć. Po przerwie idą do aktualnego celu. Spotkanie wymaga obecności obu osób przy biurku. Dozorczyni sprawdza widoczne przybycie od południa. Cywile mogą wołać straż. Kontakt z nimi nie powoduje schwytania.
- Warta pełniąca rolę N22 otrzymuje w następnym tiku miejsce, czas i źródło relacji. Sprawdza zgłoszone miejsce lub źródło usłyszanego szczekania. Pościg wymaga własnego rozpoznania. Straż i cywile mogą zauważyć A13 przez cały czas zabierania księgi. Każdy świadek reaguje raz na próbę. Równoczesny hałas linki nie odwołuje sprawdzenia zgłoszenia. Raport i powtórka korzystają z publicznych sygnałów. Prywatne obserwacje i współrzędne aktorów pozostają w śladzie wykonania.

## Alternatywy i skutki

Dodanie obsady do każdej mapy zmieniłoby wyniki starszych prób. Osobna kopia zamku wymagałaby utrzymywania dwóch wersji tej samej geometrii. Opcjonalny profil pozwala porównać ten sam plan na obu mapach. Zmiana harmonogramu w przyszłości wymaga zachowania wersji profilu dla rozpoczętych wizyt. Echa miasta, wyposażenie mechanika i przebrania pozostają w osobnych zadaniach.

## Odbiór na Androidzie

1. Wejdź w **Rozpoznanie → Wybierz dziedziniec → Potwierdź**. Otwórz planer. Przed zwiadem kierunek jest nieznany. Próba nie ujawnia obsady.
2. Wróć do rozpoznania. Wybierz **Zwiad → Sprawdź zwiad → Potwierdź**. Otwórz planer i zmień 09:00 na 09:01. O 09:00 wiatr wieje na wschód, a o 09:01 na zachód.
3. Wróć do 09:00 i wykonaj zachodnią auto-trasę. W raporcie i powtórce sprawdź szczeknięcie w 5 s, wołanie w 16 s i zgłoszenie w 17 s. Straż rozpoznaje kradzież w 25 s. Przy postawie ostrożnej następuje odwrót w 26 s z alarmem 2. Po restarcie raport powinien pozostać taki sam.
4. W kolejnej próbie wybierz Dziedziniec i wejście południowe. Sprawdź wołanie dozorczyni przy wejściu i linkę w 1 s. W prostym zamku przy tej samej trasie pozostaje linka.
5. Aby sprawdzić udany skok, wybierz nową próbę na Dziedzińcu, zachód i start minutę później. Przed ruchem do stołu dodaj ruch do dzwonu i A05. Po dojściu do księgi, przed A13, wstaw 30 s czekania. Złodziej powinien dostarczyć księgę w 136 s.
