# Lockpick Lords — backlog GitHub do wydania 1.0.0 na Androida

Dokumentacja techniczna 2.4 z 11.12.2026, zwłaszcza §2.9, §6, §20–22. Każdy wiersz z polem wyboru to jedno proponowane GitHub Issue. Nagłówki odpowiadają kamieniom milowym. LL-xxx to stałe identyfikatory lokalne, niezależne od numerów GitHub. Po tytule podano sprawdzalny warunek odbioru.

- **P0** blokuje premierę. **P1** należy do planu bazowego, przesunięcie wymaga decyzji zakresowej. **Warunkowe** realizujemy tylko po przyjęciu odpowiedniego wariantu.
- Przy zakładaniu issue użyj tytułu z ID i przypisz milestone oraz etykiety obszaru i priorytetu. Numery w nawiasach kwadratowych wskazują bezpośrednie zależności. Po utworzeniu zgłoszeń dopisz linki.
- Zamknięcie zadania wymaga przeglądu zmian i dowodu odbioru w issue (wynik testu, nagranie, pomiar lub zaakceptowana decyzja). Dla UI sprawdź PL/EN oraz telefon w poziomie. Dla zmian zapisu dołącz test migracji.
- [GDD 3.0 i projekt startowy](docs/start/01-gdd.md) porządkują zakres solo. Po jednym szkoleniu gracz wybiera zlecenia. Planer punktowy, przygotowanie, neutralny licznik, wynik i opcjonalna powtórka. [ADR 0001](docs/adr/0001-solo.md) zastępuje wcześniejszy kierunek kampanii i PvP.
- [Zakres 1.0](docs/adr/0002-zakres-solo.md) prowadzi przez M0, M1, M2, M2b i M3 do M5 oraz M6. Z M4 obowiązują prywatność oraz dobrowolne reklamy z nagrodą. Zakupy i ich zaplecze odkładamy. Integracje dodatkowe wymagają decyzji przed betą. W odłożonych grupach priorytety i czasy dotyczą wyłącznie ich przyszłej realizacji. Dotychczasowe szacunki tygodniowe wymagają aktualizacji po M0.

## M0 — pierwszy commit i grywalny prototyp (5–7 tygodni)

- [x] **LL-001 · P0 · repo · Utworzyć szkielet projektu** — pierwszy commit zawiera projekt Godot 4.6.x, scenę Boot, katalogi z §6.2, reguły Git/LFS, README i backlog. Bez sekretów i artefaktów eksportu.
- [x] **LL-002 · P0 · build · Zweryfikować środowisko** [001] — przypiąć poprawkę 4.6.x i szablony eksportu, uruchomić Boot z czystego klona i headless, sprawdzić pobranie przykładowego zasobu LFS. [PR #95](https://github.com/shivetay/ll/pull/95).
- [x] **LL-003 · P0 · design · Zatwierdzić zakres 1.0** [001] — rozpatrzyć D1–D11 i §3.10 z GDD, ustalić wydawany zestaw treści, ekonomię i monetyzację. Zweryfikować zależności solo. [Decyzje](docs/adr/0002-zakres-solo.md) · [#3](https://github.com/shivetay/ll/issues/3).
- [ ] **LL-004 · P0 · release · Przygotować konto Play Console** [003] — potwierdzić typ konta, rozpocząć weryfikację, ustalić własny applicationId, wymagania testów i plan rekrutacji. Nie używać domeny przykładowej.
- [ ] **LL-005 · P0 · ci · Uruchomić GitHub Actions dla PR** [002] — import projektu, start headless i testy GUT lub GdUnit4 przechodzą na czystym runnerze. Błędny test blokuje PR.
- [ ] **LL-006 · P0 · sim · Zdefiniować dane wejściowe** [002] — wersjonowane przykłady zamku, kontraktu, faktów, planu i profilu z §8–11 przechodzą walidację. Błędne ID i połączenia zwracają lokalizację błędu.
- [ ] **LL-007 · P0 · sim · Zbudować deterministyczny zegar i RNG** [006] — stały tik, precyzja ×1000, osobne strumienie PCG32 i zapis śladu dają identyczne hashe na arm64 i x86_64.
- [ ] **LL-008 · P0 · map · Przygotować zamek testowy** [006] — jedna kondygnacja, dwa wejścia, 6–10 punktów, 2–4 strażników, zmiana warty i prosta pułapka. Siatka A* omija ściany.
- [ ] **LL-009 · P0 · ai · Dodać harmonogram i percepcję straży** [007,008] — patrol reaguje na hałas i widok, ściana ogranicza stożek, rozrzut zmiany warty jest odtwarzalny. Ślad zapisuje powody reakcji.
- [ ] **LL-010 · P0 · sim · Oddzielić wiedzę od świata** [008] — dwie strefy z mgłą, pogłoski i potwierdzone fakty. Planer i podgląd nie zdradzają ukrytych przejść ani osób.
- [ ] **LL-011 · P0 · ui · Złożyć pierwszy planer** [009,010] — wybór wejścia i czasu, automatyczna trasa do celu i wyjścia, pięć kart z czekaniem, walidacja trasy i podgląd osi czasu działają dotykiem.
- [ ] **LL-012 · P0 · sim · Wykonać pierwszy skok headless** [011] — próba używa wiedzy gracza, wykonanie pełnego świata. Ten sam plan i seed dają ten sam wynik, powtórka wskazuje przyczynę wykrycia.
- [ ] **LL-013 · P0 · ux · Sprawdzić prototyp na telefonie** [012] — tester planuje i poprawia porażkę bez sterowania w czasie rzeczywistym. Zapisać przeszkody, czas i decyzję o przejściu do M1.

## M1 — jeden kompletny zamek (8–9 tygodni)

- [ ] **LL-014 · P0 · art · Zbudować zestaw pixel art** [013] — oddzielne kafle TileMapLayer, postacie, ikony, font PL/EN, stany kart i atlas według wariantu 4. Mapa oraz powtórka korzystają z tych samych współrzędnych.
- [ ] **LL-015 · P0 · core · Dodać usługi i zapis offline** [006] — interfejsy §6.2 mają lokalne implementacje testowe. Profil, wiedza i plan zapisują się atomowo, migracja i odtworzenie kopii działają po przerwaniu zapisu.
- [ ] **LL-016 · P0 · recon · Wdrożyć rozpoznanie** [010,015] — mapa od klienta, kupno faktów i własny zwiad aktualizują notatnik, koszt i mgłę. Znany cel pozwala pominąć zwiad.
- [ ] **LL-017 · P0 · sim · Obsłużyć 14 akcji A01–A14 z §2.4.1** [012] — każda karta ma test dostępności, koszt, czas, hałas i efekt. UI pokazuje przyczynę blokady i składniki szansy.
- [ ] **LL-018 · P0 · sim · Dodać plan B i odruchy** [017] — respektować limit slotów, wykonać zapasową akcję po błędzie, a bez niej odwrót. Test wyklucza pętlę reguł.
- [ ] **LL-019 · P0 · ai · Zintegrować alarmy i przeszkody** [017] — światło, zamki, pułapki i pościg zmieniają przebieg. Nieznana pułapka trafia do raportu i wiedzy po odkryciu.
- [ ] **LL-020 · P1 · ai · Rozszerzyć symulację poza prosty zamek** [019] — scenariusze z psem, wiatrem i cywilami mają osobne testy. Proste mapy MVP działają bez tych elementów.
- [ ] **LL-021 · P0 · ui · Dopracować planer dotykowy** [014,016,018] — wybór punktu otwiera dolną talię, oś pokazuje konflikty, zmiana godziny przesuwa patrole. Działają cofanie, ponawianie i wznowienie planu.
- [ ] **LL-022 · P0 · sim · Obliczać ocenę w tle** [019,021] — oddzielić ryzyko nieznane od szansy i schwytania. Po edycji anulować stare wyniki. Próba nie zmienia ekwipunku ani seeda wizyty.
- [ ] **LL-023 · P0 · ui · Przygotować torbę i sakiewkę** [022] — cztery bazowe sloty, stosy, stan narzędzi, sugestia łapówek i blokada startu przy brakach. Potwierdzenie zamraża wyposażenie.
- [ ] **LL-024 · P0 · core · Uruchomić licznik skoku** [023] — neutralny licznik 30–180 s bez pomijania, wynik utrwalony przed odliczaniem, brak podglądu zdarzeń, pasek w siedzibie i mieście, blokada drugiego skoku. Restart nie zmienia wyniku ani nie powiela wypłat.
- [ ] **LL-025 · P0 · ui · Wyświetlić wynik i powtórkę** [024] — cztery wyniki z §2.7, bilans, do trzech przyczyn, nowe fakty, poprawa planu i archiwum. Pauza, przewijanie, skoki do zdarzeń i ×1–×8 czytają zapisany ślad.
- [ ] **LL-026 · P1 · audio · Udźwiękowić wizytę** [025] — osobne suwaki muzyki i efektów, napisy dla istotnych sygnałów i wyłączalne wibracje. Bez podpowiedzi podczas licznika.
- [ ] **LL-027 · P0 · qa · Odebrać pełną pętlę M1** [025] — na Androidzie bez sieci przejść od rozpoznania do raportu, wykonać porażkę i poprawę. Dołączyć nagranie i listę usterek.

## M2 — narzędzia i automatyzacja (5 tygodni)

- [ ] **LL-028 · P0 · editor · Zbudować edytor poziomów** [006,011] — autor definiuje strefy, obiekty, fakty, patrole i okna. Eksport i ponowne otwarcie zachowują dane, podgląd rozróżnia wiedzę pełną i startową.
- [ ] **LL-029 · P0 · solver · Wyszukiwać wykonalne plany** [018,019,028] — bot znajduje plan przy osiągalnej wiedzy i zasobach, odrzuca zablokowany cel, odróżnia wyczerpanie budżetu od dowodu braku rozwiązania.
- [ ] **LL-030 · P0 · ci · Kontrolować regresje symulacji** [005,029] — wzorcowe plany i seedy na obu architekturach, raport pierwszego rozbieżnego tiku, jawna akceptacja zmian wzorców.
- [ ] **LL-031 · P0 · android · Przygotować eksport testowy** [004,005] — przypiąć SDK/JDK i preset Android, zbudować podpisany AAB arm64, skonfigurować Play App Signing i bezpieczną kopię klucza. Test aktualizacji zachowuje profil.
- [ ] **LL-032 · P0 · ci · Dostarczać buildy wewnętrzne** [031] — chroniony workflow z rosnącym versionCode wysyła zatwierdzony build na ścieżkę wewnętrzną. Tester instaluje go ze sklepu.

## M2b — siedziba, miasto i progresja (8–10 tygodni)

- [ ] **LL-033 · P0 · meta · Zbudować profil gracza** [003,015,017] — XP, poziomy, PU, dziewięć ścieżek po sześć rang, limity statystyk, reputacja i rangi z histerezą przechodzą testy progowe. Maks. 40 PU, bez premii za niską rangę. VI wymaga zaliczenia próby po V i 4 PU.
- [ ] **LL-034 · P0 · ui · Połączyć siedzibę z usługami** [024,033] — skrzynia, stół, informacje, poczta z raportami i ofertami, umiejętności, ćwiczenia i warsztat mają działające przejścia. Po szkoleniu dostępne są też miasto i ekwipunek.
- [ ] **LL-035 · P0 · meta · Obsłużyć gospodarkę przedmiotami** [034] — zużycie i naprawa, receptury, trening i sprzedaż respektują zasoby oraz blokadę sprzętu w użyciu. Ponowne otwarcie nie dubluje efektów.
- [ ] **LL-036 · P0 · ui · Zbudować mapę miasta** [034,035] — paser, tawerna, sklep trzech profesji, władza, rynek i mistrzowie realizują transakcje z §2.3. Niedostępne miejsca pokazują warunek wejścia.
- [ ] **LL-037 · P1 · content · Dodać bibliotekę i „Poufne sprawy”** [003,036] — plany, receptury i pogłoski mają źródła, koszty, wymagane rangi i zaakceptowane nazwy lokacji.
- [ ] **LL-038 · P0 · meta · Obsłużyć kontrakty wieloetapowe** [016,036] — oferta, akceptacja, dni, okna wizyt, klucze i zwrot, czujność i wygasanie faktów działają po wznowieniu gry.
- [ ] **LL-039 · Po 1.0 · sim · Dodać karty zaawansowane** [038] — scenariusze kieszonkowe, odciski kluczy, przebrania i eliksiry z §10.2 mają testy sukcesu i porażki bez minigier.
- [ ] **LL-040 · P0 · meta · Rozliczać nagrody i kary** [025,038] — testy wszystkich wyników obejmują łup, zwrot sakiewki, XP, reputację, rozgłos, grzywnę i pomoc po serii porażek.
- [ ] **LL-041 · P0 · procgen · Generować zamki z ziarna** [029,038] — szablony i prefaby tworzą odtwarzalne oferty o zadanej trudności. Bot uwzględnia dostępność wiedzy i termin zwrotu kluczy.
- [ ] **LL-042 · P0 · procgen · Dostarczyć bank sprawdzonych seedów** [030,041] — CI waliduje wszystkie wpisy. Po przekroczeniu limitu prób urządzenie pobiera lokalny sprawdzony wariant bez blokady UI.

## M2c — usługi online i PvP (10–12 tygodni)

LL-043–051 są odłożone. W solo zachowujemy lokalną część LL-052, deterministyczny rdzeń i interfejsy usług. Ewentualne zakupy wymagają osobnego przeglądu backendu.

- [ ] **LL-043 · P0 · backend · Rozdzielić środowiska Supabase** [003,005] — migracje, Edge Functions, sekrety, monitoring i kopie są odseparowane dla testów i produkcji. Odtworzenie bazy testowej zostało sprawdzone.
- [ ] **LL-044 · P0 · auth · Obsłużyć opcjonalne konto** [015,043] — Credential Manager i Supabase Auth obsługują logowanie z nonce, odświeżenie, anulowanie, wylogowanie i konflikt profili. Kampania nadal działa offline.
- [ ] **LL-045 · P0 · db · Wdrożyć dane i uprawnienia PvP** [043] — tabele §15.5, RLS i pgTAP potwierdzają izolację profili, ukrycie planów oraz zakaz bezpośredniego zapisu sławy przez klienta.
- [ ] **LL-046 · P0 · backend · Zbudować weryfikator headless** [030,045] — obraz z tego samego commita co klient obsługuje kolejkę, wersje danych i ponowienia. Porównanie hashy dla zestawu referencyjnego przechodzi.
- [ ] **LL-047 · P0 · pvp · Rozliczać najazdy transakcyjnie** [044,046] — snapshot obrony, request_id, stawka i reveal_at są ustalane po stronie serwera. Dwa identyczne żądania dają jeden wpis i jedno rozliczenie.
- [ ] **LL-048 · P0 · pvp · Zbudować edytor obrony** [029,034,045] — gracz zapisuje szablon, trasy, zamki i pułapki. Serwer odrzuca przekroczony budżet i niedostępną skrzynię.
- [ ] **LL-049 · P0 · pvp · Połączyć dobór rywali z najazdem** [047,048] — trzy cele, rewanż, zastępcze kryjówki NPC, żetony zwiadu, zestaw ligowy, trzy stawki i ochrona nowicjuszy. Po czterech tygodniach M2c udokumentować test wewnętrzny.
- [ ] **LL-050 · P0 · pvp · Dodać cynki i limity** [049] — gra pokazuje koszt, czas oraz ocenę z cynkiem i bez. Testy obejmują limity powtarzanych ataków, blokowanie i zgłaszanie graczy.
- [ ] **LL-051 · P0 · pvp · Uruchomić ligi i sezony** [049] — ranking, historia sławy, kontrakty rankingowe, dziennik obrony z powtórkami i zamknięcie sezonu działają także przy remisie i ponowieniu zadania.
- [ ] **LL-052 · P1 · net · Obsłużyć powrót do gry i powiadomienia** [024] — lokalny licznik i raport działają bez sieci i zgody na powiadomienia. Część online z Realtime i FCM odłożona z LL-047.

## M3 — produkcja treści (12–16 tygodni)

- [ ] **LL-053 · P0 · content · Zbudować samouczek** [027,033] — 55 złota przy tworzeniu, +65 raz za szkolenie, +10 za sen kota, +35 przy pochodzeniu kupieckim. „Tajemnica zamkniętej skrzyni” uczy podstaw w jednym wznawialnym zadaniu. Po nim kryjówka i swobodny wybór. Wskazówki o czekaniu, planie B, mgle, hałasie i wiedzy dostępne dobrowolnie.
- [ ] **LL-054 · P0 · content · Przygotować pulę niezależnych zleceń solo** [003,030,040,053] — 10–12 lokalizacji, około 30 niezależnych kontraktów i dwa sprawdzone podejścia na lokalizację w ramach A01–A14. Osobno sprawdzić dziewięć bezpłatnych prób mistrzowskich, po jednej na ścieżkę.
- [ ] **LL-055 · P0 · content · Uzupełnić katalogi** [035,042] — co najmniej 40 prefabów, przedmioty, eliksiry, ceny i receptury przechodzą walidację odwołań oraz test balansu dla kilku profili.
- [ ] **LL-056 · Warunkowe · design · Integracja PvP odłożona poza zakres solo** [051,054] — ewentualny powrót do rywalizacji wymaga nowej decyzji zakresowej.
- [ ] **LL-057 · P0 · l10n · Domknąć PL/EN i dostępność** [014,036,054] — wszystkie teksty i fonty obsługują oba języki, skale 100/125/150%, wycięcia, kontrast, alternatywy dla koloru oraz listę kroków. Cele dotyku ≥48 dp.

## M4 — integracje i monetyzacja (5 tygodni)

- [ ] **LL-058 · P0 · privacy · Wdrożyć preferencje prywatności** [003,015] — ekran startowy, odmowa i późniejsza zmiana wyboru działają offline. Test potwierdza brak opcjonalnej telemetrii przed zgodą.
- [ ] **LL-059 · Warunkowe · ops · Podłączyć Analytics i Crashlytics** [032,058] — sprawdzić zdarzenia §18 dla planera, licznika, porażek i PvP oraz symbolikację kontrolowanego błędu bez danych osobowych.
- [ ] **LL-060 · Po 1.0 · billing · Uruchomić zakupy w PLN** [043,058] — dla IAP testy licencyjne obejmują weryfikację na serwerze, potwierdzenie, powtórzenie tokenu, oczekiwanie, zwrot przez RTDN i odtworzenie uprawnień.
- [ ] **LL-061 · P0 · ads · Dodać reklamy z nagrodą** [058] — dla AdMob sprawdzić UMP, brak reklamy, przerwanie i jednokrotną nagrodę. Wyłącznie na żądanie. Plotka, naprawa i premia pasera mają osobne limity po jednym odbiorze dziennie.
- [ ] **LL-062 · Warunkowe · android · Zweryfikować Play Integrity** [044,047] — serwer obsługuje werdykt przy logowaniu i zgłoszeniu rankingowym. Awaria usługi nie blokuje gry jednoosobowej.
- [ ] **LL-063 · Warunkowe · privacy · Obsłużyć usuwanie konta** [044,045] — żądanie z gry i WWW przechodzi pełną procedurę usuwania. Sprawdzić retencję, blokady, zgłoszenia i publikację regulaminu PvP w PL/EN.

## M5 — beta zamknięta i kandydat do wydania (5–7 tygodni)

- [ ] **LL-064 · P0 · release · Sprawdzić wymagania dystrybucji** [004,032] — porównać §21 z aktualnymi wymogami dla konta i aplikacji. Sprawdzić minSdk 26, założony target 36, arm64, strony pamięci 16 KB, wersje SDK i pluginów. Zapisać wyniki oraz datę przeglądu.
- [ ] **LL-065 · P0 · release · Uruchomić zamkniętą betę** [020,026,037,052,054,055,057,058,061,064] — gotowe funkcje solo oraz LL-059, jeśli wybrano telemetrię, testerzy i kanał opinii. Zaplanować minimum projektowe 12 testerów przez 14 kolejnych dni i spełnić wymagania zweryfikowane w LL-064.
- [ ] **LL-066 · P0 · qa · Przetestować urządzenia i przerwania** [065] — słaby i średni telefon, 16:9–21:9, brak miejsca, restart w każdej fazie, zmiana zegara, utrata sieci, migracja i odmowa uprawnień. Zero utraconych wypłat i podwójnych nagród.
- [ ] **LL-067 · P0 · perf · Zmierzyć budżety §19–20** [065] — na słabym urządzeniu stabilne 30 FPS, próba ≤0,3 s, ocena ≤2,5 s, generacja p95 ≤1,5 s. Na średnim 60 FPS. Instalacja bazowa <150 MB.
- [ ] **LL-068 · P0 · balance · Skalibrować trudność** [065] — przy pełnej wiedzy błąd prognozy ≤5 p.p., nowy tester układa 8–12 kroków do 90 s. Przejrzeć porzucenia licznika, tempo rang i serie porażek. Cel 140–165 zamkniętych kontraktów do L30. Zmierzyć odchylenie od mediany modelu 183 przy skuteczności 75%.
- [ ] **LL-069 · Warunkowe · pvp · Rozegrać mini-sezon** [050,051,062,065] — dwa tygodnie bez krytycznych nadużyć, 100% zgodnych hashy, zielone RLS/pgTAP, obliczenie wyniku p95 ≤3 s mierzone osobno od oczekiwania na ujawnienie.
- [ ] **LL-070 · P0 · release · Przygotować kartę Google Play** [057,064] — opisy PL/EN, ikona 512×512, grafika promocyjna, minimum cztery rzeczywiste zrzuty, kontakt, kraje, ceny, kategoria i dostęp dla recenzenta.
- [ ] **LL-071 · P0 · privacy · Uzupełnić deklaracje sklepu** [058,064] — publiczna polityka PL/EN, linki w grze, IARC, odbiorcy, Data safety, reklamy i ID reklamowe odpowiadają faktycznym usługom finalnego buildu.
- [ ] **LL-072 · P0 · qa · Zatwierdzić RC 1.0.0** [066,067,068,070,071] — brak blockerów i krytycznych problemów pre-launch. Cele §20.4: crash rate <1%, ANR <0,47%, user-perceived crash <1,09%. Wszystkie kontrakty, seedy i plany wzorcowe zielone. Załączyć raport i decyzję o wydaniu.

## M6 — wdrożenie 1.0.0 (2 tygodnie)

- [ ] **LL-073 · P0 · ops · Sprawdzić gotowość produkcji** [072] — potwierdzić dostęp do produkcji w Play Console, kopie, odtwarzanie, alerty, dyżur i procedurę wyłączenia usług. Przećwiczyć wycofanie zmian na środowisku testowym.
- [ ] **LL-074 · P0 · release · Zamrozić wersję 1.0.0** [073] — oznaczyć zatwierdzony commit tagiem v1.0.0, zapisać sumę AAB, versionCode, symbole, identyfikator obrazu weryfikatora (jeśli dotyczy) i informacje o zmianach PL/EN.
- [ ] **LL-075 · Warunkowe · backend · Wdrożyć usługi produkcyjne** [074] — zastosować kompatybilne migracje, funkcje i obraz weryfikatora. Test na koncie kontrolnym sprawdza logowanie, rozliczenie, kolejkę i działanie poprzedniego klienta.
- [ ] **LL-076 · P0 · release · Opublikować zatwierdzony AAB** [074] — po LL-075, jeśli wybrano backend. Po recenzji wypuścić sprawdzony pakiet na wybrane rynki zgodnie z dostępnym trybem pierwszej publikacji. Potwierdzić instalację ze sklepu i przejście pierwszego skoku.
- [ ] **LL-077 · P0 · ops · Potwierdzić wdrożenie 1.0** [076] — uruchomić sezon 1, jeśli dotyczy, sprawdzić vitals, błędy, wypłaty i kolejki po 24 i 72 h. Przy przekroczeniu progów wstrzymać rozszerzanie dystrybucji, wdrożyć procedurę naprawczą i powtórzyć odbiór. Zamknąć milestone po potwierdzeniu dostępności na docelowych rynkach.
- [ ] **LL-078 · Warunkowe · marketing · Uruchomić kampanię premierową** [059,076] — po akceptacji budżetu i zgód sprawdzić atrybucję Google Ads na małej kampanii przed zwiększeniem wydatków.
