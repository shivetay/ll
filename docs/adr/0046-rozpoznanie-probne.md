# ADR 0046 · Szkic rozpoznania na tablicy próbnej

## Kontekst

W części 15 [LL-041](https://github.com/shivetay/ll/issues/41) sprawdzamy na Androidzie, co można zaplanować na podstawie [wiedzy gracza](0033-swiat-lokacji.md). [Tablica próbna](0045-tablica-probna.md) zawiera 15 ofert. Żadna z nich nie zajmuje miejsca umowy głównej.

## Decyzja

[Generator](../../game/solver/trial_scout.gd) przygotowuje przed eksportem cel i wejścia wskazane przez klienta, a także wynik przykładowego zwiadu. Świat przekazany przez walidator może zawierać tylko fakt o bramie. Dyżur ustalamy według tej samej mapy i obsady dnia wizyty, z czasem uzyskania wiedzy równym końcowi zwiadu. Zapisujemy tylko rolę i pierwszy blok pracy jednej osoby. Godziny opisują obserwację, nie gwarantują jej obecności po zakończeniu zwiadu.

[Widok](../../game/debug_board/recon.gd) wybiera dane ważne w danej minucie. [Szkic](../../game/debug_board/sketch.gd) używa stałej siatki A–H i 1–3. Jedna kratka wskazuje strefę. Puste pole niczego nie mówi o dostępności przejścia. Nie dostosowujemy kadru do odkrywanej bramy. APK debug zawiera wyniki obu etapów próby, bez pełnej geometrii, ziaren, ścieżek, pozostałych dyżurów ani narzędzi autora. Wydanie Release wyklucza cały podgląd.

## Sprawdzenie

Wybierz **Kryjówka → Tablica próbna → Magazyn → Rozpoznanie**.

| Chwila w próbie | Widok |
|---|---|
| Dzień 1, 21:00 | Cel D2, wejścia A1 i E2, bez dyżuru |
| Dzień 2, 09:00 | Po 12 godzinach dodatkowe wejście B3 i pierwszy blok pracy kwatermistrza |
| Dzień 3, 05:00 | Dyżur wygasł, B3 pozostaje |
| Dzień 3, 09:00 | Zniknęło B3, pozostały informacje klienta |

„Powtórz próbę” przywraca pierwszy widok. Powrót ekranowy i systemowy prowadzą do wybranej karty. Kolejne otwarcie rozpoznania zaczyna od szkicu klienta, chyba że oferta ma [niepusty plan stref](0047-plan-stref.md). Próba nie zmienia czasu, portfela, umów ani zapisu profilu. Etap zapisany razem z planem pozostaje w pamięci otwartej kryjówki.

[Testy danych](../../game/tests/gut/test_trial_scout.gd) obejmują zmianę dnia, granice minutowe i niejawne fakty. [Testy ekranu](../../game/tests/gut/test_trial_recon.gd) obejmują 15 ofert w PL i EN, powrót, uszkodzone dane, stan i rewizję profilu. Planowanie, wykonanie i trwałe rozpoznanie rzeczywistej umowy pozostają poza tym zakresem.

## Kontrola spójności po review #156

Generator porównuje cel i wejścia klienta z odtworzonym układem oraz sprawdza rodzinę i K. Do karty dodaje identyfikator wyliczony z ziarna zlecenia i podpisu mapy. Surowe ziarno i geometria pozostają poza APK. Suma kontrolna obejmuje pozycję zestawu, poziom, rozgłos i uporządkowane karty razem z identyfikatorami oraz szkicami. Służy do wykrywania niespójności danych. CI dodatkowo odtwarza wszystkie przykłady z generatora.

Podgląd ma nazwy wszystkich 36 ról po polsku i angielsku. Każdy odczyt zwraca niezależną kopię widocznych punktów i godzin. [Testy regresji](../../game/tests/gut/test_trial_integrity.gd) obejmują pięć alternatywnych obsad, podmianę szkicu, zmianę godzin, niezgodność z mapą i modyfikację zagnieżdżonych tablic.
