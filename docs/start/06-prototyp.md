# 06. Grywalny prototyp M0 • pierwszy skok

[Wejście JSON](../../game/data/castles/m0.json) · [Dane](03-dane.md) · [Nawigacja](05-nawigacja.md) · [Backlog](../../BACKLOG.md)

## Hipoteza i granice

Czy po porażce gracz rozumie przyczynę i potrafi samodzielnie poprawić plan na telefonie? Jedna ręcznie ułożona mapa testowa „Księga pod dzwonem”, profil p1, jedna umowa c1 i dwa jawnie porównywalne wyniki. To odrębna próba techniczna. Pierwsze zadanie gotowej gry pozostaje w piwnicy Borysa.

W M0 naciśnięcie Start uruchamia dane testowe poza zapisem użytkownika. Przygotowania → planer → próba → wykonanie → lista zdarzeń → poprawa kopii. Reset testu przywraca identyczne wejście. Brak trwałej ekonomii, generatora, pełnej kryjówki, usług zewnętrznych i obowiązku stworzenia wszystkich scen. Długie odliczanie, animowaną powtórkę, plan B i pełną obsługę zapisu odbiera M1. W M0 wynik przechowuj w pamięci sesji przed raportem.

## Mapa odniesienia LL-008

Jedna kondygnacja. Siatka 7 × 3, północ na górze. Współrzędne od zera. Litery poniżej są legendą autora. Widok gracza buduje się z knowledge.visible_rows.

```text
    0123456
0   ##T##L#
1   W.BS.KE
2   #D##P##
```

| Znak | ID | Znaczenie |
|---|---|---|
| W, D | west, south | Dwa wejścia, wybierz dokładnie jedno. Oba są trzy krawędzie od S. |
| B | bell | Widoczny punkt orientacyjny. Plotka f2 o sygnale, pewność 500/1000. |
| S | seal | Stół desk z pieczęcią. Potwierdzony fakt f1. |
| K | book | Księga ledger, cel kontraktu. |
| E | east | Jedyne wyjście, dostępne przed t=180. |
| T, L | tower, loft | Stanowiska dwóch NPC należące do wspólnej strefy wiedzy. |
| P | plate | Druga strefa niewiedzy, boczna wnęka z prostą przeszkodą tile. |

Ruch tylko między bokami. Każda krawędź kosztuje 10 s. A* używa odległości Manhattan ×10. Nie ścinaj rogów. Test z zamianą [4,1] na ścianę w obu siatkach zwraca NO_ROUTE. W teście pełnego grafu próba wejścia na P kończy się BLOCKED z ID tile dla diagnostyki. W planerze punkt jest nieznany i niedostępny, bez podawania rodzaju przeszkody. T i L należą do jednej logicznej strefy mgły, P do drugiej.

### Nawigacja i warianty LL-030

[Adapter zamku](../../game/sim/map/castle.gd) buduje dwa osobne grafy ze zwalidowanej paczki. Planer otrzymuje tylko wynik `Castle.planner(data)`. Diagnostyka wykonania korzysta z `Castle.execution(data)`. Metoda `route` zwraca kod, a przy sukcesie także komórki z oboma końcami i czas w sekundach. [A*](../../game/sim/map/grid_path.gd) porządkuje kolejkę po sumie kosztu i oszacowania, następnie po oszacowaniu i ID pola (wiersz, kolumna). Blokada jednej krawędzi działa w obu kierunkach tylko w danym zapytaniu.

- W M0.1 planer zna nazwy west, south, bell, seal, book i east wyłącznie na widocznej podłodze. Sama widoczność pola nie odkrywa dodatkowych etykiet. Pełny graf zachowuje wszystkie punkty.
- Trzeci argument `route` przyjmuje parę ID jak w LL-030, parę współrzędnych całkowitych `[[x,y],[x,y]]` albo dwa `Vector2i`. Pusta tablica oznacza brak blokady. Nieznane końce, ściana, niewłaściwy format lub brak wspólnego boku zwracają `INVALID_EDGE`.
- Na wspólnym polu pełny graf zgłasza najpierw ID pułapki, a przy braku pułapki ID blokującego punktu. W obrębie kategorii wygrywa pierwsze ID w porządku leksykograficznym.

[Wektory LL-030](../../game/tests/gut/ll030_castle.json) startują z planu B na osobnych kopiach. Wszystkie trzy zdarzenia wchodzą w fazie 1. W dwóch ostatnich wariantach próba przejścia K → E zajęła już 10 s. Przy zamknięciu dokładnie na granicy nie zaliczamy wejścia na E. Postać pozostaje na K.

| Wariant | Wejście | Oczekiwany stan |
|---|---|---|
| contact_a14 | t=90, uprawniony g2 w stanie Chase osiąga E równocześnie z końcem A14 | CAPTURED w t=90. Faza 2 nie kończy A14. |
| closed_edge | t=80, zamknięcie K → E | K, NO_ROUTE, przyczyna path_blocked. A14 nieukończone. |
| detour | Ta sama blokada, dodatkowe pola [5,2] i [6,2] otwarte w obu siatkach | K → [5,2] → [6,2] → E. Dojście w t=110, wyjście w t=120. |

[Test wariantów](../../game/tests/gut/test_castle_variants.gd) sprawdza geometrię, czasy i warunki zdarzeń. Kontakt jest wstrzykniętym zdarzeniem testowym. Wykonanie pościgu, rozstrzygnięcie schwytania i zakończenie karty należą do kolejnych etapów symulacji.

## Reguły scenariusza

- Domyślne wejście w D1 21.00, minuta 960. Pozwól wybrać także 21.01 i pokazać przekroczenie terminu o minutę. W dodatkowej próbie z wydłużonym terminem akceptuj oba czasy. Okno [0,180) s. Rozliczenie próbnej wizyty daje w kopii 960 + 1440 = 2400 min, dokładnie w dopuszczalnym terminie umowy. Zmiana deadline_min na 2399 uniemożliwia terminowy powrót. Próba na sucho niczego nie dodaje.
- Stały wariant kontrolny z seedem 000000000000002a. g1 na T pełni dyżur [0,60), g2 na L [60,180). Dla granicy 60 sprawdź aktywność po zmianie bloku. W oddzielnej próbie LL-009 włącz wariant harmonogramu z przesunięciem zmiany o −1, 0 lub +1 s z PCG32, wspólną granicą obu bloków i jawnym śladem wyboru. Nie stosuj losowej zmiany do tabeli kontrolnej.
- Izolowany test AI poza planami A/B. Podaj jawne zdarzenie testowe w B podczas dyżuru g1. Jedna obserwacja tworzy jeden wpis pamięci z ID przyczyny. Dla bodźca wzrokowego powtórz z pełną ścianą pomiędzy komórkami na osobnej siatce kontrolnej. Oczekuj braku wpisu. Dla bodźca dźwiękowego sprawdź zmianę stanu na sprawdzanie i brak przekazania wiadomości w tym samym tiku. W A/B obecność na głównej drodze jest dozwolona, brak dodatkowych modyfikatorów losowych.
- Zlecenie wymaga księgi z potwierdzeniem. Wykonanie use przy S daje znacznik stamped. take przy K zabiera księgę także bez pieczęci. Przy exit sprawdź komplet. Bez pieczęci wynik MISSING_STAMP i jawne wyjaśnienie „Księga nie miała pieczęci. Sprawdź stół przed odbiorem”. Jest to miękki warunek wyniku, weryfikacja przed startem zgłasza ostrzeżenie z możliwością świadomej kontynuacji. Brak księgi lub końcowego wyjścia to błąd planu.
- Warianty A/B nie są ponownym rozliczeniem tej samej wizyty. Reset odtwarza początkową migawkę i nadaje nowy identyfikator testu poza skrótem śladu. W normalnej grze zamknięta umowa pozwala tylko skopiować plan do ćwiczenia lub zgodnej kolejnej okazji.

## Straż LL-009 • logika M0.1

[GuardVisit](../../game/sim/ai/guard_visit.gd) działa na kopii danych wykonania. Wywołaj `prepare(snapshot)` raz po imporcie. Domyślne posterunki są stałe, zwrócone na południe. Dla próby z patrolem użyj `prepare(snapshot, true, {"g1": ["bell", "seal", "tower"]})`. Zmiany faz 1, 3 i 4 z `advance(events)` przekaż do VisitClock w tej samej sekundzie. Pozostają w prywatnym śladzie wykonania.

- [Harmonogram](../../game/sim/ai/guard_schedule.gd) obsługuje dwa kolejne dyżury M0. Wariant zmienny losuje raz wspólną granicę przez PCG32. Klucz to `[1,"schedule","g1","handover.g2",0]`. Dla seeda 2a próbka 158304867 daje t=59. Zegar czyta fazę oświetlenia z minuty wejścia i sekund wizyty, bez przesuwania kalendarza.
- Patrol przechodzi drogę A* raz. Korzysta z pełnej podłogi zamku, również z posterunków zamkniętych dla gracza. Każda krawędź trwa 10 s. Powyższa trasa osiąga kolejne cele w t=10, 20, 40 bez przerw. Podczas reakcji postęp zostaje zamrożony, po powrocie do rutyny ruch jest kontynuowany do końca dyżuru. Brak drogi lub zbyt krótki dyżur odrzuca zleconą trasę.
- [Percepcja](../../game/sim/ai/guard_senses.gd) przyjmuje kierunek następnego odcinka, a po dojściu kierunek ostatniego kroku. Stożek główny ma 90° i 8 pól, peryferyjny 160° i 3 pola. Ściany zasłaniają wzrok. Dla testu M0 od głośności odejmij tło oraz 50 tysięcznych na pole Manhattan, potem zmniejsz wynik o połowę za każdą ścianę. Próg wynosi ściśle powyżej 250. Powyżej 500 głośności źródła sprawdź też otwarte obejście BFS. Koszt 50 podlega kalibracji w LL-068.
- Zdarzenie testowe ma unikalny tekstowy `origin_id`, `cell` typu Vector2i oraz `kind`. Dozwolona obecność `allowed` nie tworzy wpisu. Sygnały wzrokowe `weak`, `conflict`, `violation` mogą podać rozpoznaną osobę w `person`. Dla `noise` podaj `volume` w tysięcznych. Opcjonalny `recipient` wskazuje odbiorcę zgłoszenia miejsca na kolejny tik, jeśli wtedy pełni dyżur. Brak automatycznego rozsyłania.
- [Pamięć](../../game/sim/ai/guard_memory.gd) rozdziela miejsce od osoby. W jednym tiku stosuje na podmiot jeden najsilniejszy sygnał, przy remisie najniższe ID. Słaby sygnał dodaje 100, konflikt 250, zgłoszenie daje minimum 400, słyszalny hałas minimum 700, naruszenie 1000. Po 10 pełnych sekundach ciszy S maleje o 10 co sekundę. Progi podejrzenia i sprawdzania wynoszą 400 i 700. Powrót do rutyny następuje poniżej 250. Alert wymaga rozpoznania osoby i naruszenia lub ciągłego konfliktu z S=1000. Sama informacja o miejscu nie identyfikuje gracza.
- [Test 180 sekund](../../game/tests/gut/test_guard_visit.gd) odwraca kolejność zdarzeń i porównuje SHA-256 pełnego śladu. Pościg, kontakt, alarm całego zamku, generator obsady i prezentacja graczowi pozostają poza tym testem.

## Wiedza gracza LL-010 • logika M0.1

Po poprawnym imporcie wywołaj `importer.knowledge_view(poziom_czytelni)`. Pełna migawka importera pozostaje w wykonaniu. [KnowledgeView](../../game/sim/recon/knowledge_view.gd) przechowuje kopię publicznych danych. Jego `snapshot()` i `resume(saved)` służą do wznowienia w pamięci na podstawie własnej zaufanej migawki.

- Szkic M0.1 ujawnia tylko widoczne punkty z listy publicznej, wejścia west i south, wyjście east, stół i księgę. Znaki zapytania zasłaniają dwa obszary mgły. Odkrycie geometrii przez aktualizację `visible_rows` nie dopisuje osób, obiektów ani sąsiednich sekretów. Widok nie zawiera ziarna, listy blokad, stanu straży ani informacji o liczbie tajnych stref.
- [Notatnik](../../game/sim/recon/fact_book.gd) rozpoznaje źródła M0.1. Klient potwierdza f1, f2 pozostaje pogłoską niezależnie od współczynnika pewności. Obserwacja pochodzi z minuty 960. Termin jest wyłączny dla początku, a ukończenie dokładnie na granicy jest dozwolone. Wpis historyczny pozostaje czytelny. Czytelnia od poziomu III dodaje raz 1440 minut do naturalnego terminu aktualnego wpisu, do granicy wydarzenia i instancji. W M0.1 koniec instancji wyznacza termin umowy.
- [PlanPreview](../../game/sim/plan/plan_preview.gd) przyjmuje wyłącznie widok wiedzy. `available(position, taken)` podaje działania dostępne w danym miejscu. `evaluate(entry, start_min, steps)` waliduje szkic, liczy trasę, czasy, powrót i ważność informacji przy użyciu. Próba M0.1 daje oś publicznych kroków i ostrzeżenie o braku pieczęci. Rozstrzygnięcie rzeczywistej wizyty należy do LL-012.
- Pierwsze wywołanie `knowledge_view(3)` przyznaje premię aktualnym wpisom w pamięci importera. Kolejne odczyty zwracają niezależne kopie. Przy ponownym imporcie tego samego profilu, umowy i lokacji bez cofnięcia czasu zachowaj premię niezmienionej obserwacji. Nowy importer rozpoczyna osobną sesję.
- Ruch do bieżącego pola zwraca `ALREADY_AT_TARGET` również przy innej nazwie punktu. Dla faktów o punktach sprawdzaj ostatnią krawędź prowadzącą do danego pola, także po drodze. Podział trasy w tym miejscu nie zmienia ważności faktu ani nie liczy wizyty dwukrotnie.
- Po zmianie wiedzy, czasu lub premii sprawdź `is_current(view)`. Gdy zwraca fałsz, zbuduj nowy podgląd. Zmiana szkicu wymaga ponownego wywołania `evaluate`.

[Test dwóch światów](../../game/tests/gut/test_knowledge_view.gd) porównuje kanoniczny JSON widoku, dostępnych działań, próby i prognozy. W logu GUT wiersz LL010 podaje SHA-256 tego zestawu.

## Pięć poleceń LL-011

Na ekranie startowym wybierz „Zaplanuj skok”. [Planer](../../game/ui/plan/planner.gd) korzysta z publicznego widoku wiedzy. Przyciski wejścia i godziny przełączają zachód/południe oraz 21.00/21.01. „Auto-trasa” układa przejście przez stół i księgę do bramy. Początkowa trasa trwa 90 s.

- Dotknij punktu mapy, następnie karty „Idź”. Inne karty dodają czynność bez zmiany miejsca. Dla czekania wybierz 1–179 s przyciskami ±1 i ±10.
- Wybierz na osi krok, po którym chcesz wstawić kartę, albo „Początek”. Strzałki przewijają strony po sześć kroków. Wybrany krok możesz przesunąć lub usunąć. „Cofnij” przywraca do 64 ostatnich zmian.
- Po błędzie mapa i oś pokazują prawidłowy fragment planu. Dotknij komunikatu z numerem kroku, aby go wybrać. Brak pieczęci daje ostrzeżenie. Czas 21.01 pokazuje spóźnienie o minutę.
- Na ekranach o bezpiecznym obszarze mniejszym niż 640 × 360 dp przesuń planszę palcem, aby zobaczyć pozostałe przyciski. Zmiana strony osi zaznacza jej pierwszy krok. Cofnięcie pokazuje stronę przywróconego kroku. Spóźnienie jest widoczne pod czasem powrotu niezależnie od błędu kroku. Dopiero „Dodaj” zatwierdza czas czekania.
- „Wróć” zachowuje szkic w pamięci do końca sesji. Ten ekran nie uruchamia wizyty. [Testy edytora](../../game/tests/gut/test_plan_editor.gd) i [testy dotyku](../../game/tests/gut/test_planner_touch.gd) działają bez telefonu.


| Polecenie | Parametr i czas | Walidacja i prezentacja |
|---|---|---|
| move | ID punktu, 10 s za krawędź | Narysuj trasę i czas, pokaż pierwszy błędny odcinek. |
| wait | Całkowite 1–179 s | Rozsuń następne kroki, sprawdź koniec okna. |
| use | desk, 10 s | Wymaga S, zaznacz zmianę stanu po ukończeniu. |
| take | ledger, 10 s | Wymaga K i dostępnego celu. Druga kopia niedopuszczalna. |
| exit | east, 10 s | Wymaga E i celu, zamyka plan. |

Wejście i czas są parametrami. Tryb minimalny nie utożsamia dowolnego czekania z kartą A01. Parametr rules w JSON podaje cztery stałe czasy, wait czyta długość z kroku. Po edycji przelicz od pierwszej zmiany i unieważnij prognozę. Daj równoważne przyciski góra/dół, usuń i cofnij. Błąd pokazuje numer i prowadzi do miejsca poprawy.

## Pierwszy skok LL-012

Wybierz „Zaplanuj skok”. W poprawnym szkicu pojawiają się „Próba” i „Skok”. Aby sprawdzić porażkę, dotknij drugiego kroku „Opieczętuj” i wybierz „Usuń”, a potem „Skok”. W raporcie wybierz „Popraw kopię”, pierwszy krok ruchu do stołu, kartę „Opieczętuj” i ponownie „Skok”. Strzałki osi i strony raportu służą wyłącznie do nawigacji.

- [Silnik](../../game/sim/visit/heist.gd) korzysta ze wspólnej kolejności faz dla obu trybów. Próba dostaje jedynie widok wiedzy i szkic. Wykonanie uwzględnia rzeczywiste blokady i stałe warty M0.1. Bohater szuka obejścia wyłącznie na odkrytych polach. W chwili otwarcia okna faza 1 zapisuje wejście, pole i minutę startu. Wcześniej straż zmienia warty, ale nie może zaobserwować bohatera. Na jawnej trasie A/B nie ma losowych testów. W teście kontrolnym podaj moment naruszenia, a straż sprawdzi faktyczną widoczność postaci. Zakończenie w fazie 5 pozostawia w śladzie przyczynę wykrycia.
- [Sesja](../../game/sim/visit/heist_session.gd) waliduje szkic przed startem i zachowuje ostatni wynik przed prezentacją. Każde podejście startuje z tej samej migawki M0. Numer podejścia i rosnący identyfikator operacji są poza skrótem. Ponowienie ostatniej operacji z tym samym szkicem i trybem zwraca zapisany raport. Starsze numery oraz zmiana szkicu lub trybu pod tym samym numerem są odrzucane. Próba nie kosztuje czasu ani zmęczenia. Wykonanie na kopii przyjmuje poziom trudności 1 i brak obciążenia, rozlicza dobę i 16 zmęczenia. Profil użytkownika pozostaje bez zmian.
- Raport PL/EN czyta ukończone kroki i jawne przyczyny z pamięci. Pełny ślad nie trafia do interfejsu. Zamknięcie raportu otwiera niezależną kopię szkicu bez historii wcześniejszych edycji. Długi licznik, animowana powtórka i trwały zapis pozostają poza M0.
- [Testy wykonania](../../game/tests/gut/test_heist.gd) sprawdzają granice, powtarzalność i ukrytą blokadę. [Testy sesji](../../game/tests/gut/test_heist_session.gd) sprawdzają oddzielenie wyników i odczyt raportu. [Test dotyku](../../game/tests/gut/test_planner_touch.gd) przechodzi od próby do poprawienia kopii i wykonania.

## Oczekiwane ślady LL-012

Plan B w tej tabeli oznacza drugi wariant testowy. Automatyczny plan awaryjny wchodzi później.

| Krok | A • bez pieczęci | B • dane z m0.json |
|---|---|---|
| 1 | move seal [0,30) | move seal [0,30) |
| 2 | pominięty | use desk [30,40) |
| 3 | move book [30,50) | move book [40,60) |
| 4 | take ledger [50,60) | take ledger [60,70) |
| 5 | move east [60,70) | move east [70,80) |
| 6 | exit east [70,80) | exit east [80,90) |
| Wynik | MISSING_STAMP, t=80 | SUCCESS, t=90 |

Wariant A powstaje przez usunięcie drugiego wiersza poleceń B. Podczas faktycznej prezentacji numeruj kroki A od 1 do 5. Dla B dodanie na początku wait 89 daje ukończenie w 179, wait 90 powoduje WINDOW_CLOSED w 180. Planer blokuje drugi przypadek, test samego wykonawcy podaje go bezpośrednio. W chwili 60 ukończ ruch przed zmianą dyżuru. Zmiana wejścia na south utrzymuje czas 90 i zmienia pierwszy odcinek.

## Testy i odpowiedzialność

| Kolejność | Warunek wejścia | Dowód odbioru |
|---|---|---|
| LL-002, 005 | Szkielet LL-001 | Wersja środowiska, log importu, Boot, testy fundamentów i kontrola błędnego testu |
| LL-006 | 002 | Odczyt m0.json i raport izolowanych błędów z 03 |
| LL-007 oraz LL-008 | 006 | Identyczne strumienie i skróty ARM64/x86_64, obie trasy i negatywny test grafu |
| LL-009 oraz LL-010 | 007+008 dla AI, 008 dla wiedzy | Przejście dyżuru i przyczyny reakcji. Zmień tylko ukrytego g2 i zawartość P. Porównaj serializację projekcji, dostępne kroki, próbę i prognozę. Muszą pozostać takie same. |
| LL-011 | 009, 010 | Edycja pięciu typów poleceń, mapa i oś zgodne w PL/EN |
| LL-012 | 011 | Dwa uruchomienia każdego planu, identyczny ślad dla tych samych wejść. Osobna porażka przy ujawnionej obserwacji w kontrolnym teście AI wskazuje źródło i czas. |
| LL-013 | 012 | Nagranie lub protokół z telefonu, obserwacje i decyzja o przejściu do M1 |

## Próba z człowiekiem

Na telefonie w poziomie, w trybie samolotowym daj testerowi gotowy wariant A. Poproś o wykonanie zlecenia i wyjaśnienie wyniku. Nie podawaj brakującego polecenia. Po odczytaniu raportu poproś o poprawę kopii i ponowne wykonanie. Osobno sprawdź rozpoczęcie od pustej osi. Zmierz czas do poprawnej walidacji, liczbę błędnych dotknięć, otwarć raportu i podpowiedzi. Odnotuj, czy tester oczekiwał sterowania w czasie rzeczywistym.

Proponowany próg na pierwszą rundę to co najmniej 4 z 5 osób poprawiające wynik bez podpowiedzi. To próg roboczy. Osobny cel LL-068 dotyczy 8–12 kroków w 90 s na późniejszym etapie. Nie przenoś go na tę sześciokrokową próbę. Każdy wyciek sekretu, niezgodność śladów lub niemożność ukończenia wymaga poprawy przed M1.

Protokół LL-013 powinien zawierać commit, model i wersję systemu, proporcje, język, seed, wariant, czas, liczbę prób, własne wyjaśnienie testera bez danych osobowych, usterki oraz decyzję „M1” lub „powtórka M0”. Tabela opisuje oczekiwania. Nie stanowi wyniku testu silnika.
