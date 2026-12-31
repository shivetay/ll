# Rejestr lekcji — Lockpick Lords

Przed zadaniem przeczytaj wpisy pasujące do obszaru. Po korekcie uzupełnij istniejący wpis lub dodaj kolejny numer L-xxx. Procedurę opisuje [AGENTS.md](../AGENTS.md).

Zapisuj tylko potwierdzone zdarzenia z powtarzalną kontrolą. Nie wklejaj rozmów, prywatnych ścieżek, danych graczy, sekretów ani surowych logów. Wpisy do sprawdzenia nie są wiążącymi regułami. Przy zmianie wymagań oznacz wpis jako zastąpiony i wskaż następcę. Nie zmieniaj kryteriów produktu na podstawie samego rejestru.

## L-001 · repo · Właściwy katalog roboczy

- **Źródło** — 2026-12-14, korekta lokalizacji projektu przez właściciela.
- **Błąd i przyczyna** — skróconą ścieżkę rozwinięto do innego katalogu niż istniejące repozytorium z origin. Nazwa folderu nie wystarczyła do identyfikacji projektu.
- **Reguła** — przy zmianie lokalizacji sprawdź katalog źródłowy, cel i ukryte pliki. Zachowaj istniejące repozytorium docelowe i jego konfigurację. Gdy pasuje kilka miejsc, potwierdź wybór przed przeniesieniem.
- **Kontrola ręczna** — porównaj `git rev-parse --show-toplevel` z ostatnią pełną ścieżką od właściciela. Sprawdź `git remote`, `git status --short --branch` i obecność `game/project.godot`. Po przeniesieniu porównaj HEAD oraz pliki lokalne, w tym ignorowane makiety.
- **Stan** — aktywna. Po korekcie potwierdzono zgodność HEAD i obecność plików. Nie zakładaj, że skonfigurowany origin oznacza wykonany push.

## L-002 · grafika · Forma dostarczanego wyniku

- **Źródło** — 2026-12-13, doprecyzowanie prośby o makiety.
- **Błąd i przyczyna** — niejednoznaczne słowo „mock” uznano za polecenie napisania aplikacji. Właściciel oczekiwał obrazów.
- **Reguła** — przy kolejnych wariantach tych ekranów zachowaj format graficzny i wskazany wzorzec. Jeśli kontekst nie rozstrzyga wyboru pomiędzy grafiką a funkcjonalnym prototypem, ustal format przed implementacją.
- **Kontrola ręczna** — obejrzyj każdy wynik, porównaj z żądanym wariantem i policz ekrany oddzielnie od plików. Przy zadaniu wyłącznie graficznym sprawdź, że kod pozostał bez zmian i grafiki można otworzyć.
- **Stan** — aktywna. Właściciel wybrał planer w wariancie 4 jako wzorzec dla pozostałych makiet.

### Uzupełnienie L-002 po próbce LL-014

- **Przyczyna** — próbny atlas powiększony do skali kryjówki tracił szczegóły w zestawieniu z tłem. Zmęczenie postaci odczytano zbyt dosłownie jako opuszczenie głowy.
- **Kontrola** — na zrzucie z gry sprawdź uniesioną głowę, zmęczoną twarz, zabrudzenia i czytelność sylwetki w dzień i noc. Sprawdź też odstęp ikon od ramek przycisków w PL i EN.

### Uzupełnienie L-002 po review PR #106

- **Przyczyna** — w kryjówce sprawdzano rozmiary w jednostkach projektu. Na ekranie 568 × 320 wysokość przycisku spadała do 42,6 dp, a odstęp do 7,1 dp. Centrowanie tła 16:9 zostawiało puste pasy na 21:9.
- **Kontrola** — test_hideout_layout.gd przelicza dotyk i odstępy po skalowaniu, sprawdza rozszerzenie tła, znacznik wyboru i współdzielenie ramek. Test planera kontroluje szerokość muru po zmianie proporcji. Na zrzucie 21:9 sprawdź oba brzegi i położenie postaci względem okna.

### Uzupełnienie L-002 po korekcie ikon LL-014

- **Przyczyna** — proste znaki 12 × 12 we wzorniku miały inną szczegółowość niż postać i kryjówka.
- **Kontrola** — porównaj światło, fakturę i sylwetki na zrzutach z gry, również w talii przy docelowym rozmiarze. Sprawdź marginesy, przezroczystość i rozróżnialność atlasów przez test_m1_icons.gd.

## L-003 · QA · Dowód wykonania

- **Źródło** — 2026-12-13, próba podglądu prototypu.
- **Błąd i przyczyna** — komunikat o potwierdzeniu podglądu pojawił się mimo przekroczenia czasu połączenia. Kontrola składni nie potwierdza działania interfejsu.
- **Reguła** — rozróżniaj uruchomienie procesu, poprawne załadowanie widoku i przejście interakcji. Każdy etap raportuj według zaobserwowanego wyniku.
- **Kontrola ręczna** — zanim napiszesz „działa”, wskaż konkretny widok i wynik działania albo test, który przeszedł. Przy błędzie połączenia zapisz „podgląd niezweryfikowany” oraz osobno wyniki dostępnych kontroli.
- **Stan** — aktywna. Dotyczy też logów Godota i wyników CI.

## L-004 · Android · Eksport APK z czystego klona

- **Źródło** — 2026-12-14, GitHub Actions 49234675720, LL-005.
- **Błąd i przyczyna** — testy przeszły, lecz Godot 4.6 odrzucił preset bez szczegółowego powodu. Walidator Androida wymaga importu ETC2/ASTC nawet przy eksporcie headless.
- **Reguła** — zachowaj `textures/vram_compression/import_etc2_astc=true` w sekcji rendering przed pierwszym importem.
- **Kontrola** — uruchom Android Debug APK na czystym runnerze i sprawdź podpis, ABI oraz obecność artefaktu. Sam test Boot nie weryfikuje eksportu.
- **Stan** — aktywna. W przebiegu 49235025248 eksport przeszedł do podpisu. Kontrola logów wykryła dodatkowo brak ikony aplikacji mimo utworzenia APK. Zachowaj też poprawny wpis `config/icon`.

## L-005 · UI · Zapamiętanie odmowy

- **Źródło** — 2026-12-15, LL-058, makieta 55.
- **Błąd i przyczyna** — po wyłączeniu opcjonalnych ustawień wracały poprzednie wartości. Obsługa przycisku traktowała wynik przypisania `false` jako błąd walidacji i pomijała zapis.
- **Reguła** — oddziel stan przełącznika od sygnału nieudanej walidacji. Kontroluj oba kierunki zmiany po ponownym odczycie.
- **Kontrola** — włącz statystyki i raporty, wybierz „Wyłącz opcjonalne”, wznów sesję. Oba przełączniki mają pozostać wyłączone. W Godocie dodatkowo sprawdź stan usług.
- **Stan** — aktywna. Test makiety `?qa` przeszedł po rozdzieleniu tych wartości.

## L-006 · balans · Zgodność kalkulatorów z tabelą awansów

- **Źródło** — przegląd PR #97, LL-003.
- **Błąd i przyczyna** — kalkulator ekonomii zachował dawną krzywą XP i liczył szkolenie jak zwykłe zlecenie. Testy osobnego modelu progresji nie sprawdzały tabeli ekonomii. Grzywna po zastosowaniu ochrony mogła też zawierać pół złota.
- **Kontrola** — po zmianie progów porównaj oba kalkulatory z tabelą. Uruchom [ekonomię w trybie kontroli](solo/Lockpick-Lords-ekonomia-solo.html?qa) w przeglądarce. Oczekuj `data-result="OK"`. Przy zerowej skuteczności po szkoleniu ma pozostać L2. Przy pełnej skuteczności i dwóch sakiewkach bez limitów rangi L3 wymaga trzech umów, a L30 łącznie 122. Model z ograniczeniami rangi mierzy osobny scenariusz.
- **Stan** — aktywna. Przed poprawką test wykrył rozbieżności progów, szkolenia, liczby umów i grzywny.

## L-007 · sim · Typ obiektu w planie M0

- **Źródło** — 2026-12-16, LL-006, review importu.
- **Błąd i przyczyna** — plan pozwalał użyć pułapki jako pieczęci, bo sprawdzał ID i położenie stołu, a typ tylko względem listy dozwolonych wartości.
- **Reguła** — przy walidacji roli obiektu sprawdź też zgodność jego typu z rolą.
- **Kontrola** — w [teście planu](../game/tests/gut/test_scenario_plan.gd) zmień typ stołu na trap przy zachowanym ID i pozycji. Oczekuj błędu w `/location/objects/0/kind`.
- **Stan** — aktywna. Test wykrył przyjęcie niezgodnego typu przed poprawką.

## L-008 · sim · Typy kluczy, granice czasu i koszt śladu

- **Źródło** — 2026-12-16, review LL-007 / PR #100.
- **Błąd i przyczyna** — domena StringName przechodziła porównanie z tekstem, po czym kodowanie zwracało pusty tekst wspólny dla różnych strumieni. Zegar przy każdym odczycie skrótu przetwarzał wszystkie poprzednie fazy. Modulo usuwało pełną dobę z okna lokalnego. Kontrola zakresu czasu poprzedzała dodanie kary.
- **Reguła** — ujednolicaj typy przed kodowaniem, odrzucaj pusty wynik, sprawdzaj zakres także po modyfikatorach. Dla przedziałów cyklicznych określ znaczenie równych godzin. W teście kosztu skrótu licz pełne serializacje.
- **Kontrola** — w [GUT](../game/tests/gut/) uruchom testy domen StringName, skrótów pośrednich, Dnia Założyciela i czasu po karze. Porównaj końcowy SHA-256 z niezmienionym wzorcem LL-007.
- **Stan** — aktywna. Wszystkie cztery regresje odtworzono przed poprawką. Po niej przeszły 34 testy.

Uzupełnienie LL-009. Dodanie nowego pola słownika przez zapis kropkowy utworzyło klucz StringName. Dla nowego pola śladu stosuj `record["key"]` i sprawdzaj wynik zapisu każdej fazy. [Test wizyty](../game/tests/gut/test_guard_visit.gd) wykrył błąd w fazie 3 tiku 0.

Review PR #102 ujawniło ten sam problem dla wartości. Przed zapisem zamieniaj także identyfikatory źródła i odbiorcy typu StringName na String. [Test faz](../game/tests/gut/test_guard_boundaries.gd) obejmuje wszystkie identyfikatory jednego zdarzenia.

Uzupełnienie po review PR #105. Dla dróg zbiegających się na drugim polu porównaj [pierwszą ramkę oraz skróty](../game/tests/gut/test_heist_boundaries.gd). Identyczna trasa po pierwszej krawędzi nie może zatrzeć miejsca wejścia. Zegar straży działa przed otwarciem okna, a obserwacja postaci jest możliwa od chwili wejścia.

## L-009 · mapa · Blokady i wiedza gracza

- **Źródło** — 2026-12-16, review LL-008 / PR #101.
- **Błąd i przyczyna** — test konwertował końce przejścia przed wywołaniem grafu, więc pomijał błąd obsługi ID. Widoczność podłogi odsłaniała etykiety, a ostatni wpis wygrywał przy kilku blokadach pola.
- **Reguła** — podawaj grafowi dane w formacie scenariusza. Oddziel widoczność pola od wiedzy o obiekcie. Dla konfliktu przeszkód ustal priorytet i sprawdź odwróconą kolejność wejścia.
- **Kontrola** — [testy zamku](../game/tests/gut/test_castle.gd) i [warianty LL-030](../game/tests/gut/test_castle_variants.gd) sprawdzają zamknięcie w obu kierunkach, tajny punkt na jawnej podłodze i zgodność diagnoz po permutacji.
- **LL-028, PR #122** — porównaj pełną migawkę gracza po podziale ukrytego postoju. Przy zmianie położenia albo usunięciu pułapki sprawdź dowód ze zwiadu i zakup informacji. Dla jawnych obiektów sprawdź ID faktu po projekcji oraz konflikt z prefiksem `recon_`. [Testy projekcji](../game/tests/gut/test_level_knowledge.gd) i [rozliczenia](../game/tests/gut/test_recon_run.gd).
- **Stan** — aktywna. Trzy problemy odtworzono przed poprawką. Po niej przeszło 47 testów.

Uzupełnienie po review PR #105. Sprawdź [obejście przeszkody](../game/tests/gut/test_heist_boundaries.gd) w dwóch stanach wiedzy. Przy zakrytym przejściu oczekuj NO_ROUTE, po ujawnieniu tych samych pól oczekuj przejścia w 110 s.

## L-010 · AI · Siła sygnału i aktualność obserwacji

- **Źródło** — 2026-12-16, LL-009, test pamięci.
- **Błąd i przyczyna** — wybór najsilniejszego bodźca zastępował również najnowszą obserwację starszą relacją.
- **Reguła** — wybieraj siłę sygnału według klasy, a ostatni fakt według czasu obserwacji u źródła.
- **Kontrola** — [test pamięci](../game/tests/gut/test_guard_memory.gd) łączy relację z t=0 i własny słaby sygnał w t=1. Oczekuj S=400 oraz własnej obserwacji jako ostatniej.
- **Stan** — aktywna. Test wykrył starszy wpis przed poprawką i przeszedł po niej.

## L-011 · AI · Granice wizyty i izolacja śladu

- **Źródło** — 2026-12-16, review LL-009 / PR #102.
- **Błąd i przyczyna** — plan patrolu uwzględniał tylko koniec dyżuru. Zwrócony ślad współdzielił tablicę współrzędnych z kolejką wiadomości. Brak bodźca był błędnie utożsamiany z zanikiem podejrzenia.
- **Reguła** — porównaj planowany czas z ostatnim wykonywanym tikiem. Kopiuj zmienne dane wiadomości. Przyczynę reakcji wyprowadzaj z przejścia stanów.
- **Kontrola** — [harmonogram](../game/tests/gut/test_guard_schedule.gd) sprawdza dojście podczas zmiany warty i odrzucenie dojścia przy zamknięciu wizyty. [Testy graniczne](../game/tests/gut/test_guard_boundaries.gd) zmieniają ślad przed doręczeniem i odróżniają utratę potwierdzenia od zaniku.
- **Stan** — aktywna. Testy odtworzyły błędy przed poprawką.

## L-012 · planer · Typ celu kroku

- **Źródło** — 2026-12-16, LL-010, test prognozy.
- **Błąd i przyczyna** — dopasowanie faktu porównywało argument wait w sekundach z tekstowym ID celu. Godot przerwał prognozę błędem typu.
- **Reguła** — rozróżnij kroki według czasownika przed odczytem celu. Dolicz czas oczekiwania do początku i końca kolejnych czynności.
- **Kontrola** — [test podglądu](../game/tests/gut/test_plan_preview.gd) wstawia wait na 20 i 21 s. Ukończenie na granicy zachowuje ważność, sekunda później fakt jest nieaktualny.
- **Stan** — aktywna. Testy z oczekiwaniem ujawniły błąd przed poprawką.

### Uzupełnienie L-012 po LL-017

- A01 zapisuje termin jako minutę świata. Wykluczenie samego czasownika `wait` ponownie dopuściło porównanie liczby z ID. Sprawdzaj typ argumentu przy dopasowaniu faktów. [Test zegara](../game/tests/gut/test_action_screen.gd) dodaje sześć minut, sprawdza prognozę i anuluje edycję.

## L-013 · planer · Równoważne trasy i ponowny import

- **Źródło** — review PR #103, LL-010.
- **Błąd i przyczyna** — planer sprawdzał tylko cel ruchu, porównywał nazwy zamiast pól i odtwarzał premię Czytelni z bieżącej minuty.
- **Reguła** — porównuj trasę bezpośrednią i podzieloną w punkcie pośrednim. Odrzuć ruch bez zmiany pola. Przenoś przyznaną premię tylko dla tej samej obserwacji w tej samej sesji.
- **Kontrola** — [test planera](../game/tests/gut/test_plan_preview.gd) sprawdza dojście w 60. i 61. sekundzie oraz dwie nazwy jednego pola. [Test widoku](../game/tests/gut/test_knowledge_view.gd) sprawdza import po naturalnym terminie, zmianę celu, błędny import i nową umowę.
- **Stan** — aktywna. Trzy testy odtworzyły błędy przed poprawką.

## L-014 · UI · Dotyk podczas przebudowy planera

- **Źródło** — LL-011, test dotykowy w Godocie 4.6.
- **Błąd i przyczyna** — usuwanie przycisku w trakcie obsługi dotyku powodowało błąd `!is_inside_tree()`. Panel GUT dodatkowo zasłaniał część przycisków w teście.
- **Reguła** — przebuduj widok po zakończeniu obsługi wejścia. W teście umieść ekran nad panelem GUT i przelicz środek przycisku na współrzędne okna.
- **Kontrola** — [test dotyku](../game/tests/gut/test_planner_touch.gd) wysyła naciśnięcie i zwolnienie, sprawdza skutki kolejnych zmian i blokadę tła w oknie czekania.
- **Stan** — aktywna. Test przechodzi w trybie headless. Ergonomia wymaga sprawdzenia na urządzeniu.

### Uzupełnienie L-014 po review PR #104

- Porównaj [rozmiary kontrolek i odstępy w dp](../game/tests/gut/test_planner_layout.gd) z progami 48 i 8. Sprawdź też przesuwanie bez przypadkowego kliknięcia na małym ekranie.
- Sprawdź przywrócenie kroku po zmianie liczby stron, błąd kroku przy przekroczonym terminie, odrzucenie roboczej wartości przez obie drogi anulowania i czytelność okna. Pierwszy przebieg wykazał pięć nieudanych testów. Po poprawkach przeszły także próby przeciągania.

### Uzupełnienie L-014 po review PR #105

[Dwa dotknięcia w jednej klatce](../game/tests/gut/test_planner_touch.gd) uruchamiały dwie wizyty. Powiąż przyciski z numerem operacji przed odroczeniem. [Test sesji](../game/tests/gut/test_heist_session.gd) sprawdza ponowienie ostatniego żądania, konflikt danych i odrzucenie starszej operacji. Po świadomej edycji kopii wolno rozpocząć kolejną wizytę.

### Uzupełnienie L-014 po LL-022

Podczas testu dotyku publikacja wyniku prognozy usuwała przycisk między naciśnięciem i zwolnieniem. Odświeżaj tylko treść panelu. [Test ekranu prognozy](../game/tests/gut/test_forecast_screen.gd) sprawdza tożsamość przycisku „Wróć” po ukończeniu obliczeń oraz zachowanie kroku po próbie.

## L-015 · Raport · Migawka i moment przerwania

- **Źródło** — LL-014, review PR #108.
- **Błąd i przyczyna** — plan pochodził z edytora zmienianego po skoku, a lista ukończeń pomijała trwający gest. Animacja reakcji zaczynała się przed wykryciem.
- **Reguła** — zachowaj plan próby i przedział niedokończonego gestu oddzielnie od ukończeń. Po zdarzeniu zatrzymaj zegar i pozycję. Sprawdź również rozmiary siatki inne niż domyślne.
- **Kontrola** — [plan](../game/tests/gut/test_castle_track.gd) po dwóch dotknięciach w jednej klatce, [warstwy](../game/tests/gut/test_castle_layers.gd) 6 × 3 i 8 × 4 oraz [reakcja](../game/tests/gut/test_castle_interrupt.gd) przed wykryciem, w jego chwili i po nim.
- **Stan** — aktywna. Cztery testy wykryły błędy na wersji sprzed poprawki i przeszły po zmianie.

## L-016 · Zapis · Granice rewizji i generacji

- **Źródło** — LL-015, testy przerwań zapisu v2.
- **Błąd i przyczyna** — porównanie przetworzonego JSON pomijało zmiany bajtów. Po usunięciu profilu otwarta sesja nadal widziała stary manifest. Odtworzenie samych danych scenariusza pomijało przyznaną premię Czytelni.
- **Reguła** — sprawdzaj rozmiar i skrót surowej części, potwierdzaj aktywną generację w indeksie przed zapisem i waliduj przyznane terminy względem źródła wiedzy.
- **Kontrola** — [zmieniony plik](../game/tests/gut/test_offline_commit.gd), [przerwanie usuwania](../game/tests/gut/test_offline_migration.gd) i [premia po restarcie](../game/tests/gut/test_offline_visit.gd).
- **Stan** — aktywna. Testy obejmują zmianę pojedynczego bajtu, zapis przez nieaktualną sesję i ponowne użycie Czytelni.

### Uzupełnienie L-016 po review PR #109

- **Błąd i przyczyna** — numer operacji nie identyfikuje profilu. Brak indeksu mylono z pierwszym startem, a katalog tworzono przed zapisaniem informacji o rozpoczętej operacji. Walidator v2 odrzucał nowe typy przed odczytem wersji. Wynik wizyty zależał od modyfikowalnego scenariusza.
- **Reguła** — powiąż migawkę z profilem, generacją, rewizją i manifestem. Sprawdź wersję przed ograniczeniami v2. Publikuj rezerwację ID przed utworzeniem katalogu i sprzątaj tylko wskazane, nieaktywne ID. Nie zastępuj zagubionego indeksu nowym. Wykonuj zamiar z zatwierdzonych danych.
- **Kontrola** — zestawy `test_offline_commit`, `test_offline_migration` i `test_offline_visit` sprawdzają obcą migawkę, utratę indeksu, awarię tworzenia, nowszy format z ułamkiem i zgodność wyniku przed restartem i po nim. Pięć nowych regresji odtworzono przed zmianą.

## L-017 · Rozpoznanie · Zgodność notatnika, prognozy i zapisu

- **Źródło** — review PR #110, LL-016.
- **Błąd i przyczyna** — po publikacji zapisu utrata odpowiedzi zostawiała ekran ze starym saldem. Planer odtwarzał sam szkic klienta. Kontrola danych wejściowych pomijała wznowienie i górną granicę czasu przed dodawaniem.
- **Reguła** — odczytaj dziennik dla tego samego profilu i żądania. Zweryfikuj konfigurację, wpisy i ślad przed użyciem. Prognozę i próbę buduj z tych samych jawnych obserwacji. Rozmiary dotykowe sprawdzaj także poniżej 568 × 320 dp.
- **Kontrola** — [wznowienie](../game/tests/gut/test_recon_resume.gd), [granice czasu](../game/tests/gut/test_recon_rules.gd) i [saldo oraz przewijanie](../game/tests/gut/test_recon_screen.gd).
- **Review [#136](https://github.com/shivetay/ll/pull/136) · LL-038** — Zwiad zachowuje szkic K4 i przesuwa wyłącznie nieaktualne wejście. Po potwierdzeniu dyżuru sprawdzaj całą rozmowę. Bez potwierdzenia używaj jawnie oznaczonych wariantów dyżuru w próbie i prognozie. [Regresje K4](../game/tests/gut/test_signature_regressions.gd).
- **Stan** — aktywna.

## L-018 · Karty · Granice kroku i warty

- **Źródło** — review PR #111, LL-017.
- **Błąd i przyczyna** — prognoza pomijała wynik zakończenia kroku. Stałe punkty zastępowały położenie obiektów, a przekupienie przechodziło na kolejną wartę. Dwa hałasy mogły dostać ten sam identyfikator.
- **Reguła** — zatrzymaj prognozę na pewnej porażce. Przed pobraniem zasobu sprawdź cel, trasę i czas warty. Przy zakończeniu ponownie sprawdź strażnika. Zachowaj rodzaj ruchu w interfejsie i identyfikuj hałas po kroku i próbie.
- **Kontrola** — [granice akcji](../game/tests/gut/test_action_boundaries.gd) i [oś czasu, raport i powtórka](../game/tests/gut/test_action_screen.gd).
- **Review [#137](https://github.com/shivetay/ll/pull/137) · LL-039** — Uruchom kontrolę czasu zero przed pierwszą kartą. Sprawdzaj kontakt co sekundę. Zastępuj przeterminowany wzór dopiero przy udanym końcu odcisku, zachowując jego slot. [Regresje kluczy](../game/tests/gut/test_key_regressions.gd).
- **Review [#138](https://github.com/shivetay/ll/pull/138) · LL-039** — Wygaszenie przed końcem karty odbierało ostatnią legalną sekundę. Sprawdź ukończenie przed, na i po granicy oraz brak efektu dla następnej karty. [Regresje A19–A21](../game/tests/gut/test_effect_regressions.gd).
- **Review [#139](https://github.com/shivetay/ll/pull/139) · LL-039** — Różne odczyty Siły V zmieniały czas kart o tej samej długości. Sprawdź wspólne naliczanie kary F dla starszej flagi i rangi, także przy rzucie i przynęcie. [Regresje interakcji](../game/tests/gut/test_interaction_regressions.gd).
- **Stan** — aktywna.

### Uzupełnienie L-018 po LL-021

- **Reguła** — przy zmianie harmonogramu sprawdzaj też tekst wariantu i efektu karty w obu językach. Prognoza spotkania musi obejmować wszystkie pola przecięte w tiku. Samo pole końcowe pomija strażnika mijanego biegiem.
- **Kontrola** — [wariant A01 po przesunięciu startu](../game/tests/gut/test_touch_m1.gd) i [bieg przez dzwon w jednej sekundzie](../game/tests/gut/test_patrol_clock.gd).

## L-019 · Plan B · Reakcja na granicy kroku i koszt odwrotu

- **Źródło** — review PR #113, LL-018.
- **Błąd i przyczyna** — indeks kroku zmieniał się przed reakcją straży. A03 przekazywała konflikt światu, ale pomijała regułę gracza. Prognoza uwzględniała nieosiągalne działania albo pomijała dojście do wyjścia.
- **Reguła** — rozpatrz sygnały kończącej się karty przed przesunięciem indeksu. Oddziel wynik testu od zakończenia wizyty. Po decyzji o odwrocie licz tylko drogę z osiągniętego pola, zachowując rozpoczęte koszty i ukończone efekty.
- **Kontrola** — [granice planu B](../game/tests/gut/test_plan_b_boundaries.gd) i [oś czasu](../game/tests/gut/test_plan_b_screen.gd). Sprawdź wykrycie przed dojściem, w jego chwili i po nim, porażkę A03 oraz zgodność czasu i zasobów prognozy z wykonaniem.
- **Review [#137](https://github.com/shivetay/ll/pull/137) · LL-039** — Sprawdź limit slotów i prób profilu przed wyborem reguły. Po utracie kontaktu wybierz wykonalną alternatywę i zapisz rzeczywisty czas przerwania. [Regresje kluczy](../game/tests/gut/test_key_regressions.gd).
- **LL-039 · A22–A26** — Odmowa punktu I38 pomijała plan B. Sprawdź wykonalną regułę po odmowie bez częściowego transferu i bez ponowienia niedostępnej akcji. [Testy granic](../game/tests/gut/test_interaction_limits.gd).
- **Review [#139](https://github.com/shivetay/ll/pull/139) · LL-039** — Limit ponowień bieżącej karty wyłączał reguły innych kroków. Sprawdzaj sloty dla całego planu, a liczbę prób dla danego kroku. Przetestuj oba kierunki w planie łączącym perswazję z akcją fizyczną. [Regresje interakcji](../game/tests/gut/test_interaction_regressions.gd).
- **Stan** — aktywna.

## L-020 · Zabezpieczenia · Trasa, role straży i równoczesne zdarzenia

- **Źródło** — review PR #114, LL-019.
- **Błąd i przyczyna** — A12 pomijała linkę na zwykłej trasie. Zgłoszenie i pościg biegły równolegle. Zmiana warty usuwała ostatni ruch. Powtórka zachowywała jeden z kilku sygnałów.
- **Reguła** — sprawdzaj pułapki na przebytych odcinkach. Zarezerwuj czas zgłoszenia przed pościgiem. Rozlicz ruch strażnika z poprzedniej sekundy przed zmianą warty. Przy przewijaniu odtwórz wszystkie sygnały z jednej chwili.
- **Kontrola** — [trasy](../game/tests/gut/test_alarm_visit.gd), [pościg](../game/tests/gut/test_alarm_pursuit.gd) i [powtórka](../game/tests/gut/test_alarm_replay.gd). Pięć nowych testów wykryło problemy przed poprawką. Sprawdź kontakt w sekundzie 59, 60 i po zmianie oraz przewijanie przed zgłoszenie.
- **Stan** — aktywna.

## L-021 · Dziedziniec · Obserwacja trwającej akcji

- **Źródło** — review PR #115, LL-020.
- **Błąd i przyczyna** — jednorazowy sygnał A13 docierał tylko do cywilów. Pamięć straży pomijała własną obserwację po zgłoszeniu z tym samym identyfikatorem. Priorytet hałasu wykluczał sprawdzenie miejsca. Aktywacja Dziedzińca zależała od opcjonalnej płyty.
- **Reguła** — sprawdzaj widoczność przez cały czas czynności przy stałym identyfikatorze próby. Rozróżniaj zgłoszenie i własne rozpoznanie. Przydzielaj sprawdzenie niezależnie od punktacji podejrzeń. Sprawdzaj profil również po usunięciu opcjonalnego obiektu.
- **Kontrola** — [regresje Dziedzińca](../game/tests/gut/test_courtyard_regressions.gd). Pięć testów wykryło błędy przed poprawką. Wszystkie sześć przeszło po zmianie, w tym porównanie świadka przy ostatniej sekundzie A13 i sekundę po zakończeniu.
- **LL-039 · A19** — zapamiętana odmowa przesłaniała późniejsze potwierdzenie tożsamości. Sprawdź rozpoznanie przed zwróceniem wyniku rozmowy i zachowaj pamięć obserwatora po zmianie roli. [Test rozpoznania](../game/tests/gut/test_effect_disguise.gd).
- **Review [#138](https://github.com/shivetay/ll/pull/138) · LL-039** — Ocena roli pomijała odległość, a przynęta śledziła tylko ID. Sprawdzaj zasięg przed użyciem pamięci, a przy trwającej interakcji także tożsamość aktora do ostatniego tiku. [Regresje A19–A21](../game/tests/gut/test_effect_regressions.gd).
- **LL-039 · A22–A26** — Otwarta kwestia pozwalała podać wymówkę po odmowie z powodu braku oryginału. Po ocenie roli unieważnij poprzednią kwestię i sprawdź także próbę ponownego otwarcia. [Testy granic](../game/tests/gut/test_interaction_limits.gd).
- **Review [#139](https://github.com/shivetay/ll/pull/139) · LL-039** — Przerwana druga próba gubiła odmowę, a późniejszy rzut nadpisywał cudzą decyzję. Zachowaj pierwszą odmowę do końca ponowienia i sprawdź stan celu przed rzutem. Przy braku drugiego wyniku rozlicz odmowę tylko dla nadal otwartego celu. [Regresje interakcji](../game/tests/gut/test_interaction_regressions.gd).
- **Stan** — aktywna.

## Szablon nowej lekcji

```md
## L-XXX · obszar · krótki tytuł

- **Źródło** — data, LL-xxx / PR / potwierdzona korekta.
- **Błąd i przyczyna** — co zaobserwowano, jakie założenie zawiodło.
- **Reguła** — kiedy zastosować i co konkretnie zrobić.
- **Kontrola** — ścieżka testu lub kroki ręczne, oczekiwany wynik i wynik próby.
- **Stan** — do sprawdzenia / aktywna / zastąpiona przez L-xxx.
```

## L-022 · Planer · Zgodność obchodu, ruchu i ważności wiedzy

- **Źródło** — review PR #116, LL-021.
- **Błąd i przyczyna** — po powrocie na posterunek kierunek wzroku zależał od chwili wejścia gracza. Prognoza rozciągała ruch alternatywny na czas oczekiwania, pomijała wymianę pól i ostrzegała o wygasłej pogłosce mimo aktualnego dowodu.
- **Reguła** — porównaj wzrok przy tej samej godzinie świata po różnych startach. Sprawdzaj odcinki ruchu obu postaci w każdym tiku. W obrębie jednego kroku zachowaj początek alternatywy. Potwierdzenie zastępuje wygasłą informację o tym samym celu tylko wtedy, gdy obejmuje cały okres użycia.
- **Kontrola** — [cztery regresje planera](../game/tests/gut/test_planner_regressions.gd). Wszystkie cztery testy zawiodły przed poprawką i przeszły po niej.
- **LL-029, PR #123** — sprawdź start z nieaktualnego szkicu, daty wiedzy po odpoczynku oraz tę samą drogę przed zwiadem i po nim. Licz próby osobno dla każdego przygotowania. Na dziedzińcu z maksymalnym zmęczeniem i pustym portfelem wymagaj potwierdzonego planu w domyślnym budżecie. [Cztery regresje bota](../game/tests/gut/test_solver_regressions.gd).
- **Stan** — aktywna.

## L-023 · Prognoza · Porównywalność prób i diagnoza

- **Źródło** — review PR #117, LL-022.
- **Błąd i przyczyna** — wspólne ziarno nie chroniło rzutu po zmianie celu poprzedniej karty. Pierwsza decyzja zasłaniała późniejszy odwrót, a sukces ukrywał alarm. Diagnostyka limitu czekania przerywała pełną prognozę.
- **Reguła** — porównaj rzuty po użyciu tej samej akcji na innym celu. Oddziel przyczyny porażek od aktywacji planu B i zagrożeń. Sprawdź czas dojścia do wyjścia po błędzie.
- **Kontrola** — [cztery regresje prognozy](../game/tests/gut/test_forecast_regressions.gd). Wszystkie cztery zawiodły przed poprawką i przeszły po niej.
- **Stan** — aktywna.

## L-024 · Torba · Przerwanie podnoszenia łupu

- **Źródło** — test obu wariantów LL-023.
- **Błąd i przyczyna** — A13 zajmowała miejsce na początku karty. Wykrycie na dziedzińcu przerwało akcję, więc masa nie wzrosła, ale torbie brakowało miejsca.
- **Reguła** — przy starcie sprawdź miejsce. Zajęcie miejsca, zwiększenie masy i przekazanie celu wykonaj razem przy ukończeniu. Koszty materiałów pozostają przy rozpoczęciu.
- **Kontrola** — [test obu wariantów](../game/tests/gut/test_loadout.gd) sprawdza przerwanie A13 z masą 5 i dwoma wolnymi miejscami oraz odbiór z masą 8 i jednym wolnym miejscem.
- **Stan** — aktywna.

## L-025 · Torba · Osiągalność kosztów i masa w podglądzie

- **Źródło** — review PR #118, LL-023.
- **Błąd i przyczyna** — planer wyceniał karty z magazynem, a rezerwacja sumowała także koszty po odwrocie, za zbyt krótką wartę i za reakcje na nieistniejące rzuty.
- **Reguła** — wyceniaj kroki na jawnej migawce z czasem, efektami i masą danej drogi. Oddziel rzeczy dostępne przy dodawaniu karty od rzeczy zabranych na skok. Zakończenie drogi odcina dalsze koszty. Sprawdź moment pobrania opłaty względem blokady.
- **Kontrola** — [regresje torby](../game/tests/gut/test_loadout_regressions.gd). Cztery przypadki z review zawiodły na poprzedniej wersji. Zestaw sprawdza również krótki i pełny czas warty, oba obciążenia, przeciążenie przy A13, pusty stos oraz odwrót po limicie czekania.
- **Review [#138](https://github.com/shivetay/ll/pull/138) · LL-039** — Sama lista strojów pozwalała ominąć pojemność. Rezerwuj slot dodatkowego stroju przed wizytą lub potwierdź lokalne źródło. Sprawdź zmianę stroju i ponowne pakowanie. [Regresje A19–A21](../game/tests/gut/test_effect_regressions.gd).
- **Stan** — aktywna.

## L-026 · Zapis · Utrata odpowiedzi po odsłonięciu raportu

- **Źródło** — test awarii LL-024.
- **Błąd i przyczyna** — po publikacji wyniku bez potwierdzenia interfejs zatrzymywał się na zerze, mimo że raport był już na dysku.
- **Reguła** — przy niepewnym wyniku zapisu odczytaj aktualny profil i sprawdź tożsamość oraz fazę wizyty przed pokazaniem raportu.
- **Kontrola** — [test ekranu](../game/tests/gut/test_countdown_screen.gd) przerywa odpowiedź przy zerze i sprawdza automatyczne otwarcie zapisanego raportu oraz jeden wpis w historii.
- **Stan** — aktywna.

## L-027 · Licznik · Przejścia między profilem M0 a wizytą M1

- **Źródło** — review PR #119, LL-024.
- **Błąd i przyczyna** — po utracie odpowiedzi zapisany zamiar M1 wyglądał w pamięci jak szkic. Przycisk otwierał M0, gdy odliczanie dobiegło końca przed obsługą dotknięcia. Błąd zapisu przy zerze blokował ponowienie, a błąd profilu M0 zatrzymywał wznowienie M1.
- **Reguła** — blokuj drugi skok do wyjaśnienia stanu zapisu. Zapamiętaj identyfikator wizyty przy dotknięciu. Po błędzie pozwól ponowić ujawnienie tego samego wyniku. Sprawdzaj niezależne profile osobno.
- **Kontrola** — [regresje licznika](../game/tests/gut/test_countdown_regressions.gd). Cztery przypadki zawiodły przed poprawką. Dodatkowe testy obejmują ponowienie przyciskiem oraz dostępność paska przy uszkodzonym indeksie M0.
- **Review [#136](https://github.com/shivetay/ll/pull/136) · LL-038** — W K4 wszystkie ekrany wyliczają powrót od początku doby wizyty. Odliczanie wynika z jawnej osi planu, bo faktyczny czas do odwrotu zdradza wynik. [Regresje K4](../game/tests/gut/test_signature_regressions.gd).
- **Stan** — aktywna.

## L-028 · Raport · Powiązanie zdarzenia z krokiem

- **Źródło** — kontrola dotykowa LL-025 na dziedzińcu.
- **Błąd i przyczyna** — zestawienie zamiaru i wykonania według numeru wiersza przypisywało szczekanie psa oraz alarm do następnych kart planu.
- **Reguła** — przy starcie karty zapisz indeks intencji i źródło decyzji. Zdarzenie świata nie przesuwa planu. Odruch i odwrót mają własne oznaczenia.
- **Kontrola** — [test porównania](../game/tests/gut/test_report_rules.gd) dodaje zdarzenie świata, decyzję, kartę B i odwrót. Sprawdza też pominiętą intencję.
- **Stan** — aktywna.
- **Rozszerzenie po review PR #120** — sekunda nie identyfikuje zdarzenia. Wybieraj konkretny wpis przyczyny. Zapisuj rozpoczęte i przerwane akcje osobno od ukończonych. Porównuj pominięcie z planem. [Regresje odtwarzacza](../game/tests/gut/test_report_regressions.gd) obejmują też nawigację między zdarzeniami, koniec osi i pauzę po utracie aktywności.

## L-029 · Archiwum · Brakujące dane historyczne

- **Źródło** — review PR #120, LL-025.
- **Błąd i przyczyna** — brak wariantu w starym raporcie oznaczał zamek, a brak stanu umowy w nowym raporcie powodował błąd skryptu.
- **Reguła** — wariant odtwarzaj z zapisu danej wizyty. Przy braku dowodu pokaż nieznane miejsce. Sprawdź wymagane pola i typy przed odczytem, uwzględniając starszy format.
- **Kontrola** — [testy zapisu](../game/tests/gut/test_report_save.gd) sprawdzają oba warianty sprzed wprowadzenia ocen, reset umowy i odrzucenie niekompletnego raportu.
- **Stan** — aktywna.

## L-030 · Audio · Próba i powtórka

- **Źródło** — review PR #121, LL-026.
- **Błąd i przyczyna** — warunek oceny wizyty pomijał próbę. Ostatnie napisy zależały od ruchu kursora, a poza szybkim tempem dwa zdarzenia mogły odtworzyć ten sam efekt jednocześnie.
- **Reguła** — podłącz obie trasy do wspólnego odtwarzacza sygnałów. Oddziel czas napisów od pozycji kursora. Zachowuj opis każdego zdarzenia przed połączeniem dźwięków według tiku i identyfikatora.
- **Kontrola** — [próba, restart i koniec](../game/tests/gut/test_audio_visit.gd) oraz [kilka zdarzeń w jednym tiku](../game/tests/gut/test_audio_replay.gd). Sprawdź również różne tiki przekroczone w jednej klatce.
- **Stan** — aktywna.

## L-031 · Ustawienia · Wyjście po błędzie zapisu

- **Źródło** — review PR #121, LL-026.
- **Błąd i przyczyna** — ponowne zamknięcie panelu próbowało zapisać ustawienia mimo zmiany etykiety przycisku na „Wyjdź bez zapisu”.
- **Reguła** — po błędzie rozróżniaj odrzucenie zmian i ponowienie zapisu. Zablokuj automatyczne ponowienie w tle i odtwórz ostatnie trwałe wartości także w działającym mikserze.
- **Kontrola** — [test chwilowej awarii](../game/tests/gut/test_audio_visit.gd) przywraca możliwość zapisu przed wyjściem i sprawdza utratę fokusu oraz restart.
- **Stan** — aktywna.

## L-032 · Symulacja · Weryfikacja wpływu ziarna

- **Źródło** — review PR #124, LL-030.
- **Błąd i przyczyna** — wszystkie początkowe scenariusze miały jawne ziarna, lecz żadna akcja nie wykonywała rzutu.
- **Reguła** — dla tej samej czynności sprawdź ziarna po obu stronach progu. Potwierdź rzut, decyzję i wykonanie alternatywy w śladzie.
- **Kontrola** — [testy integralności](../scripts/ci/test_golden_integrity.py) sprawdzają oba wyniki A08, diagnostykę uszkodzonej fazy i zmian kodowania oraz ograniczenie zapisu do katalogu kandydatów.
- **Review [#137](https://github.com/shivetay/ll/pull/137) · LL-039** — Porównaj pierwszą ukończoną próbę z przebiegiem po przerwaniu. Zamroź szansę na starcie, pobierz los dopiero przy rozstrzygnięciu. [Regresje kluczy](../game/tests/gut/test_key_regressions.gd).
- **Stan** — aktywna.

## L-033 · Android · Dane w AAB

- **Źródło** — LL-031, [pierwsza próba eksportu](https://github.com/shivetay/ll/actions/runs/50478710222).
- **Błąd i przyczyna** — weryfikator oczekiwał danych w module base. Eksport Gradle Godota 4.6 umieszcza je w assetPackInstallTime.
- **Reguła** — przy zmianie szablonu sprawdź układ modułów w bundletool i porównaj pliki z repozytorium po pełnej ścieżce w archiwum.
- **Kontrola** — [test weryfikatora](../scripts/android/test_bundle.py) sprawdza poprawne, brakujące i zmienione dane. CI weryfikuje prawdziwy AAB.
- **Stan** — aktywna.

## L-034 · Android · Odbiór aktualizacji profilu

- **Źródło** — review PR #125, LL-031.
- **Błąd i przyczyna** — proces gry pozostawał aktywny również przy błędzie inicjalizacji. Test pomijał visits i ledger oraz numer wersji pierwszej instalacji.
- **Reguła** — przy obu uruchomieniach sprawdź wersję z systemu, świeże potwierdzenie odczytu niezerowego profilu przez grę i komplet aktywnej rewizji względem manifestu.
- **Kontrola** — [regresje aktualizacji](../scripts/android/test_update.py) oraz [próba na emulatorze](../scripts/android/update.sh).
- **Stan** — aktywna.

## L-035 · CI · Odmowa ręcznej akceptacji

- **Źródło** — LL-032, test lokalny warunków uruchomienia na Bash 3.2.
- **Błąd i przyczyna** — po niespełnionym warunku złożonym w podwójnych nawiasach skrypt z samym `set -e` wykonał następny warunek i zakończył się sukcesem.
- **Reguła** — przy niespełnionym warunku akceptacji zakończ skrypt jawnym kodem błędu. Sprawdź każdy warunek osobno przy poprawnych pozostałych danych.
- **Kontrola** — [test warunków ręcznej akceptacji](../scripts/android/test_internal.py) wykonuje pierwszy krok workflow przed checkoutem.
- **Stan** — aktywna.

## L-036 · Android · Weryfikacja kandydata po pobraniu

- **Źródło** — przegląd PR #126, LL-032.
- **Błąd i przyczyna** — metadane mogły opisywać inną wersję AAB, lista przebiegów mogła się zdezaktualizować w trakcie pobierania, a aktywny proces mógł wyświetlać błąd wczytania profilu.
- **Reguła** — sprawdzaj manifest pobranego pakietu i odśwież stan źródła przed akceptacją. W wersji bez diagnostyki potwierdź odczyt profilu przez zapis konkretnej zmiany z interfejsu.
- **PR #142** — Gdy emulator nie odnajduje wejścia, sprawdź zrzut LL032-emulator-screen pod kątem okna systemowego. Dla AAB uruchom nowy przebieg zamiast ponawiać zużyty numer wersji. [Test wykluczeń](../scripts/android/test_bundle.py) obejmuje moduł bazowy i paczkę zasobów instalowaną z grą.
- **Kontrola** — [testy akceptacji](../scripts/android/test_acceptance.py), [testy profilu](../scripts/android/test_update.py) oraz [próba na emulatorze](../scripts/android/update.sh).
- **Stan** — aktywna.

## L-037 · Zapis · Tożsamość profilu i historia nagród

- **Źródło** — przegląd PR #127, LL-033.
- **Błąd i przyczyna** — numer rewizji powtarzał się między slotami, a sprawdzanie odpowiedzi tworzyło usunięty profil. Niepełna historia pozwalała powtórzyć wypłatę. Nowa postać obniżała limit starego planu B.
- **Reguła** — wiąż operację z pełną migawką źródłową i sprawdzaj wynik bez tworzenia profilu. Rozliczaj tylko potwierdzoną historię. Sprawdzaj limity starego planu przy wznowieniu i po rozpoczęciu następnego zlecenia.
- **Review #140** — Po zapisie M1 i awarii zapisu profilu ukryj raport także w poczcie. Sprawdź ponowienie z [licznika](../game/tests/gut/test_countdown_regressions.gd) i po [restarcie](../game/tests/gut/test_player_save.gd). Porównaj identyfikator, ślad i liczbę wypłat.
- **Review #141** — Po zamknięciu zlecenia sprawdź start z drugiego profilu. Wznów próbę z zapisanego zamiaru bez wypłaty. Przywróć profil z krótszą serią porażek i sprawdź odmowę użycia sprzętu oraz bezpłatną rezygnację. [Regresje Burzowej nocy](../game/tests/gut/test_storm_regressions.gd) obejmują też podpowiedzi zależne od wykonanych kroków.
- **Kontrola** — [pięć regresji Księgi](../game/tests/gut/test_player_review.gd) i [utrata odpowiedzi po zapisie](../game/tests/gut/test_player_save.gd).
- **Stan** — aktywna.

## L-038 · Poczta · Odczyt raportu a historia skoku

- **Źródło** — LL-034, pełny przebieg testów po podłączeniu poczty.
- **Błąd i przyczyna** — zapis odczytu w archiwum zmieniał rewizję M1 przy oglądaniu raportu. Test samej liczby nowych listów pomijał ten efekt. W review PR #128 okazało się, że również poprawa planu drugiej wizyty oznaczała raport dla wszystkich slotów, a po utracie odpowiedzi zanikało powiązanie z profilem.
- **Reguła** — przechowuj nowe potwierdzenia w aktywnym profilu. Porównaj całą migawkę M1 przed i po odczycie oraz sprawdź inny slot. Przy poprawie planu sprawdź odczyt na obu profilach i odtwórz utratę odpowiedzi po zapisie.
- **Kontrola** — [poczta](../game/tests/gut/test_hideout_mail.gd), [odtwarzanie raportu](../game/tests/gut/test_report_screen.gd) i [powrót do kryjówki](../game/tests/gut/test_hideout_return.gd).
- **Stan** — aktywna.

## L-039 · Gospodarka · Sprzęt i zapis treningu

- **Źródło** — testy LL-035 i przegląd PR #130.
- **Błąd i przyczyna** — policzenie wszystkich egzemplarzy pozwalało sprzedać ostatni sprawny wytrych. Okresowy zapis czasu zamykał potwierdzenie zakupu.
- **Reguła** — przy sprzedaży sprawdź możliwość użycia pozostałych egzemplarzy. Odśwież rewizję potwierdzenia wyłącznie po własnym zapisie zegara ze zgodną migawką. Po zmianie profilu lub warunków wymagaj ponownego wyboru.
- **Reguła po przeglądzie** — przed zamrożeniem wyposażenia rozlicz historię wizyt i zakończony trening w usłudze. Po zmianie rewizji ponów potwierdzenie. Zachowaj edytowany panel i odśwież prognozę po próbie. Weryfikuj XP według poziomu i uprawnienia z początku ćwiczeń.
- **Review #140** — Przy konfiskacie sprawdź [ostatni sprawny wytrych](../game/tests/gut/test_settlement_rules.gd) na progu 9/10 HP. Porównaj [końcowe saldo z premią Hugona](../game/tests/gut/test_library_save.gd) z bilansem po restarcie. Dwa zwiady to 1440 minut aktywności i jedna premia XP.
- **Kontrola** — [regresje rozliczeń i planera](../game/tests/gut/test_economy_regressions.gd), [zapasy](../game/tests/gut/test_economy_stock.gd), [potwierdzenie](../game/tests/gut/test_economy_ui.gd) i [obie wizyty](../game/tests/gut/test_economy_visit.gd).
- **Stan** — aktywna.

## L-040 · Miasto · Znaczniki i obszary dotyku

- **Źródło** — korekta właściciela LL-036, PR #131.
- **Błąd i przyczyna** — regularna siatka fasad pokazywała menu, ale nie pozwalała powiązać lokacji z układem ulic.
- **Reguła** — dla mapy miasta użyj wspólnego rzutu z góry. Pozycję podpisu i obszaru dotyku wylicz z punktu na budynku. Po zmianie ilustracji sprawdź każdy punkt w wyrenderowanym widoku PL i EN.
- **Kontrola** — [test mapy](../game/tests/gut/test_city_services.gd) sprawdza osiem rozłącznych pól w granicach ilustracji i oddzielny kalendarz. W Godocie kliknij również same znaczniki.
- **Stan** — aktywna.

## L-041 · Echa · Skutki zdarzeń

- **Źródło** — kontrola raportu LL-036.
- **Błąd i przyczyna** — nazwa BROKEN opisuje wytrych. Użycie jej przy naliczaniu szkody drzwi przypisywało graczowi dodatkową czujność.
- **Reguła** — sprawdź, który obiekt zmienia wykonanie karty. Wyważenie potwierdza efekt trace po udanej akcji. Jedno zdarzenie nie może jednocześnie naliczyć szkody i pozostawienia tych samych drzwi otwartych.
- **Review #132** — przy wznowieniu sprawdź właściciela raportu i szkicu, a przy zakupie powiąż ofertę z wizytą. Reset zamyka bieżące Echo bez zmiany historycznej oceny. Przed pobraniem opłaty za rezerwację sprawdź również reputację, bo ranga może utrzymać się poniżej progu zakupu.
- **Kontrola** — [zmiana profilu, reset i rezerwacja](../game/tests/gut/test_echo_regressions.gd), [skutki alarmu i A08](../game/tests/gut/test_echo_history.gd) oraz [granice opisu w obu językach](../game/tests/gut/test_echo_ui.gd).
- **Stan** — aktywna.

## L-042 · Biblioteka · Potwierdzenie i dostępność

- **Źródło** — review PR #133, LL-037.
- **Błąd i przyczyna** — plan Samuela odziedziczył mnożnik informatora. Komunikat błędu zastępował wycenę, a przycisk zwrotu zajmował miejsce wypożyczenia. Kalendarz pomijał ponowną dostępność po porażce.
- **Reguła** — sprawdzaj progi cen dla każdego sprzedawcy, zachowaj aktualną cenę obok komunikatu i rozdziel pola dotyku przeciwnych działań. Pokazuj zarówno koniec blokady, jak i pierwszy możliwy dyżur z tej samej reguły co oferta.
- **Review #134** — rozdziel także nawigację i płatny zakup. Wznów zamiar M0 z datą zakupu późniejszą niż powrót ze scenariusza. Sprawdź osobno status wybranej relacji i wynik całego tematu, rzeczywistą ważność na obu ekranach zakupu oraz powrót do zaznaczonej notatki.
- **Review #135** — powiąż potwierdzenie z ekranem i jego rewizją. Sam token profilu nie zmienia się po anulowaniu. [Testy karty](../game/tests/gut/test_contract_ui.gd) sprawdzają rozłączne pola dotyku, stary przycisk po ponownym wejściu i termin aktywnej umowy w kalendarzu. [Test budżetu](../game/tests/gut/test_contract_rules.gd) rezerwuje czas na kolejne obowiązkowe wizyty i porównuje dokładny termin z brakiem jednej minuty.
- **Kontrola** — [zapis M0, zakupy i powrót do mapy](../game/tests/gut/test_study_regressions.gd), [ceny, ponowienie, dotyk i terminy PL/EN](../game/tests/gut/test_library_regressions.gd).
- **Stan** — aktywna.

## L-043 · Generator · Walidacja mapy po przypisaniu funkcji

- **Źródło** — przegląd PR #142, LL-041.
- **Przyczyna** — brak pola powodował błąd skryptu i zwrot pustego tekstu traktowanego jak sukces. Zgodne gniazda nie zapewniały wymaganego sąsiedztwa. Wczesny wybór celu pomijał stałe pomieszczenia.
- **Kontrola** — przed odczytem sąsiadów sprawdź strukturę całej mapy. Porównaj wynik po przestawieniu danych i ponownie oblicz skrót. W [regresjach map](../game/tests/gut/test_map_regressions.gd) zmień typ pomieszczenia bez zmiany przejść i porównaj głębokość celu ze stałą częścią szablonu.
- **Stan** — aktywna.
- **Review #143** — powtórz kontrolę dojść po zajęciu sąsiednich pól przez całą obsadę. Sprawdź zgodność funkcji aktora z interakcją oraz wariant bez danych wymaganych przez dodatkowe obiekty. Na granicy doby porównaj wiedzę przy zachowaniu i ponownym utworzeniu instancji. [Regresje obsady i wiedzy](../game/tests/gut/test_world_regressions.gd).
- **Review #144** — sprawdź oba pola bramy przy granicznym czasie i dostęp do źródła klucza przy wejściu inną bramą. Porównaj trasę po oczekiwaniu z trasą przy obsadzie wygenerowanej w dniu wizyty. Uszkodź również bloki spoza chwili rozmowy oraz obiekt rozmówcy. [Regresje walidatora](../game/tests/gut/test_validation_regressions.gd).
- **Review #145** — sprawdzaj zajętość pierwszego pola już w sekundzie zero. Porównuj wykonane obowiązki z niezależnym opisem wymagań. Przetestuj wykonawcę z niepełnym planem, a agregator z powtórzeniami i z planami spełniającymi różne części progu. [Regresje prób](../game/tests/gut/test_trial_regressions.gd).
- **Review #146** — przed zużyciem narzędzia porównaj oba pola przejścia z kolejnymi polami planu. Sprawdź wiedzę od chwili uzyskania do zakończenia zwrotu także przy jawnej bramie. Przetestuj mieszanie wariantów w obu kolejnościach oraz przyczyny odmowy każdej metody przy zbyt krótkim oknie. [Regresje A08](../game/tests/gut/test_access_regressions.gd).
- **Review #147** — porównaj dwa profile z różnym stanem narzędzia i dwa terminy dowodu. Przelicz plan osobisty jako referencyjny. Stan sprzętu wyprowadź z użyć w każdej próbie, także przerwanej. Sprawdź próg utrzymania rangi i zmierz pola przy maksymalnych wartościach w PL i EN. [Regresje profili](../game/tests/gut/test_profile_regressions.gd) i [formularza](../game/tests/gut/test_profile_preview.gd).
- **Review #148** — odtwórz próbę po zmianie doby ze świata zwróconego przez selektor. Porównaj podgląd gracza z dowodami ważnymi przy wejściu. Sprawdź wadliwą migawkę także bezpośrednio w porównaniu profili. Podczas wyszukiwania zmień dane i ukryj panel. [Regresje wizyty](../game/tests/gut/test_candidate_regressions.gd) i [panelu](../game/tests/gut/test_candidate_frames.gd).
- **Review #149** — skróć dyżur tak, aby samo wyjście miało wystarczający zapas, ale zabranie przedmiotu już nie. Podmień trasę powrotną, bramę, metodę, K i próbki z innego dnia lub układu. Sprawdź wersję odmowy przed wyznaczeniem trasy i widok profilu bez zwiadu przy dostępnym wzorcu. [Regresje Targowiska](../game/tests/gut/test_market_regressions.gd) i [podglądu](../game/tests/gut/test_market_preview.gd).
- **PR 9 LL-041** — przy obliczeniach rozłożonych na klatki sprawdzaj także zmianę danych odczytanych z podglądu. Edycja listy pozycji lub zagnieżdżonego żądania nie może zmienić późniejszej próby. Sprawdź odmowę po kilku zaliczonych pozycjach. [Testy składu](../game/tests/gut/test_board_composition.gd) i [kompletności](../game/tests/gut/test_board_selection.gd).
- **Review #150** — sprawdź pełny przebieg z aktywnym treningiem zależnym od badań. Odtwórz odmowę przed próbą z numerem pozycji i bez niego. Po odrzuceniu sprawdź także zegar. Przy wyborze alternatywy porównaj metody zaliczone przez gracza na drugiej i trzeciej karcie, w tym progi sukcesów i zapasu. [Regresje tablicy](../game/tests/gut/test_board_regressions.gd) i [panelu](../game/tests/gut/test_board_preview.gd).
- **Review #151** — sprawdzaj wspólnie saldo na karcie i w szczegółach próby po zmianie oferty. Porównaj karę nominalną z możliwą zmianą przy R0, H100 i częściowym ograniczeniu. Dla modyfikatorów sprawdź też wykluczony typ przy poprawnej randze i K. [Karty PL/EN](../game/tests/gut/test_board_preview.gd), [limity](../game/tests/gut/test_board_pricing.gd) i [pilność](../game/tests/gut/test_offer_pricing.gd).
- **Review #152** — dla zachowanej oferty przelicz K z pierwotnego ziarna i bieżącego profilu. Zmień publiczny wynik w trakcie generowania, sprawdź kompletność przed pobraniem opłaty i porównaj odmowy podglądu z wykonaniem. Ponów zamknięcie z odstępami wokół ID. [Regresje odświeżania](../game/tests/gut/test_refresh_regressions.gd) i [panelu](../game/tests/gut/test_refresh_preview.gd).
- **Review #153** — przed publikacją porównaj rewizję sesji także po anulowaniu i odtworzeniu z tym samym numerem generacji. Po obu przejściach przez H75 sprawdź zachowane układy, limit i historię. Odtwórz utratę obu indeksów M1 przy istniejących danych oraz starszą umowę podpisaną na granicy licznika. [Przerwania](../game/tests/gut/test_board_interruptions.gd), [zajętość](../game/tests/gut/test_board_occupancy.gd) i [zapis](../game/tests/gut/test_board_storage.gd).
- **PR 13 LL-041** — przy zmianie liczby ofert sprawdź tożsamość przesuniętej karty po awansie i spadku rangi, również po restarcie. Wymuś brak rezerwy po kilku poprawnych pozycjach i porównaj cały zapis. [Profile](../game/tests/gut/test_board_repair_profiles.gd), [zapis](../game/tests/gut/test_board_repair.gd).
- **Review #154** — przejdź przez próg H75 z kartą zachowaną z poprzedniej generacji, zrestartuj grę i sprawdź jej powrót z awansem oraz bez niego. Sprawdź nieznaną rolę i poprawną rolę na złej pozycji. Zmień zapis z drugiego panelu przed podpisaniem i przed zwróceniem żądania rezerwy. [Zapis](../game/tests/gut/test_board_repair.gd) i [panel](../game/tests/gut/test_board_repair_preview.gd).
- **PR 14 LL-041** — przy podglądzie debug sprawdź obecność zasobów i wejścia w Debug oraz ich brak w Release. Porównaj stan i token profilu po obejrzeniu wszystkich kart. Zmierz prostokąty tekstu w obu językach, w tym zerowe kary. [Testy podglądu](../game/tests/gut/test_trial_board.gd) i [izolacji AAB](../scripts/android/test_bundle.py).
- **Review #155** — przy pustych danych i uszkodzonej karcie w dalszym zestawie sprawdź powrót z kryjówki. Porównaj karę przy R0 ze zwolnieniem w Burzową noc. Sprawdź premię na każdej karcie z K równym limitowi, także po zmianie roli. [Regresje tablicy próbnej](../game/tests/gut/test_trial_board.gd).
- **PR 15 LL-041** — przy zwiadzie przez świt sprawdź dzień obsady oddzielnie od dnia zlecenia. Przetestuj świat wizyty zawierający tylko fakt o bramie. Porównaj szkic po zmianie nieznanej bramy i dyżuru oraz minutę przed każdym wygaśnięciem i na jego granicy. [Testy rozpoznania](../game/tests/gut/test_trial_scout.gd).
- **Review #156** — sprawdź nazwy całego katalogu NPC w PL i EN oraz prawidłowe warianty spoza paczki przykładów. Zamień szkice dwóch ofert i zmień dane zwróconego widoku. Osobno sprawdź niepoprawne pola z przeliczoną sumą zestawu. [Testy spójności](../game/tests/gut/test_trial_integrity.gd) i [struktury](../game/tests/gut/test_trial_scout.gd).
- **PR 16 LL-041** — wybierz bramę ze zwiadu, przejdź do innej oferty i wróć. Po wygaśnięciu sprawdź nie tylko brak znacznika, lecz także opis wejścia i wyjścia oraz możliwość cofnięcia. Porównaj stan i rewizję profilu po zmianie próbnego sprzętu. [Reguły](../game/tests/gut/test_trial_zone_plan.gd) i [ekran](../game/tests/gut/test_trial_zone_screen.gd).
- **Review #157** — sprawdź status tej samej decyzji przed zwiadem, po nim i na obcej karcie. Zmień treść oferty przy zachowanym ID. Dla sąsiednich bram kliknij po obu stronach granicy i w punkcie remisowym na dwóch układach o różnej kolejności przycisków. [Model](../game/tests/gut/test_trial_zone_plan.gd) i [kliknięcia](../game/tests/gut/test_trial_zone_screen.gd).
- **Review #158** — po zmianie kolejności raportów przelicz sumę zestawu i sprawdź tożsamość każdego wyniku. Podaj sprzeczne agregaty oraz powtórzone ziarna. W PL i EN zweryfikuj werdykt niezależnie od obecności przyczyn porażek. [Raporty](../game/tests/gut/test_trial_reports.gd) i [ekran](../game/tests/gut/test_trial_zone_screen.gd).
- **PR 18 LL-041** — oddziel ziarno wykonania od próbek prognozy. Przerwij symulację po zużyciu sprzętu i po zdobyciu przedmiotu, zanim gracz odda klucz. Porównaj wykonane czynności i stan sprzętu z raportem. [Wykonanie](../game/tests/gut/test_trial_execution.gd) i [odtwarzanie](../game/tests/gut/test_trial_playback.gd).
- **Review #159** — sprawdź zużycie przy zerowym zapasie i po użyciu jednej z dwóch sztuk. Przerwij symulację na końcu każdej akcji, także po dojściu do celu. Po przeliczeniu sumy zestawu sprawdź sprzeczne czasy i powody. Wywołaj stare przyciski po ponownym otwarciu identycznego planu oraz po restarcie powtórki. [Regresje przebiegu](../game/tests/gut/test_trial_run_regressions.gd) i [sterowania](../game/tests/gut/test_trial_playback.gd).
- **PR 19 LL-041** — przerwij zapis przed publikacją i zgub odpowiedź po publikacji. Po ponownym otwarciu porównaj raport, rewizję i stan gracza. Sprawdź też próbę zapisu ze starej sesji i spoza profilu autora. [Testy podpisanej umowy](../game/tests/gut/test_signed_visit.gd).
- **Review #160** — podpisz umowę przed zmianą wersji generatora i wykonaj ją dopiero po zmianie. Sprawdź obcy identyfikator oraz uszkodzone kroki po przeliczeniu sumy raportu. W panelu wywołaj porównanie między podpisaniem i wykonaniem, następnie sprawdź tożsamość magazynu oraz zapis wyniku. [Trasy](../game/tests/gut/test_signed_routes.gd), [raporty](../game/tests/gut/test_signed_visit.gd) i [panel](../game/tests/gut/test_board_archive_preview.gd).
- **PR 20 LL-041** — po rozliczeniu wczytaj tablicę i podpisz następną ofertę. Ponowne utworzenie bohatera z formularza zerowało księgę i resztę minut. Porównaj bilans, wpis poprzedniej umowy i minuty także po kolejnym podpisie. [Panel](../game/tests/gut/test_board_archive_preview.gd) i [zapis](../game/tests/gut/test_technical_settlement.gd).
- **Review #161** — po rozliczeniu porównaj i zapisz formularz bez zmian oraz po zmianie samego rozgłosu. Porównaj cały profil, bohatera i księgę także po następnym podpisie. Na końcu kalendarza sprawdź ostatnią dozwoloną minutę, odmowę bez zużycia ochrony i starszą umowę po utracie odpowiedzi. [Panel](../game/tests/gut/test_board_archive_preview.gd) i [granice kalendarza](../game/tests/gut/test_board_calendar_preview.gd).
- **PR 21 LL-041** — przy publikacji gotowych wariantów sprawdzaj osobno unikalność ziaren oraz podpisów map. Rodzina i K zmieniają mapę, ale same nie zmieniają ziarna umowy. Porównaj cały katalog z wynikiem selektora w CI.
- **Review #162** — sprawdzaj dwa dotknięcia tej samej współrzędnej po przebudowie ekranu. Wysłanie dwa razy sygnału starego przycisku pomija nowy przycisk pod palcem. Po powrocie z innego ekranu sprawdź stan umowy, aktualność wyceny i anulowanie potwierdzenia.
- **PR 22 LL-041** — przed przekazaniem wspólnej symulacji na Androida sprawdź wynik eksportu obu presetów. Wtyczka edytora może pominąć pliki JSON mimo ich jawnego uwzględnienia w presecie. Porównaj bajty danych z repozytorium i wykonaj podpis z wyeksportowanych zasobów. Przy wczytywaniu sprawdzaj też powiązanie mapy, dnia i faktu ze zleceniem po ponownym obliczeniu sumy kontrolnej.
- **Review #163** — sprawdź termin umowy podczas oczekiwania w mieście, po przerwanym zapisie i po otwarciu starszego profilu. Zmiana rewizji podczas treningu powinna anulować stare potwierdzenie i pozostawić dostęp do umowy. Zweryfikuj komunikat blokady M1 dla każdego źródła blokady. Po zmianie zawartości świata przelicz jego sumę i sprawdź odrzucenie uszkodzonej struktury.
- **PR 23 LL-041** — przy przesunięciu startu sprawdź jednocześnie termin umowy, ostatni dzień map i zmianę dyżurów po świcie. Na profilu gracza przetestuj także posiłek i trzeci powrót uruchamiający dostawę. Profil techniczny nie obejmuje tych skutków miejskich.
- **Review #164** — sprawdź warunki rozliczenia przed ukryciem wyniku. Otwórz też starszy zapis z błędną liczbą czaszek i oczekującym wynikiem. Po zamknięciu sprawdź postęp biblioteki oraz próbę zmiany pierwszego raportu po drugim skoku, również po przeliczeniu sumy. Porównaj instrukcję licznika w PL i EN z faktycznie dostępnymi przyciskami.
- **PR 24 LL-041** — przy przejściu między ekranami porównaj pola dotyku również dla operacji usuwającej szkic. Drugi dotyk „Zaplanuj trasę” trafiał w wybór automatu. Sprawdź też próbę usunięcia trasy bezpośrednio w zapisie podczas odliczania oraz odmowę odczytu szkicu przez starszą wersję. [Interfejs](../game/tests/gut/test_player_board_plan_ui.gd), [zapis](../game/tests/gut/test_player_board_plan.gd).
- **Review #165** — poprawna migawka mogła zawierać inne zmiany niż polecenie zapisu trasy. Odtwórz dozwoloną zmianę z żądania i porównaj cały zapis. Dla tej samej bramy i metody zamień wyniki 32 prób między drogą prostą i objazdem, a potem między kluczem i wyważeniem. Przy zapisie treningu odróżnij otwarty planer od potwierdzenia operacji. [Zapis](../game/tests/gut/test_player_board_plan.gd), [trasy](../game/tests/gut/test_player_board_plan_path.gd), [trening](../game/tests/gut/test_player_board_plan_ui.gd).
- **PR 25 LL-041** — przy rozliczeniu sprawdź cały przebieg i identyfikator wyniesionego przedmiotu. W testach podmień egzemplarz na inny tego samego rodzaju, usuń identyfikator ze zdarzenia i pomiń otwarcie zamka po ponownym przeliczeniu sumy. Sprawdź też przerwanie skoku między podniesieniem a wyjściem. [Testy](../game/tests/gut/test_player_board_item.gd).
- **Review #166** — podmień ziarno tablicy wraz ze wszystkimi pochodnymi i sprawdź je względem właściciela. Wywołaj rozliczenie bezpośrednio po równoczesnej zmianie stanowiska w umowie i raporcie. Połącz dwa niepełne zestawy prób dla różnych egzemplarzy oraz podaj błędny typ celu przed szukaniem ścieżki. Przy zmianie identyfikatora wykonania sprawdź starszy wynik w trakcie odliczania. [Rozliczenie](../game/tests/gut/test_player_board_item.gd), [symulacja](../game/tests/gut/test_player_board_item_world.gd), [migracja](../game/tests/gut/test_player_board_item_migration.gd).
- **PR 26 LL-041** — porównaj osiągnięte etapy z dowodami prób i śladem. Sprawdź przerwanie po zwrocie klucza, alternatywy w obu kolejnościach oraz próbę dopisania drugiego wariantu. Wagi na karcie sprawdzaj również przez liczbę wierszy w obu językach. Sam rozmiar etykiety nie wykrywa osamotnionej liczby w kolejnym wierszu. [Graf](../game/tests/gut/test_player_board_stages.gd), [widok](../game/tests/gut/test_player_board_item_ui.gd).
- **Review #167** — uruchom zwykłą trasę walk w świecie z przedmiotem umowy i policz wszystkie 32 próby. Zmień chwilę zwrotu na moment przed zabraniem i po wyjściu, a następnie usuń cel z trasy i przelicz jej identyfikator. Zestaw dowody z przedmiotem podpisanej wizyty. Dla ANY przestaw kolejność wymagań ALL i osobno sprawdź duplikaty. [Regresje](../game/tests/gut/test_player_board_stages_regressions.gd).
- **PR 27 LL-041** — przy zmianie typu oferty na stałej pozycji sprawdź wcześniejszą kartę aż do wypłaty i wymiany. Przy automatycznym zwrocie przerwij skok przed wyjściem i osobno podmień odbiorcę, egzemplarz oraz stan w potwierdzeniu. [Zapis](../game/tests/gut/test_player_board_recovery.gd), [symulacja](../game/tests/gut/test_player_board_recovery_world.gd).
- **Review #168** — zmień jednocześnie premię za limit rangi i kwotę w obu kopiach oferty. Sprawdź też prawidłowy limit po zmianie rangi. Przed migracją wyklucz typy umów niedostępne w danym schemacie, bo odtworzenie celu ze śladu mogłoby dopisać brakujący zwrot. Podpisz dawną kartę bez otwierania tablicy. Porównaj postęp przy braku odbiorcy i braku potwierdzenia. [Wycena](../game/tests/gut/test_player_board_recovery.gd), [migracja](../game/tests/gut/test_player_board_item_migration.gd), [próby](../game/tests/gut/test_player_board_recovery_world.gd).
- **PR 28 LL-041** — komplet symulacji we wszystkich rodzinach nie dowodzi, że każda rodzina trafi na daną pozycję tablicy. Preferencja wcześniejszej karty zajmowała Targowisko. Zbierz rodziny z rzeczywistych publikacji dla wielu poziomów i ziaren, sprawdź też próg rozgłosu. [Regresja](../game/tests/gut/test_player_board_valuables_world.gd).
- **Review #169** — porównaj pola przycisków zapisu i automatu z oboma wejściami do edytora łupu. Po resecie umiejętności sprawdź komunikat z masą i limitem, blokadę startu i korektę. Uruchom symulację bez planera oraz wykonaj tę samą trasę po obniżeniu udźwigu. Sam limit katalogu nie uwzględnia masy klucza ani narzędzia. [Ekrany](../game/tests/gut/test_player_board_item_ui.gd), [symulacja](../game/tests/gut/test_player_board_valuables_world.gd).
