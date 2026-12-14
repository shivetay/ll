## Raport i wizualna powtórka skoku • solo offline • projekt v1

### 1. Co gracz powinien zrozumieć

Pierwszy ekran odpowiada na cztery pytania. Czy cel został osiągnięty? Co wróciło do kryjówki? Który moment zdecydował o wyniku? Czy mogę jeszcze poprawić plan? Raport można przeczytać bez oglądania animacji. Powtórka rozkłada decyzje na osi czasu. Zmiany gracza trafiają do nowego szkicu.

Podstawa to §2.7, §10.10–11, §12.4–5, LL-007, LL-010–012, LL-017–019, LL-024, LL-033 i LL-040. Propozycjami do testów są układ, domyślne czasy podglądu, reguły grupowania, indeks przewijania i polityka archiwum. Bez PvP, kampanii i kolejnego listu po samouczku.

### 2. Przejście od licznika do kolejnej decyzji

1. Dopóki licznik nie pozwala ujawnić wyniku, raport nie występuje w poczcie, wyszukiwarce, ostatnich skokach ani powiadomieniach. Nie sygnalizuj rozstrzygnięcia kolorem, dźwiękiem ani zmianą cen. Powiadomienie „Skok zakończony” prowadzi do właściwego visit_id.
2. Po odsłonięciu pokaż tę samą, zapisaną instancję raportu w podsumowaniu i w skrzynce kryjówki. Ustawienie „przeczytany” jest osobne od rozliczenia. Na ponownym wejściu nic nie naliczaj. Po pierwszym szkoleniu rozliczenie u Borysa prowadzi do swobodnej gry.
3. **Raport** otwiera się na wyniku. „Bilans” pokazuje pełne rozliczenie. „Pokaż w powtórce” ustawia kursor przy wskazanej przyczynie. „Zobacz przebieg” zaczyna od początku w pauzie. „Popraw plan” pojawia się przy możliwości kontynuacji. „Do kryjówki” jest zawsze dostępne, także bez animacji.
4. **Powtórka** przechowuje wybrany moment, zoom, piętro i filtr przy powrocie do raportu. „Pomiń do wyniku” natychmiast zatrzymuje animację i wraca do bilansu. Nie oznacza akceptacji umowy ani uruchomienia następnej wizyty.
5. **Korekta** otwiera kopię intencji na aktualnym stanie postaci. Wyjście bez zapisu zachowuje dotychczasowy plan. Zapis nie uruchamia skoku. Nadal wymagane są przygotowanie oraz „Ruszamy”.

### 3. Ekran wyniku

Projekt telefonu w poziomie, obszar odniesienia 1280 × 720. Pasek 72 px zawiera nazwę, numer wizyty, datę świata i powrót. W środku 552 px przeznacz na przewijaną treść. Lewa część ok. 55% pokazuje ocenę, stan wykonania i maksymalnie trzy przyczyny. Prawa pokazuje skrót bilansu, nową wiedzę i miniaturę ostatniego jawnego miejsca. Pasek 96 px u dołu pozostawia dostęp do decyzji. Przy większym tekście przełącz na jedną kolumnę z zakładkami „Wynik”, „Bilans”, „Wiedza”. Dostęp do akcji musi przetrwać zmianę proporcji ekranu.

| Wynik wizyty | Komunikat przykładowy | Dalsza decyzja |
|---|---|---|
| Udana | „Odpis dostarczony. Wszystkie wymagania spełnione.” | Obejrzyj przebieg, wróć do kryjówki lub zaplanuj następny etap. |
| Częściowa | „Odpis dostarczony. Utracono dodatkowy warunek.” | Pokaż konkretny warunek i jego wpływ. Nie zachęcaj do ponowienia zamkniętej umowy. |
| Ucieczka | „Wróciłeś bez odpisu. Zabrakło trzech minut na rozmowę.” | Pokaż możliwość ponowienia, dostępny czas i zachowane rzeczy. |
| Schwytanie | „Przerwano wizytę w holu. Utracono łup z tej wizyty.” | Podaj grzywnę, los przedmiotów i możliwość powrotu. Drugie schwytanie w tej umowie kończy kontrakt. |

**Stan umowy** występuje oddzielnie jako aktywna, ukończona, nieudana albo porzucona. Przy aktywnej pokaż zaliczone etapy, pozostałe wymagania, czas i koszt kalendarzowy kolejnej wizyty. Sukces etapu pośredniego nie wymaga wypłaty końcowej. Dla wygasłego kontraktu podaj datę i przyczynę zamknięcia.

**Sakiewki oceny** rysuj jako trzy skórzane znaki z tekstem „2 z 3” oraz listą warunków. Pierwsza wymaga dostarczenia celu. Druga wymaga dodatkowo, by postać uniknęła schwytania, a alarm pozostał poniżej poziomu 2. Trzecia przyznawana jest po dwóch wcześniejszych i spełnieniu przynajmniej dwóch kwalifikujących się kryteriów z §10.11 — bez zauważenia, bez śladów, dodatkowa wartość łupu co najmniej X z umowy, pierwsze podejście. Warunek z osobną premią nie punktuje ponownie w tym samym rozliczeniu. Nie wymyślaj X. Wyświetl zapisany wynik LL-040. Przed rozliczeniem celu pokaż „Ocena po ukończeniu”, przy porażce „Brak oceny”. Nie przeliczaj sakiewek zależnie od dzisiejszego balansu.

### 4. Bilans, łup i notatnik

| Grupa | Co pokazujemy | Kontrola |
|---|---|---|
| Portfel | Stan przed wizytą, podstawa i premie klienta, gotówka z wizyty, faktyczne wydatki, grzywna, inne jawne korekty, stan po. | Saldo po = przed + zaksięgowane wpływy − zaksięgowane wydatki. Pokaż różnicę ze znakiem. Oddziel zakupy w mieście podczas licznika. |
| Sakiewka wyprawy | Wydano do dyspozycji, wykorzystano, oddano. | Niewykorzystany zwrot jest odblokowaniem własnego salda. Nie dodawaj go do dochodu. |
| Rzeczy | Ikona, nazwa, liczba, rzadkość, ciężar, stan, wycena w chwili skoku i przeznaczenie. | Oddziel wartość niesprzedaną, pozycje bez wyceny i faktyczne wpływy. Nie oferuj sprzedaży z archiwum. |
| Sprzęt | Trwałość przed i po, zużyte materiały, wykorzystane ładunki, stan wypożyczeń. | Przerwanie A31 po starcie zużywa arkusz. Samo odtworzenie nie zużywa kolejnego. |
| Postać | XP podstawowe, premie, częściowe XP, poziom i PU, R i ranga, H, F, lokalna czujność i zmiany relacji. | Pokaż stan przed, po i regułę po rozwinięciu. Zachowaj ograniczenia i zaokrąglenia w zapisanej wersji. Brak zmiany jest odróżnialny od braku danych. |
| Czas | Godzina wejścia i wyjścia, faktyczne minuty skoku, koszt kalendarzowy 1 doby, daty utraconych okazji. | Nie sumuj sekund wykonania z kolejną dobą. Oglądanie nie przesuwa świata. |
| Wiedza | Nowy fakt, potwierdzenie, sprostowanie, podważenie lub powtórzenie. Źródło, czas, ważność i powiązane miejsce. | „Pokaż w notatniku” otwiera bieżący wpis. Obok archiwalnego faktu można dodać „Dziś nieaktualne”. Nie nadpisuj historii. |

**Cykl egzemplarza.** A13 wprowadza przedmiot do torby w chwili skutku. A23 zapisuje wymianę dwóch identyfikatorów. A38/A39 mogą zamknąć etap dostawy. Grupuj po item_instance_id i ilości. Każda jednostka ma jeden końcowy los — magazyn, depozyt, przekazana, zwrócona, pozostawiona, zużyta, utracona albo skonfiskowana. „Podniesiono” jest zdarzeniem pośrednim. Gdy stos podzielono, pokaż sumę i rozbicie. Przy kliknięciu rzeczy pokaż na osi jej odbiór i ostateczny los. Rozróżnij łup sprzedawalny i przedmiot umowy. Chronione przedmioty i wcześniejszy depozyt podlegają LL-040. Nigdy nie pokazuj nieodkrytego łupu jako pominiętej nagrody.

**Kontrola liczb.** Portfel 200, sakiewka 20, wydano 0, zwrot własny 20, zaksięgowana wypłata 154, niesprzedana zapinka warta 36. Wynik portfela to 354. W alternatywnym zapisie schwytania przy K4, W=200 i bez ochrony grzywna wynosi min(70, 30) = 30, portfel 170. Zapinka przepada, nie odejmuj dodatkowo 36 od złota. Alarm nie tworzy drugiej grzywny. Wartości demonstratora są przykładami zapisanych pozycji do testu interfejsu.

### 5. Animowana mapa i ruch

**Kompozycja.** Pasek statusu 64 px, scena 440 px, podwójna oś 120 px, transport 96 px. W scenie mapa ok. 880 px i prawy panel zdarzeń ok. 400 px. Na węższych ekranach panel staje się wysuwaną listą. Nad mapą widnieją zegar świata, dzień przy przekroczeniu północy, alarm, ciężar łupu względem udźwigu i aktywny efekt z pozostałym czasem. Oznacz moment, którego dotyczą liczby. Bilans końcowy pozostaje wyraźnie oddzielony.

- Rzut z góry zgodny z planerem. Matowe żelazo, przydymione drewno, przetarte posadzki, oszczędne światło świec. Wyposażenie z zapisanej wersji prefabu. Znaczniki i tekst mają ciemną obwódkę, bez rozmywania pikseli. Złodziej ma mosiężny romb i obrys, NPC znak roli, wybrany obiekt naroża. Odróżnij role również kształtem.
- Plan to cienka przerywana trasa z numerami. Wykonanie jest ciągłe do kursora. Odcinek B ma literę B i drugi wzór. Różnicę oznacz rozgałęzieniem oraz różnicą czasu. Plan po nieznanej geometrii kończy się pytajnikiem w ostatnim znanym miejscu. Żadna linia nie może zdradzać ukrytego obrysu.
- Początkowa mapa to stan wiedzy z chwili rozpoczęcia. Odsłaniaj fakty od ich jawnego zdarzenia. Cofnięcie przywraca ówczesną mgłę. Postać tracona z oczu znika, ewentualny ostatni ślad ma datę i pusty kontur. Nie interpoluj przez przerwę w obserwacji. Znana nazwa strefy nie odsłania jej pełnego wnętrza. W zestawieniu po wizycie dostępna jest suma poznanych faktów.
- Użyj zapisanych odcinków z wierzchołkami i czasami, osobno dla każdego aktora. Pomiędzy kolejnymi punktami na tym samym odcinku interpoluj po czasie. Przy t równym końcowi wybierz punkt końcowy. Dla odcinka zerowego zastosuj zmianę od razu. Nie skracaj narożników. Gdy brakuje podpunktów dla przerwy, zastosuj cięcie między ostatnią i kolejną obserwacją. Przejście piętra ma dwa jawne końce i zmianę widoku w czasie zdarzenia.
- Postój ma nieruchomą pozycję. Proponowane zestawy to cztery kierunki, po cztery klatki chodu i skradania, sześć biegu, dwie bezczynności. Faza kroku zależy od przebytej odległości, dzięki czemu cofnięcie daje tę samą klatkę. Przy ×8 pomiń ozdobne gesty i pokaż ikonę karty. Ukończenie gestu nie nadaje skutku. O wyniku decyduje znacznik LL-012.
- Wskaźniki obserwacji, pierścień hałasu i stan podejrzenia rysuj wyłącznie dla jawnych zdarzeń. Lokalny znak zapytania, wykrzyknik rozpoznania i pieczęć alarmu mają odrębne podpisy. Brak informacji nie oznacza zera. Spadek jawnego wskaźnika nie cofa zapisanego alarmu.
- Domyślnie cała znana lokacja. Przybliżenie, oddalenie i „Śledź postać” działają także przyciskami. Ręczne przesunięcie zatrzymuje śledzenie. Wybranie zdarzenia z innego piętra pokazuje odpowiednią kondygnację, o ile gracz nie zablokował widoku. Wtedy pokaż przycisk „Pokaż piętro”. Przy zmianie sceny ogranicz ruch kamery i nie wykonuj automatycznego zbliżenia przy każdym wpisie.

### 6. Oś czasu i odtwarzacz

Dwa wyrównane tory „Plan” i „Wykonanie” zaczynają się w tej samej sekundzie świata. Wspólna skala kończy się na późniejszym z obu zakończeń. Po zakończeniu wizyty resztę planu wyszarz. Zaznacz różnicę między przesunięciem a pominięciem. Dopasuj kroki po ID, próbę po numerze, odnogę po ID reguły. Różnica czasu to faktyczny początek minus pierwotny początek. Dla niezrealizowanych kroków pokaż przyczynę zamiast fikcyjnego czasu. Czekanie może skompensować opóźnienie.

| Sterowanie | Działanie |
|---|---|
| Odtwórz, pauza | Jedna sekunda zapisu na sekundę przy ×1. Po końcu ponowne odtworzenie zaczyna od początku bez nowej wizyty. Po utracie aktywności pauza. |
| ×1, ×2, ×4, ×8 | Zmień tempo bez przeskoku kursora. Nie stosuj ×16 ze zwiadu. Opcjonalne zwolnienie do ×1 od 2 s przed testem lub wykryciem do 3 s po. Zachowaj wybrane tempo. Nakładające się okna łącz. |
| Poprzednie, następne | Przejdź do zdarzenia w kolejności tick, faza, kolejność i ID. Dwa wydarzenia w tej samej sekundzie mają odrębne wpisy oraz ten sam czas. Po wybraniu zatrzymaj odtwarzanie. |
| Suwak i skala | Przeciąganie zatrzymuje animację. Pokazuj podgląd czasu. Po puszczeniu odtwórz stan przy kursorze, bez ponownego odgrywania pominiętego dźwięku. Powiększenie osi nie zmienia tempa. |
| Pokaż przyczynę | Zatrzymaj na wybranym wpisie i zaznacz na obu torach. Dodatkowe „Obejrzyj fragment” zaczyna 5 s wcześniej i zatrzymuje 3 s później z ograniczeniem do czasu wizyty. |
| Następny ruch | Przeskocz do początku kolejnego ruchomego odcinka, pomijając długie postoje. Nie pomijaj wpisów w historii. |
| Filtry | Wszystko, cele, testy, B i odruchy, NPC i alarm, łup, wiedza. Filtr wpływa na listę i nawigację. Przebieg oraz stan mapy pozostają pełne w granicach widoczności. |

Karta wydarzenia pokazuje czas, miejsce, ikonę, nazwę, źródło decyzji, numer próby, warunek, przewidywany i faktyczny czas, rozstrzygnięcie i następstwo. Szczegóły testu pokazują jawne składniki szansy w pp, wynik i koszt. Bez losowania pokaż „Bez rzutu”. Wykres nie zaciemnia kart sześciu sekund. Daj osobną większą strefę dotyku lub listę pobliskich wpisów. Rozdziel ręczną regułę B, odruch postawy, zwykłe wykonanie i odwrót obowiązkowy.

### 7. Prezentacja błędów i przyczyn

1. Zacznij od zdarzeń określających ocenę, niezrealizowane wymagania i utracone premie. Przejdź wstecz po parent_ids. Dla każdego skutku znajdź pierwszą jawną, mającą wpływ decyzję. Oddziel najwcześniejsze odchylenie od głównej przyczyny. Nieudany test naprawiony bez konsekwencji pozostaje wpisem na osi.
2. Usuń źródła ukryte. Zastąp je najbliższym znanym skutkiem i komunikatem „Przyczyna niepotwierdzona”. Nie podawaj liczby ukrytych ogniw, progu nieznanego aktora ani sugestii potwierdzającej sekret. Przy wadliwym łańcuchu pokaż sam zweryfikowany wynik.
3. Połącz wspólny origin_id i ten sam skutek. Sortuj według wpływu na wynik główny, utratę etapu, koszt i premię, przy remisie według czasu oraz ID. Do trzech przyczyn, łącznie jedna lub dwie konkretne podpowiedzi. Przy pełnym sukcesie można nie mieć błędów. Zamiast szukać winy opisz działającą regułę.
4. Każdy wpis ma „Pokaż w powtórce”. „Popraw ten krok” wymaga mapowania do kroku bazowego i możliwości kontynuacji. Dla A29 w odnodze otwórz regułę przypiętą do A28. Dla brakującego zasobu otwórz przygotowanie z wyróżnionym wierszem.

| Przyczyna | Objaśnienie i dozwolona podpowiedź |
|---|---|
| unknown_info | „W tym miejscu zabrakło potwierdzonych danych.” Otwórz znany fragment notatnika. |
| wrong_info / stale_info | „Wpis nie zgadzał się z zastaną sytuacją.” Pokaż źródło i datę do ponownego sprawdzenia. |
| timing_slack | „Zapas czasu był krótszy niż opóźnienie.” Pokaż początek i koniec okna. |
| check_failed | „Test 65% nie powiódł się.” Pokaż kolejne próby i dopuszczalne alternatywy. Nie obiecuj wyniku po zmianie. |
| no_contingency | „Zabrakło odpowiedzi na ten warunek.” Rozróżnij brak reguły, wcześniejsze zużycie, przegrany priorytet i brak zasobu. |
| window_overrun | „O 13.48 zostało 12 min. Rozmowa wymaga 15.” Pokaż zmianę wejścia oraz wpływ na całą oś. |
| path_blocked / target_lost | „Przejście lub usługa przestały być dostępne.” Podaj ostatni potwierdzony punkt i skutek. |
| resource_missing | „Po kroku 4 zabrakło papieru.” Pokaż koszt, wcześniejsze zużycie i aktualny stan torby. |
| trace_left | „Ślad wpłynął na ocenę.” Pokaż zmianę czujności, jeśli ujawniona w rozliczeniu. |

**Przykład łańcucha.** A28 o 13.40 kończy się błędem. Plan B uruchamia osiem minut ponowienia. O 13.48 postać zna sygnaturę. A30 wymaga pełnych 15 minut do 14.00, dlatego nie wystartowała. A31 pominięto, arkusz wrócił. Główna przyczyna do poprawy to brak zapasu na odnogę. Nie oznaczaj udanej drugiej próby jako porażki ani niewykonanej rozmowy jako odmowy N20.

### 8. Poprawa planu

„Popraw plan” wymaga aktywnej umowy, pozostałych wizyt, prawidłowej instancji i czasu na kalendarzowy powrót. Przy zakończeniu pokaż „Umowa zamknięta” oraz archiwum. Przy braku czasu podaj termin i najwcześniejszy powrót. Jeśli etap został już wykonany, pokaż „Zaplanuj następny etap”. Od archiwalnej wersji nie wolno cofnąć postępu kontraktu.

1. Wczytaj pełny poprzedni szkic z intencjami, również niewykonane kroki i reguły. Nadaj nowe draft_id, parent_visit_id i rewizję. Nie kopiuj ziarna, wylosowanych reakcji, wyników, obcych ID, historycznych rezerwacji i tymczasowych efektów. Zachowaj odniesienia do stabilnych ID akcji i celów.
2. Uwzględnij obecny czas, F, H, czujność, stan przedmiotów i torby, aktualne terminy, harmonogramy, wiedzę, talenty oraz liczbę dostępnych slotów. Zaliczone etapy oznacz jako zamknięte. Gdy nie da się powiązać celu, zachowaj krok z ostrzeżeniem „Wybierz punkt”. Nie zamieniaj automatycznie przedmiotu ani sposobu wykonania.
3. Zaznacz pierwszą przyczynę. Pokaż skutki korekty na późniejsze kroki. Dla wariantu „zmień wejście” przedstaw nowy dzień, godzinę, okno rozmowy i powrót. Przy regule B sprawdź liczbę prób, slot, zasoby i wykonalność po nieudanym teście. Pozwól ręcznie edytować lub cofnąć każdą zmianę.
4. Pokazuj osobno „Wtedy” — historyczny rezultat, „Teraz A” — poprzednie intencje na aktualnym stanie, „Teraz B” — zmieniony szkic na tym samym stanie. Do porównania ocen A/B stosuj te same próbki LL-022. Nie porównuj pojedynczego dawnego rzutu z procentem nowej prognozy. Zmiana rewizji wiedzy unieważnia stary wynik obliczeń.
5. „Próba na sucho” nie zużywa zasobów. „Zapisz szkic” przechowuje nawet niekompletną wersję z błędami. „Dalej” wymaga poprawnej konstrukcji. Konflikt z nowszym szkicem daje wybór „Zachowaj oba” albo „Otwórz nowszy”. Żadnego automatycznego nadpisania.

| Wariant K4 bez dodatkowego odbioru | Po nieudanej pierwszej próbie | Rozmowa | Wyjście |
|---|---|---|---|
| Zapisana wizyta 13.20 | Ponowienie do 13.48 | Nie rozpoczęto, zabrakło 3 min | 14.00 bez celu w tym przykładzie |
| Zmiana na 12.35 | Udane ponowienie do 13.03 | 13.03–13.18 | 13.47 |
| Zmiana na 12.35 | Potwierdzony spis A29 do 13.13 | 13.13–13.28 | 13.57 |

Każdy poprawiony wariant zakłada dostępność N20, drogę powrotną i arkusz. To porównanie czasu, a nie gwarancja przejścia testu. W zapisach z dodatkową zapinką uwzględnij oddzielne 30 s A13. Przy udanym pierwszym A28 daje to 13.44.30 zamiast 13.44.

### 9. Format i archiwum

**ReportSnapshot** zawiera wersję, visit_id, contract_id, numer wizyty, dzień i godzinę, ocenę, stan umowy, warunki sakiewek, zrealizowane etapy, jawne przyczyny, saldo przed i po, zaksięgowane transakcje, historię egzemplarzy, zmiany postaci, wiedzy i czasu, wersję planu, identyfikator powtórki i jej dostępność. Zapisuj teksty jako klucze z parametrami i awaryjny opis historyczny. Bieżące ceny i współczynniki nie zastępują zapisanych wartości.

**ReplaySnapshot** korzysta z publicznej projekcji śladu LL-012. Przechowuje wersję schematu, mapę i wygląd znany przy wejściu, ujawnienia z czasem, jawne odcinki aktorów, obiekty i zmiany stanu, kroki pierwotne, próby, zdarzenia z fazą i ID, źródło decyzji, dozwolone powiązania przyczyn, momenty zmian łupu i efektów. Nie przekazuj UI surowych danych diagnostycznych, listy niewidocznych osób ani ziarna. Metadane wizualne i dane rozliczenia mają oddzielne sumy kontrolne.

**Dostęp do chwili t.** Propozycja techniczna — punkt kontrolny co 60 sekund gry lub 128 jawnych zmian, zależnie od tego, co nastąpi wcześniej. Zapisz indeks po czasie i ID. Znajdź ostatni punkt nie późniejszy od żądanej pary (czas, kolejność), zastosuj późniejsze zmiany do kursora i interpoluj tylko ciągłe odcinki. Przy suwaku pokaż stan po całym tiku. Przy wyborze konkretnego zdarzenia rozróżnij kolejność w tej samej sekundzie. Szybkie przewijanie anuluje starsze żądanie odczytu. Nie uruchamiaj logiki skoku, testu ani wypłaty.

**Archiwum.** Jedna pozycja na visit_id w poczcie i historii kontraktu. Lista od najnowszej, filtry wyniku, miejsca, umowy i dostępności zapisu. Pokazuj numer wizyty, datę, miniaturę, ocenę i stan historyczny. Aktualną dostępność kontynuacji sprawdzaj ponownie. Propozycja v1 zachowuje wszystkie podsumowania. Pełne ślady można zwolnić po jawnym wyborze „Usuń animację” z potwierdzeniem. Przypięte wyklucz z operacji zbiorczej. Nie usuwaj dowodów, stanu kontraktu, księgi rozliczeń ani notatnika. Przy niskiej pamięci zaproponuj zarządzanie archiwum, bez cichej utraty zapisów.

**Awarie.** Brak dekoracji zastąp symbolem. Przy braku zgodnej geometrii udostępnij listę tekstową bez mapy. Przy uszkodzeniu śladu zachowaj poprawny raport z informacją „Powtórka niedostępna”. Przy problemie samego raportu korzystaj ze spójnego zapisu rozliczenia LL-015. Nigdy nie odtwarzaj wizyty nowym losowaniem ani nie zeruj kwot. Tryb offline nie wymaga logowania.

### 10. Dostępność i odbiór

Sterowanie dotykowe co najmniej 48 × 48 dp, przerwy 8 dp, osie i gesty z alternatywą przyciskową. Czytnik odczytuje czas, miejsce, osobę, akcję, wynik i koszt przy wyborze. Nie ogłaszaj każdej klatki. Tryb ograniczonego ruchu przełącza między nieruchomymi stanami zdarzeń, bez automatycznych zbliżeń i błysków. Dźwięki idą tylko przy odtwarzaniu do przodu, z podpisami. Odróżniaj sygnał UI od hałasu świata. Przy ×4/×8 łącz powtarzalne odgłosy. Tekst PL/EN obsługuje odmianę liczb i dni. Zmiana języka nie zmienia kwot ani geometrii.

| Test | Oczekiwany wynik |
|---|---|
| R01 Cztery wyniki i pośredni sukces | Poprawny stan umowy, sakiewki, możliwość działania. Druga wizyta nie kasuje pierwszej. |
| R02 Licznik, restart, poczta i archiwum | Brak przecieku, jedna pozycja i jedna transakcja. Samouczek 185/195 złota bez innych premii, 42+58 XP raz. |
| R03 Bilans 200, zwrot 20, wypłata 154, zapinka 36 | Portfel 354. W wariancie schwytania 170, jedna strata łupu, brak wtórnej grzywny. |
| R04 Przewijanie przez A13, A23, A31 i A39 | Torba historyczna odpowiada chwili, profil i magazyn się nie zmieniają. |
| R05 Start, pauza, ×1/2/4/8, koniec, ponowne odtworzenie | Ten sam stan w tej samej sekundzie i identyczny bilans. Brak zaległych dźwięków. |
| R06 Dwa zdarzenia o 13.48 i cofnięcie | Dostępne oba wpisy we właściwej kolejności, suwak wskazuje tę samą sekundę. |
| R07 Dwie mapy z różnym sekretem, cofnięcie przed odkrycie | Brak różnicy przed obserwacją. Żadnego wycieku przez nakładkę, tooltip, filtr, dźwięk lub czytnik. |
| R08 Przejście piętra, narożnik, przerwa w obserwacji | Brak ruchu przez ściany, brakujące pozycje nie są odgadywane. |
| R09 Trzy następstwa jednej przyczyny i czwarty niezależny błąd | Grupowanie bez duplikatów, maks. trzy przyczyny, maks. dwie sugestie. |
| R10 K4, poprawienie wejścia i alternatywny spis | Bez dodatkowego A13 powrót 13.47 lub 13.57. Szkic i próba nie zużywają papieru. |
| R11 Nowszy plan, brak narzędzia, nieaktualny fakt, umowa zamknięta | Brak nadpisania, poprawne ostrzeżenia, brak ponowienia zamkniętego kontraktu. |
| R12 Brak grafiki, niezgodny ślad lub zwolnienie animacji | Sprawny bilans i historia, bez nowej symulacji. |
| R13 Czytnik, duża czcionka, PL/EN, brak dźwięku, ograniczenie ruchu | Wszystkie decyzje dostępne tekstowo. |
| R14 Długi ślad, wiele osób, szybkie zmiany kursora | Pomiar p95 na docelowym sprzęcie. Propozycja do LL-067 — aktualizacja kursora do 100 ms, 30 FPS na słabszym i 60 FPS na średnim urządzeniu. |

**Zakres makiety HTML.** Cztery niezależne, ręcznie przygotowane zapisy K4. Ruch na jednej mapie, przykładowa mgła, dwa tory, nawigacja, przybliżenie, bilans i korekta godziny oraz B dla ucieczki. Zapisy korzystają z przykładowych kwot i prostych symboli. Szkic JSON to demonstracja intencji z ponowną walidacją, bez importu do gry. W prototypie edycja po schwytaniu wymaga pełnego planera. Docelowe klatki postaci, piętra, filtrowanie, dźwięk, komplet zmian profilu, trwałe archiwum i integracja z zapisem silnika pozostają do wdrożenia. R01–R14 są kryteriami odbioru gry.
