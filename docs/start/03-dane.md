# 03. Słownik danych • LL-006, 007, 010, 015, 033, 035, 038, 055

[Wejście wzorcowe M0](../../game/data/castles/m0.json) · [Oczekiwane wyniki](06-prototyp.md) · [Format zapisu](04-zapis.md)

Projekt kontraktów danych. Plik M0 to jawny przykład dla autora testu. Nigdy nie przekazywać go w całości planerowi. Nie jest zapisem obecnej wersji gry. Katalogi [kart](../solo/Lockpick-Lords-karty-akcji.json), [obiektów](../solo/Lockpick-Lords-obiekty.json) i [prefabów](../solo/Lockpick-Lords-prefaby.json) są źródłami autorskimi. Import mapuje opis na reguły. Tekstu „do zdarzenia” nie interpretować jako liczby sekund.

## Słownik i wersje

- ID to stały łańcuch ASCII 1–64 znaków z liter, cyfr, kropki, myślnika i podkreślenia. Rozróżniaj wielkość liter, np. A14. Unikalność w obrębie typu i paczki. Identyfikator egzemplarza unikalny w profilu także po zużyciu. Nazwy ekranowe po kluczu lokalizacji. Imię gracza jest osobnym tekstem.
- Poniżej n oznacza liczbę całkowitą 0–2147483647, i liczbę ze znakiem w przedziale ±2147483647, q współczynnik 0–1000, b wartość logiczną, s tekst UTF-8, ref identyfikator wskazanego typu, [] uporządkowaną listę, ? dopuszczalne null. Pola obowiązkowe, chyba że podano wyjątek. Nowe listy startują puste. Rewizja od 1 rośnie przy zatwierdzeniu zmiany. Odrzuć przepełnienie przed publikacją.
- Waluta w całych jednostkach, masa w gramach, czas świata w minutach od D1 05.00, t w sekundach od wejścia, przedziały półotwarte. Współczynniki ×1000, działania pośrednie int64 z kontrolą zakresu. Dla kosztu czasu zaokrąglaj w górę na końcu, dodatnie części nagrody w dół. Reguła konkretnego przedmiotu może nadpisać sposób zaokrąglenia w wersji katalogu. Nigdy nie mnożyć ponownie wyniku po wczytaniu.
- schema określa kształt dokumentu danego rodzaju, content wersję definicji, generator wersję budowy świata, sim wersję reguł i kolejności faz. Przypnij wszystkie przy starcie wizyty. Ręczna mapa M0 pomija generator. Seed i stan PCG to 16 małych cyfr szesnastkowych, zachowaj bity wiodące. Nie przenoś ich przez float.
- Skrót porównawczy SHA-256 licz z UTF-8 zwartego JSON bez BOM oraz końcowego LF. Posortuj klucze rosnąco po bajtach UTF-8, liczby dziesiętne bez zer wiodących, bez ułamków. Zachowaj kolejność tablic, zbiory wcześniej sortuj po ID. Cudzysłów i odwrotny ukośnik poprzedzaj odwrotnym ukośnikiem, znaki kontrolne koduj jako małe ucieczki Unicode o czterech cyfrach. Bez dodatkowego kodowania polskich liter. Odrzuć powtórzone klucze przed utworzeniem słownika. Pomijaj tylko własną sumę koperty. Ślad symulacji nie zawiera czasu urządzenia, języka, animacji ani nazwy gracza.

## Definicje treści

Każdy wiersz definicji ma id i name_key:s. Paczka wyznacza wersję. Wymagania są listą porównań z dozwolonego katalogu pól, zamkniętym operatorem i typowaną wartością. Brak skryptów i ścieżek do plików w danych wejściowych.

| Model | Pola poza wspólnymi | Warunek |
|---|---|---|
| Skill | path:ref, rank:n, pu:n, gold:n, requires:ref[], effects:ref[] | Rangi 1–6, dla rangi II–VI wymagany poprzedni stopień tej samej ścieżki, brak cykli |
| Effect | stat:ref, mode:add/mul/cap, value:i, group:ref, duration:n, unit:tick/minute/visit | Jawna grupa kumulacji i jednostka, trwałe efekty osobnym typem |
| Item | kind:ref, slot:ref?, rarity:ref, mass_g:n, stack:n, durability:n?, buy:n?, sell:n?, effects:ref[] | stack ≥1, trwały sprzęt pojedynczy. null ceny wyłącza transakcję |
| Recipe | station:ref, tier:n, inputs:[item,qty][], outputs:[item,qty][], minutes:n, gold:n | Dodatnie ilości, dostępny poziom, test cyklu darmowego zysku |
| Building | levels:[tier,cost,minutes,requirements,unlocks][], services:ref[] | Poziomy ciągłe od 1. Stan 0 oznacza brak pomieszczenia |
| NPC | role:ref, portrait:ref, shifts:[start,end,point][], services:ref[], dialogue:ref | Bloki bez nakładania dla jednej osoby, jawne zastępstwo albo niedostępność |
| Prefab | width:n, height:n, cells:s[], sockets:[side,offset,type][], tags:ref[] | Rozmiar dodatni, gniazda zgodne po obrocie |
| WorldObject | kind:ref, footprint:[x,y][], states:ref[], actions:ref[] | Każdy punkt interakcji osiągalny, znany stan startowy |
| Action | target_kind:ref, duration_s:n, cost:[resource,qty][], test:ref?, success:ref[], failure:ref[], cue:ref | Koszt pobierany w jednej wskazanej fazie. Brak testu oznacza rozstrzygnięcie warunkiem |

## Stan instancji

Każda zmienna agregacja ma właściciela, id i rewizję. Rekordy zagnieżdżone dziedziczą rewizję rodzica. Dane pochodne można odbudować. Wydatki oraz historyczne ceny przechowuj trwale.

| Model | Minimalny zapis | Zasada |
|---|---|---|
| PlayerProfile | name:s, appearance:ref[], level:n, xp:n, gold:n, gems:n, skill_points:n, reputation:n, heat:n, fatigue:n, ranks:n[9], tutorial:ref | level ≥1, rangi 0–6, heat i fatigue 0–100. gems zachowuje zgodność starego profilu |
| CharacterStats | base:map(stat,i), modifiers:[source,effect,expiry][], rules:ref | Wyprowadź wynik z wyposażenia i efektów. Zachowaj wartości wejścia wizyty |
| ItemInstance | item:ref, qty:n, condition:n?, origin:ref, owner:ref, reserved_by:ref? | 1..stack, stan ≤ maksimum, jedno miejsce przechowania |
| Inventory | warehouse:ref[], bag:ref[], slots:map(slot,ref), purse:n, reserved_gold:n | Łączne rezerwacje ≤ saldo, brak powtórzeń egzemplarzy |
| Relationship | npc:ref, trust:i, flags:ref[], promises:ref[], memory:ref[] | Sprawdź progi z katalogu, zdarzenie źródłowe nalicz raz |
| Contract | offer:ref, location:ref, state:ref, deadline_min:n, stages:[goal,weight,status][], reward:record, reservations:ref[] | Jedna aktywna umowa główna, suma wag 1000, ceny zamrożone po przyjęciu |
| Location | blueprint:ref, grid:s[], points:map(id,xy), entries:ref[], exits:ref[], objects:record[], actors:record[], window_s:[n,n] | Rozróżnij pełny świat i projekcję. Cel musi wskazywać istniejący obiekt |
| Knowledge | location:ref, facts:[id,target,source,confidence,observed_min,expires_min][], discovered:ref[] | q nie oznacza prawdy. Przy wygaśnięciu zachowaj wpis historyczny |
| HeistPlan | contract:ref, profile:ref, entry:ref, start_min:n, steps:[id,action,target,params][], fallback:ref?, inputs:map(id,rev) | Krok końcowy prowadzi do wyjścia. Waliduj pętle i dostępność na projekcji |
| SimulationResult | visit:ref, outcome:ref, tick:n, delta:record, rights:ref[], trace_hash:s, versions:record | Jeden wynik na wizytę, oddziel uprawnienie od wypłaty |
| ReplayEvent | visit:ref, tick:n, phase:n, seq:n, actor:ref?, type:ref, cause:ref?, visible:b, payload:record | Porządek tick, phase, seq. Przyczyna wcześniejsza. Dla UI filtruj również odnośniki |
| Hideout | rooms:[building,tier,status,end_min][], jobs:ref[], plots:ref[], research:ref[] | Zakończenie pracy ma ID i daje pojedynczą partię |
| WorldState | minute:n, streams:record[], districts:record[], npc:record[], weather:ref, prices:record[], offers:ref[], events:ref[] | Kolejkę porządkuj po terminie, priorytecie i ID |
| SaveGame | header, profile, world, inventory, relations, hideout, contracts, knowledge, drafts, visits, ledger, mailbox | Koperta i cykl życia w 04. Dane ustawień oddzielne |

## Adapter testowy m0.1

Próbka ogranicza powyższy model do jednej lokacji, jednej umowy, pojedynczego wyjścia i jednego gracza. Brak ekonomii trwałej, ekwipunek pusty, rangi zerowe, jeden etap o wadze 1000. Punkt to para [x,y]. Komórka # jest ścianą, kropka podłogą, ? niewiedzą. blocked dotyczy ruchu gracza w pełnej mapie. Zbiór dostępny planerowi wyprowadź tylko z widocznych kropek i jawnych obiektów desk i ledger. Ukryte współrzędne, etykiety, lista blocked i straż pozostają w wykonaniu. Fakty obserwowane w minucie 960. Kroki [czasownik,cel] otrzymują numer od 1. move kosztuje na krawędź, pozostałe na krok. wait przyjmuje dodatnią liczbę sekund. Wszystkie czasy są testowe. Przykład B i modyfikacje opisuje 06.

## Walidacja LL-006

Najpierw ogranicz rozmiar i głębokość przed odczytem (propozycja dla M0 256 KiB i 16 poziomów). Weryfikuj składnię, wersję, typ i pola, następnie indeks ID, klucze obce, zakresy, geometrię, zależności oraz wykonalność. Zbierz błędy w kolejności ścieżki JSON Pointer i kodu. W logu autorskim podaj plik, ścieżkę, kod i oczekiwany typ. Użytkownik dostaje klucz PL/EN bez tajnych współrzędnych.

| Zmień względem m0.json | Pierwsza oczekiwana diagnoza dla pola |
|---|---|
| /contract/goal na missing | REF_UNKNOWN, typ WorldObject |
| /location/points/west na [0,0] | POINT_ON_WALL |
| /location/objects/1/id na desk | DUPLICATE_ID |
| /plan/steps/0/1 na tower | TARGET_UNAVAILABLE identyczne jak dla nieznanego punktu |
| /knowledge/facts/0/confidence na 1001 | RANGE_Q |
| /profile/gold na −1 | RANGE_N |
| /seed na liczbę 42 | SEED_FORMAT |
| /contract/window_s na [180,180] | EMPTY_WINDOW |
| /schema na 99 | UNSUPPORTED_SCHEMA, bez częściowego importu |

W CI przejść od poprawnej paczki przez każdą izolowaną mutację do ponownego importu oryginału. Błędna paczka nie zastępuje poprzedniej. Nowy katalog migruje referencje według jawnej tabeli ID. Nie dobierać zamienników po podobnej nazwie.

### Uruchomienie M0.1

Z katalogu repozytorium uruchom `scripts/ci/test-godot.sh`. Gra i testy korzystają z jednego
[pliku m0.json](../../game/data/castles/m0.json). Zestawy `test_scenario_*.gd`
sprawdzają składnię, import i wykonalność planu na widocznej mapie.

[Importer](../../game/sim/input/scenario_import.gd) przyjmuje ścieżkę przez
`import_file(path)` lub tekst przez `import_text(source, file)`. Pusta lista
oznacza sukces. Import zatrzymuje się po pierwszym niepoprawnym etapie.
Diagnozy autora zawierają `file`, `path`, `code` i `expected`. Interfejs
korzysta tylko z `player_error_key` (`SCENARIO_INVALID` albo pusty tekst).
`snapshot()` zwraca niezależną kopię ostatniej poprawnej paczki do wykonania.
Przed pierwszym udanym importem zwraca pusty słownik.

Adapter przyjmuje wersje schema 1, content m0.1 i sim 1. Obowiązuje limit
256 KiB i 16 zagnieżdżonych kontenerów. Liczby zapisuj jako całkowite bez
wykładnika. Nowe wersje wymagają jawnej obsługi. Import działa w pamięci
i pozostawia zapis gracza bez zmian.
