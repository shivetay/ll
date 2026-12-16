# 02. Projekt techniczny Godot • LL-002, 005–012, 015, 024–025

[Zakres](01-gdd.md) · [Dane](03-dane.md) · [Zapis](04-zapis.md)

Stan wyjściowy sprawdzaj w [project.godot](../../game/project.godot), [kodzie](../../game/core), [teście](../../game/tests/foundation.gd) i [workflow APK](../../.github/workflows/android-debug.yml). Poniższe nowe klasy, sceny i interfejsy są projektem do przeglądu.

## Uruchomienie i własność

Godot 4.6.x stable, GL Compatibility, 1280 × 720, poziomo, nearest. Workflow używa 4.6-stable. LL-002 porównuje dokładną wersję edytora i szablonów lokalnie oraz na runnerze, import z czystego klona, pobranie kontrolnego pliku LFS i start bez okien. Wersję i sumy artefaktów dołączyć do wyniku. Nie zmieniać silnika przy okazji importu.

| Istniejący autoload | Odpowiedzialność docelowa | Granica |
|---|---|---|
| EventBus | Po udanym zapisie publikuje typ, ID i rewizję | Słuchacz odświeża widok. Brak rozliczeń w sygnale. |
| GameClock | Zegar sekundowy obliczeń i przeliczanie jednostek | Kalendarz profilu zmienia komenda. FPS i data telefonu nie sterują ekonomią. |
| SaveService | Odczyt, walidacja koperty, zapis i odzysk | Bez przyznawania XP i interpretacji skutków |
| ProfileService | Otwarcie jednego profilu, obsługa sesji i komend | Jedyny punkt publikacji trwałego stanu profilu |
| PlatformServices | Adaptery lokalne, stan aplikacji i bezpieczne wartości przy odmowie | Rdzeń działa przy braku usług systemowych |

Proponowany SessionState jest obiektem należącym do ProfileService. Nie powielać profilu w nowym globalnym singletonie. Zamknięcie profilu unieważnia numer sesji, żądania, subskrypcje i pamięć podręczną projekcji. Instalacja współdzieli tylko preferencje. Boot ładuje preferencje i indeks zapisów, rozróżnia pusty profil techniczny, odzyskanie i błąd. Otwiera Shell po przygotowaniu tłumaczeń.

## Sceny i cykl życia

```text
Boot (obecny punkt startowy)
└── Shell
    ├── SceneHost      Hideout / City / Planner / Visit / Report
    ├── OverlayHost    arkusz szczegółów, wybór, decyzja
    ├── StatusLayer    komunikat, napisy dźwiękowe, stan zapisu
    └── AudioDirector  muzyka, otoczenie, efekty
Planner
├── MapView            TileMapLayer + markery w układzie świata
├── PlanPanel          kroki, dostępne karty, koszt
└── Timeline           oś i lista dostępna bez przeciągania
```

Router należy do Shell. Jeden aktywny ekran i stos lekkich rekordów powrotu. Przy wejściu wczytaj model widoku, podepnij sygnały, przywróć fokus po układzie. Przy wyjściu odłącz nasłuch, anuluj ładowanie i zwolnij scenę. Współrzędne kafli całkowite, początek u góry z lewej. Kamera przelicza dotyk na komórkę. Powtórka używa tej samej transformacji. Animacje czytają pozycje i czas ze śladu. Brak wpływu długości animacji na skutek.

## Granice modułów pod res://

| Katalog | Wejście → wyjście | Niedozwolona zależność |
|---|---|---|
| data, data/localization | Katalog wersji → zwalidowane definicje i klucze PL/EN | Teksty interfejsu jako ID |
| core | Komenda i stan → nowa rewizja albo błąd | Wywołanie widoku z zapisu |
| sim/recon | Jawne fakty → KnowledgeView z niepewnością | Dociąganie sekretu przy braku faktu |
| sim/plan | KnowledgeView i Draft → trasa, błędy, koszty, prognoza | Odczyt pełnego WorldState |
| sim/ai | Lokalna pamięć i obserwacja → zamiary NPC | Stan interfejsu lub myśli innych NPC |
| sim | Zamrożone wejście i ziarno → wynik, różnica i ślad | Sceny, pliki, zegar urządzenia, autoloady |
| procgen, solver | Parametry i seed → kandydat, świadectwo wykonalności lub kod odrzucenia | Modyfikowanie aktywnej umowy |
| meta | Wynik i reguły → zmiany ekonomii, relacji i uprawnień | Ponowne losowanie wyniku |
| ui, view | Projekcja → ekran, intencje użytkownika | Bezpośrednie zmiany stanu świata |

Typowany GDScript. Dane wczytaj i przekształć z Dictionary w sprawdzone obiekty na granicy. Obliczenia bez drzewa scen na lokalnych RefCounted. Definicje współdzielone tylko do odczytu. Do zadania w tle kopiuj zmienne kolekcje głęboko. Zwróć dane, aktualizuj drzewa scen na głównym wątku.

## Wywołania i współbieżność

1. Query(session, route, selection) zwraca model z rewizją i dozwolonymi komendami. Planer otrzymuje fizycznie oddzielną projekcję bez sekretnych pól. Brakująca komórka ma stan nieznany.
2. Validate(plan, knowledge, loadout) zwraca listę kodów z polem i krokiem. Błąd blokuje start, ostrzeżenie wymaga potwierdzenia. Cena i dostępność pobierane z bieżącej definicji, nigdy z etykiety UI.
3. Preview(request, revisions, projected_input) działa na kopii i oddzielnych strumieniach. Zmiana kroku unieważnia poprzednią prośbę. Przy odbiorze porównaj sesję, ID prośby, wersję planu, ekwipunek, czas i wiedzę. Odrzuć spóźniony wynik. Anulowanie nie zmienia świata.
4. Execute(op_id, expected_revision, command) przechodzi przez jedną kolejkę piszącą profilu. Sprawdź najpierw powtórzenie ID i zgodność treści, potem rewizję. Zwróć istniejący rezultat, konflikt albo zapisz zamiar. Drugi dotyk ma to samo ID. Trwałego wykonania nie anuluj przy zamknięciu ekranu.
5. Resolve(snapshot) wytwarza wynik. Apply(result) sprawdza właściciela wizyty i wersje, utrwala całość i emituje VisitCommitted. Do czasu odsłonięcia publikuj tylko identyfikator i pozostały czas. Ukryj również zmiany salda, powiadomienia i dźwięki zdradzające skutek.
6. Claim(right_id, op_id) atomowo zmienia portfel i stan prawa. Otwieranie raportu to zapytanie. Przy błędzie IO pozostaw ostatnią rewizję i udostępnij ponowienie tego samego ID.

## Determinizm i pomiar

Stosuj [siedem faz](../solo/Lockpick-Lords-symulacja-skoku.md) dla przedziałów [t,t+1). Kolejno ruch i granice, ukończenia, zmiany świata, obserwacje, wiedza i alarm, decyzje, zamiary. Koniec wizyty przerywa dalsze fazy. W ramach fazy zbierz zmiany ze wspólnej migawki, sortuj po priorytecie, ID aktora i numerze zdarzenia. W grafie przy równym koszcie porównaj oszacowanie, potem ID komórki. Nie polegaj na kolejności słownika.

Projekt LL-007 wykorzystuje istniejący PCG32. Klucz strumienia to wersja, domena (generator, harmonogram, próba, wykonanie), stabilny identyfikator aktora, rodzaj testu i numer wystąpienia. Koduj jako kanoniczną tablicę z rozdziału 03. Pierwsze 8 bajtów SHA-256 klucza w kolejności big endian po wyzerowaniu najstarszego bitu daje stream_id. Seed wejściowy osobno. Kosmetyka używa własnej domeny. Przechowuj pozycję strumienia lub odtwórz od migawki. Porównuj skrót pełnego śladu po fazie 7 oraz przy wyjściu terminalnym. Przy różnicy wskaż pierwszy tik i fazę. Próba A/B korzysta z tych samych numerów próbek.

## Odbiór techniczny

- LL-005 rozszerza istniejące testy fundamentów. Wybrano GUT 9.6.1 dla Godota 4.6. [Kontrolowany błąd zegara](https://github.com/shivetay/ll/actions/runs/49656795930) zablokował PR mimo zielonego APK. Import, Boot i test muszą mieć poprawny kod oraz log bez ERROR: i SCRIPT ERROR. Eksport sprawdzać z szablonami czystego runnera.
- LL-007 wymaga tych samych danych, wersji i skrótów na x86_64 oraz ARM64. LL-010 wymaga identycznego podglądu po zmianie wyłącznie tajnych danych. LL-012 uruchamia rdzeń bez UI. LL-015 przerywa zapis według macierzy 04.
- Cele LL-067 na słabym urządzeniu obejmują 30 FPS, próbę do 0,3 s, ocenę do 2,5 s i generację p95 do 1,5 s. Zmierzyć osobno import, obliczenia i rysowanie. Raportować model, wersję, liczbę próbek i zimny start. Najpierw redukować dekoracje. Nie zmieniać reguł symulacji w zależności od sprzętu.
- Diagnostyka lokalna zawiera kod, wersję i etap. Bez nazw graczy, całych zapisów i ukrytych danych w interfejsie. Wersja testowa może porównać syntetyczne ślady offline.

## LL-007 • użycie zegarów i śladu

- [WorldTime](../../game/sim/time/world_time.gd) przelicza minuty od 05.00 na datę, fazy miasta i światła. `timeline` porządkuje rozliczenia i świty. `city_events` zwraca wydarzenia aktywne w podanej minucie. W lokalnym oknie zegarowym równe godziny rozpoczęcia i zamknięcia oznaczają pełną dobę, z wyłączeniem chwili zamknięcia.
- [SoloTime](../../game/sim/time/solo_time.gd) liczy koszty na instancji w pamięci. `visit` rozlicza jedną rzeczywistą wizytę, także nieudaną. Obciążenie i redukcje są w tysięcznych. `physical` liczy karę na początku akcji i zwraca pustą tablicę, jeśli czas po zaokrągleniu przekracza 2 147 483 647 sekund. Próbę wykonuj na kopii. Szczegóły zawierają [reguły czasu solo](../solo/Lockpick-Lords-czas-solo.md).
- [VisitClock](../../game/sim/time/visit_clock.gd) zaczyna od tiku 0 i fazy 1. Każde `record` przyjmuje zmiany jednej fazy. Klucz porządkujący składa się z priorytetu, ID aktora i numeru. Powtórzenie klucza odrzuca fazę. Po każdej nieterminalnej fazie 7 `digest()` zwraca SHA-256 z połączenia poprzedniego skrótu (małe litery hex, na początku pusty tekst) i kanonicznej tablicy siedmiu ramek bieżącego tiku. W trakcie tiku wynik jest pusty. Po wyjściu terminalnym `digest()` zwraca zapamiętany SHA-256 pełnego `trace_json()`. Pełny skrót dowolnej migawki można wyliczyć przez `trace_json().sha256_text()`. Dane zdarzeń muszą pochodzić z symulacji. `first_difference` wskazuje pierwszy różny tik i fazę. Nie używaj współdzielonego GameClock do niezależnych prób.
- [EventRng](../../game/sim/event_rng.gd) przyjmuje seed hex16 i tablicę klucza. Domena typu `StringName` otrzymuje taki sam klucz jak odpowiadający jej `String`. Zachowaj instancję PCG32 w obrębie zdarzenia. Ponowne otwarcie tego samego klucza zaczyna od pierwszej próbki.
- [Test wzorcowy](../../game/tests/gut/test_determinism.gd) wiąże skrót wejścia M0.1 z 90 sekundami zegara, próbkami PCG32 i oddzielnym przykładem rozliczenia solo na granicy tygodnia. To kontrola rdzenia przed implementacją wykonania kart. Zmiana wzorca wymaga wyjaśnienia różnicy i niezależnego przeliczenia.
