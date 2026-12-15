# 32. Panel diagnostyczny w grze

[Plan wydania](README.md) · LL-012, LL-015, LL-024, LL-025, LL-030, LL-052, LL-059, LL-066, LL-067

Rozwinięcie [narzędzi 17](../produkcja/17-diagnostyka.md). Projekt ma dwa odbiorniki danych. Wewnętrzny inspektor działa tylko na syntetycznej sesji testowej. Gracz ma dostęp do ograniczonej karty pomocy 51 oraz szczegółów błędu 54. Wydanie sklepu nie zawiera scen sterowania symulacją, ich skrótów ani ukrytego menu odblokowywanego gestem.

## Układ w kompilacji deweloperskiej

Na poziomym ekranie nagłówek TEST z wersją i aktywną kopią. Z lewej lista kart, pośrodku wartości, na dole działania. Na małym ekranie jeden panel naraz. Stan otwarty nie zmienia minut świata. Wejście podczas obliczeń pokazuje ostatnią kompletną próbkę. Nie blokuj głównego wątku na pobranie danych.

| Karta | Dane do odczytu | Akcja testera |
|---|---|---|
| Build | Commit, preset, silnik, pakiet, kod, wersje danych i język | Porównaj z manifestem wydania |
| Sesja | Profil syntetyczny, rodzaj zegara, rewizja, stan zapisu | Przywróć osobną bazę M0, utwórz wariant |
| Skok | Wersja planu, numer żądania, tik, faza, przyczyna, skrót | Przejdź do różnicy, porównaj A i B |
| Zapis | Manifest, status kopii, numer operacji, saldo przed i po | Przerwij jedną publikację w kopii i wznów |
| Płynność | Czas klatki, pamięć, aktualnie zajęte głosy, liczba scen | Rozpocznij serię, oznacz fragment, zapisz podsumowanie |
| Treść | ID brakującego zasobu i lokalizacji, wersja importu | Wskaż rekord katalogu poza sesją gracza |

Propozycja próbkowania wykresu co 500 ms z buforem ostatnich 60 s. Przy przepełnieniu zaznacz brak początku. Do końcowych pomiarów wyłącz nakładkę, a próbki czasu klatek zachowaj oddzielnie. Pełny ślad testowy nie może zależeć od tego bufora.

## Bezpieczna karta gracza

„Pomoc → Informacje o wersji” zawiera nazwę wersji, kod, język, ogólny kod problemu, numer ekranu i stan operacji „zapisano / wymaga sprawdzenia”. Akcje „Wróć”, „Skopiuj opis” i „Jak zgłosić problem”. Przed kopiowaniem pokaż dokładny tekst. Bez seedów, danych światów, nazw postaci, identyfikatorów urządzeń, salda, logów i adresów plików. W 07 pokaż wyłącznie bezpieczne informacje bez wyniku wizyty. Brak automatycznej wysyłki. Zmiana języka i profilu usuwa poprzedni podgląd.

Odbiór wymaga porównania zawartości paczek, próby uruchomienia gry bez sieci, braku skrótów testowych w RC, porównania tekstu przed i po skopiowaniu oraz niezmienionego stanu świata po zamknięciu panelu. Procedura raportowania w [39](39-bledy.md).
