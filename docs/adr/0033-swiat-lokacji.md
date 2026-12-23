# ADR 0033 · Obsada i wiedza o lokacji w edytorze

## Kontekst

Druga część [LL-041](https://github.com/shivetay/ll/issues/41) rozszerza [generator map](0032-generator-map.md) o Targowisko, Gospodę, Magazyn, Dom cechowy, Dwór, Ratusz, Kantor, Pałac i Zamek. Zachowujemy układy rooms-2 dla Tawerny, Domu kupca i Warsztatu. K wybiera rozmiar i zakres obsady. Skuteczność planu na danym K wymaga późniejszego potwierdzenia przez bota.

## Decyzja

- [Katalog](../../scripts/ci/map_catalog.py) sprawdza meble i interakcje dla 48 prefabów oraz dane 36 archetypów z dokumentacji solo. Po zmianie źródeł uruchom `python3 scripts/ci/map_catalog.py --write`. Meble zajmują pola kolizji, interakcje mają osobne identyfikatory w obrębie strefy.
- [Obsada](../../game/sim/maps/world.gd) korzysta ze strumieni staff-1 zależnych od skrótu układu. Dwie obowiązkowe role mają pierwszeństwo. Tło ma tygodniowy cykl z krótką zmianą i dniem wolnym. Sześć archetypów może też odwiedzać wybrane strefy jako goście. Każda osoba ma własne stanowisko.
- [Harmonogram](../../game/sim/maps/schedule.gd) wylicza drogę od jawnego wejścia po kaflach. Stanowiska mogą kończyć drogę. W podglądzie przejście pola trwa 2 s. Zmiana zaczyna się z odchyleniem do 2 min i trwa 8 h z przerwą 30 min lub 4 h z przerwą 15 min. Przerwa odbywa się na stanowisku. Doba zaczyna się o 05.00. Osoby mogą mijać się na tym samym polu.
- Szkic gracza zawiera cel i znane wejścia. Przykładowy zwiad po 12 h ujawnia dodatkowe wejście na dobę i pierwszy blok pracy jednej osoby do zmiany dnia. Zmiana układu unieważnia obie informacje. To przykładowe źródło wiedzy w edytorze. Nie pobiera czasu ani pieniędzy z profilu.

## Sprawdzenie

W Godocie 4.6 otwórz **LL M1 → Generator map**. Wybierz Targowisko, K1, ziarno 0 i dzień 1. W widoku autora wybierz strefę stanowiska i przesuń suwak na czas dojścia. Porównaj pozycje NPC z godzinami pracy. Przełącz na szkic gracza i widok po zwiadzie. Sprawdź liczbę wejść i dostęp do informacji o zmianie. Powrót do autora zachowuje skrót układu.

## Konsekwencje

Generator pozostaje poza APK i AAB. Profile, M0 i M1 nie korzystają z nowych danych. Bot sprawdzający m.in. termin zwrotu kluczy, bank ziaren i grywalna tablica pozostają w #41.
