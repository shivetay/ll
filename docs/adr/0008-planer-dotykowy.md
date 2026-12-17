# ADR 0008 · Planer dotykowy i obchód w M1

## Kontekst

W obu wariantach zamku można zaplanować jeden skok. Kontrakt trwa 48 godzin, wizyta z powrotem zajmuje dobę, a na akcje w zamku przypada 1800 s. Dotychczas warta zaczynała się przy wejściu. Przesunięcie startu nie zmieniało pozycji straży.

## Decyzja

Nowe scenariusze M1 zapisują `location.patrol_version = 1`. [Zegar obchodu](../../game/data/patrol_clock.gd) wyznacza zmianę warty i pozycje straży z minuty świata oraz tiku wizyty. Parametry robocze dla M1 to zmiana co 30 minut o :01 i :31 oraz cykl 160 s. Strażnik rusza z posterunku, po 80 s jest przy dzwonie lub księdze, po 90 s przy stole lub bramie, po 100 s wraca na poprzednie pole, po 110 s na posterunek. Alarm, pościg i sprawdzanie miejsca mogą zmienić przebieg obchodu. Powrót na trasę odbywa się po jednym polu.

Po zwiadzie planer porównuje dostępne punkty obchodu z polami każdego kroku, także pośrednimi podczas biegu. Pierwsze możliwe spotkanie w kroku oznacza ostrzeżenie. Próba nadal korzysta tylko z wiedzy gracza. Czas na osi uwzględnia modyfikatory kart. F oznacza zmęczenie przed i po planowanym skoku. Planer pilnuje powrotu przed upływem terminu lub dokładnie w terminie.

Szkic zachowuje punkt, krok, stronę osi i talii, rozmiar tekstu listy, godzinę, akcje i plan B. Historia cofania i ponawiania obejmuje 64 edycje w otwartym planerze. Zmiana planu po cofnięciu usuwa gałąź ponawiania.

## Alternatywy i konsekwencje

Oddzielny zegar w UI groził rozbieżnością z kartami A01, A02, A05 i wykonaniem. Migracja warty podczas wczytywania zmieniłaby przebieg już zapisanej wizyty. Dlatego M0 i scenariusze bez znacznika zachowują poprzedni harmonogram. Aby zobaczyć obchód, zacznij nowy scenariusz M1. LL-014 pozostaje otwarte. Obsługa wielu kontraktów, rozgłosu i magazynu należy do dalszych systemów.

## Kontrola na Androidzie

1. Włącz nowy scenariusz w Rozpoznaniu. Przed zwiadem trasa powinna być nieznana. Powtórz kontrolę dla dziedzińca.
2. Wykonaj domyślny zwiad. Wybierz godzinę 10:00 zamiast 09:00. Przy automatycznej trasie z zachodu sprawdź dzwon w 2 s i stół w 10 s na liście kroków. Cofnij i ponów.
3. Dotknij stołu. Sprawdź trzy karty, przesunięcie, obie strzałki, anulowanie karty i plan B. Zwiń talię, powiększ tekst listy i wybierz krok.
4. Sprawdź odczyt przycisków przez TalkBack w PL i EN, zasięg kciuka przy wycięciu ekranu oraz czy jedno dotknięcie wykonuje jedną operację.
5. Wyślij aplikację do tła po zmianie strony talii, wróć po zamknięciu procesu i porównaj szkic. Wykonaj próbę. Dopiero rzeczywisty skok rozlicza czas i zasoby.
