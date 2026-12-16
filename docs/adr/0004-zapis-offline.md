# ADR 0004 · Publikacja lokalnej rewizji profilu

Przyjęte dla LL-015, 2026-12-16.

## Kontekst

Schemat 1 zawiera siedem liczników. Wizyta wymaga spójnego odtworzenia szkicu, wiedzy, wyniku i skutków po zakończeniu procesu. Android może przerwać aplikację bez powiadomienia.

## Decyzja

ProfileService otwiera jedną sesję. Trzy miejsca w indeksie wskazują niezależne ID i generacje. Boot prototypu otwiera miejsce 0. Pusty profil ma status techniczny. Migracja pozostałych zachowuje liczniki i wymaga późniejszego uzupełnienia tożsamości. Publikacja wpisu indeksu wraz ze skrótem źródła kończy migrację. Usunięcie najpierw zapisuje znacznik generacji. Uszkodzonego indeksu nie odbudowujemy przez skanowanie katalogów.

Jedna komenda zapisuje osobne dokumenty state, visits i ledger. Dopiero po ponownym odczycie plików i zachowaniu sprawdzonego poprzednika zmieniamy nazwę manifestu na current.json. Rozmiar i SHA-256 dotyczą bajtów części. Każda część zawiera ID profilu, generację i rewizję. Klucz operacji tworzą ID, generacja i numer sekwencyjny. Powtórzenie zwraca paragon. Zmieniona treść pod tym samym kluczem powoduje konflikt. Odbiór ma dodatkowo własne prawo.

Wizyta przechodzi przez trwały zamiar i osobną publikację wyniku. Tylko zamiar pozwala wznowić symulację z zamrożonej paczki. Po zatwierdzeniu odczytujemy raport. Archiwum przechowuje dziesięć ostatnich odwołań do śladów i pliki potrzebne poprzedniej rewizji. Błędny ślad wyłącza animację bez cofania rozliczenia.

## Rozważane opcje

Rozszerzenie v1 utrudniłoby odróżnienie pustego profilu od bohatera i zachowanie zgodności starej sumy. Oddzielne podmiany plików bez manifestu mogłyby połączyć stan portfela sprzed operacji z późniejszym raportem. Baza SQLite wymagałaby dodatkowej zależności.

## Konsekwencje

Przechowujemy dwie pełne rewizje. Limit pojedynczego dokumentu v2 wynosi 8 MiB. Dziennik i historia rosną wraz z liczbą operacji. Przed rozbudową kampanii trzeba zaplanować ich archiwizację. SHA-256 wykrywa uszkodzenia, nie uwierzytelnia lokalnych plików. Zakładamy jeden proces gry i synchroniczne zapisy. Testy przerwań na granicach operacji nie rozstrzygają trwałości po utracie zasilania na fizycznym urządzeniu.
