## Planer zlecenia • solo offline

### 1. Przebieg od kryjówki do raportu

Przy stole bez aktywnej umowy gracz widzi tablicę. Po przyjęciu umowy otwiera plan bieżącej wizyty. Na górze widzi cel, wymagane etapy, termin i stan wiedzy. Wybiera godzinę oraz znany punkt wejścia, zaznacza kolejne miejsca, dobiera czynności, wskazuje wyjście i opcjonalnie dodaje plan B. Może wykonać dowolnie wiele bezpłatnych prób. „Dalej” otwiera przygotowanie, gdzie dopiero „Ruszamy” zatwierdza wizytę. Po rozpoczęciu wykonania gracz ogląda wynik zapisanego planu. Nie ma sterowania na żywo, kampanii ani PvP.

Zasady podstawowe wynikają z §2.4–2.6, §6.5, §8.7, §10 i §12 oraz LL-007 i LL-016. Wymiary paneli, zachowanie edytora, porównanie wariantów i przykład „Sygnatura cechu” są propozycją projektową do testów. Prototyp HTML ilustruje mechanikę na jednym kontrakcie.

### 2. Układ telefonu w poziomie

Punkt odniesienia to ekran 1280 × 720, proporcje skalowane z obszarem bezpiecznym urządzenia. Priorytet mają pełna mapa i dolna talia po wybraniu punktu, zgodnie z LL-021 oraz wariantem 4 makiety. W proponowanym widoku obszary mają następujące wymiary.

| Obszar | Wysokość | Zawartość i zachowanie |
|---|---:|---|
| Pasek umowy | 64 px | Wstecz, nazwa, numer wizyty, zegar planu, prognoza, niepewność. Dotknięcie tytułu otwiera cele, terminy i kary. |
| Mapa | 392 px | Znane strefy, numerowane punkty, odcinki ruchu, ikona celu, wybrane piętro i znane postacie w chwili kursora. |
| Oś czasu | 128 px | Podziałka, postać gracza, wybrany NPC lub okno zdarzenia. Rozwinięcie dodaje równoległe tory i gałąź planu B. |
| Talia i czynności | 136 px | Trzy widoczne karty przewijanej talii, „Plan B”, „Próba na sucho”. Po zamknięciu wyboru pokaż podsumowanie i „Dalej”. |

Na szerokim ekranie prawy panel może pozostać przypięty. Na telefonie szczegóły karty i listę kroków wysuń na żądanie z zachowaniem zaznaczenia. Gdy brakuje miejsca, zwiń drugorzędne wskaźniki i udostępnij je po dotknięciu oceny. Nie zmniejszaj pól dotyku poniżej 48 × 48 dp, zachowaj 8 dp odstępu. Piksele projektu nie zastępują jednostek dotykowych.

**Kierunek wizualny.** Surowy średniowieczny dom cechowy widziany z góry, zużyte drewno, chłodny kamień, matowe żelazo, oszczędne światło świec. Wybrany punkt wyróżnia cienka mosiężna ramka i numer. Potwierdzona droga ma linię ze strzałkami, przyjęta hipoteza przerywany obrys i znak zapytania. Nieznana część mapy jest jednolitą mgłą, bez konturu ukrytych pomieszczeń. Powrót pokaż osobnym kierunkiem na tej samej drodze. Schemat „Sygnatura cechu” jest referencją wyglądu. Długości bloków i widoczność postaci obliczaj z danych. O 12.35 przy spotkaniu 13.00–14.00 można wskazać zaplanowane miejsce, lecz postaci nie pokazuj jako obecnej przed czasem.

### 3. Edycja planu

1. **Start.** Ustaw datę i godzinę w bieżącym oknie. Podpowiedz najwcześniejszą dopuszczalną godzinę bez zmiany dnia. Zmiana wejścia przelicza dojście do pierwszego działania. Ustawienie godziny nie przesuwa zegara świata.
2. **Mapa.** Dotknięcie miejsca dodaje punkt na końcu lub po zaznaczonym kroku w trybie wstawiania. Dotknięcie obiektu otwiera karty zgodne z poznaną rolą. Dla kilku obiektów pod palcem pokaż listę. Dwa palce przesuwają i przybliżają mapę. Przytrzymanie pokazuje źródło wiedzy i czas ważności.
3. **Trasa.** Wyznaczaj odcinki na grafie wiedzy gracza. Użyj kosztu ruchu i stabilnego rozstrzygania remisów. Można wskazać punkt pośredni oraz zmienić tryb ruchu. Każdy automatyczny odcinek jest widoczny i ma koszt. Brak drogi wyświetla przerwę między konkretnymi krokami. Nie uzupełniaj jej nieznanym przejściem.
4. **Kolejność.** Przeciągnij kartę, użyj strzałek w liście albo wybierz „Wstaw przed/po”. Zachowaj ID przeniesionej karty. Po przesunięciu odtwórz stan od pierwszego zmienionego kroku, przelicz dalszy czas, dostępność osób, zawartość torby i obie gałęzie. Nie naprawiaj kolejności bez zgody gracza.
5. **Usuwanie.** Pokaż zależne reguły i odwołania. Zaproponuj zmianę przypisania albo usuń krok i oznacz osierocone odwołania jako błąd. „Cofnij” przywraca całą operację wraz z planem B. „Ponów” działa do kolejnej edycji. Zmiana kursora i przybliżenia nie trafia do historii.
6. **Porównanie.** „Zapamiętaj prognozę” zachowuje wersję A. Po edycji pokaż dla B różnicę w sukcesach, późnym wyjściu, zasobach i uruchomieniach planu B. Używaj wspólnej próbki. Gdy zmieniła się wiedza lub profil, zaznacz nieporównywalność i przelicz oba szkice na tym samym stanie.
7. **Wznowienie.** Zapisuj szkic lokalnie po zakończonej zmianie. Powrót z notatnika zachowuje krok i przybliżenie, a nowe dane unieważniają prognozę. Szablon innej instancji przenosi intencje, nigdy ukryte ID, poznane fakty ani wynik losowania. W trybie łatwym opcjonalna podpowiedź wskazuje drogę do celu w granicach wiedzy gracza.

### 4. Oś czasu i trzy zegary

Rozróżniaj bieżącą minutę świata, symulowany czas od wejścia i rzeczywisty licznik prezentacji wyniku. Kursor przesuwa jedynie podgląd. Jeden tik symulacji odpowiada sekundzie gry. Przeliczaj czasy na całkowite tiki, zaokrąglając po modyfikatorach w górę. Karta trwająca 0,5 minuty zajmuje 30 sekund. Krótkie karty mają powiększony obszar dotyku, ale nie wydłużają wizualnie kolejnych działań.

- Widok początkowy obejmuje plan z zapasem. Przybliżenia pokazują całe okno, godzinę lub 15 minut. Zaznaczenie bloku wybiera tę samą kartę, miejsce i fragment mapy. Lista tekstowa z początkiem, końcem i przyczyną ostrzeżenia jest dostępna także dla TalkBack.
- Zaznacz początek i koniec pracy NPC, warunek etapu, wygaśnięcie faktu, aktywność przedmiotu i moment automatycznego odwrotu. Rozmyta krawędź oznacza znany rozrzut. Puste miejsce na torze nie potwierdza nieobecności. Nie pokazuj torów ukrytych osób ani ich liczby.
- Czekanie do godziny wymaga jawnego dnia. Czekanie na zdarzenie ma limit i skutek przekroczenia. Rozróżnij warunek trwający „osoba jest obecna” od jednorazowego „osoba właśnie przyszła”. Pierwszy może zakończyć się od razu. Drugiego nie zaliczaj wstecz. W chwili granicznej najpierw sprawdź stan zdarzenia, potem limit.
- Dla przedziału 13.00–14.00 rozmowa 13.45–14.00 mieści się w oknie, 13.46–14.01 już nie. Wyjście z lokacji musi zakończyć się **przed** końcem jej okna. Powrót kalendarzowy dokładnie na granicy terminu umowy jest dozwolony. Północ zmienia datę zegarową, świt o 05.00 zmienia dzień świata.
- Blok prawdziwej wizyty kosztuje 1440 minut i obejmuje wejście, czynności i powrót. Czekanie wewnątrz nie jest doliczane drugi raz. Dodatkowe oczekiwanie przed blokiem wymaga potwierdzenia. Rozpoznanie ma osobne 720 minut. Planowanie i próba mają koszt 0.
- Bieżące przejście oznacz ikoną stóp, test rombem, czekanie klepsydrą, odnogę literą B. Przy znanym konflikcie pokaż znak ostrzegawczy w obu widokach. Przy dodatnim marginesie poniżej minuty ostrzeż o małym zapasie. Margines zerowy interpretuj według konkretnej granicy czasowej.

### 5. Karty akcji i etapy wdrożenia

Pierwszy prototyp LL-011 proponuję ograniczyć do pięciu kart sterujących — ruch, czekanie, użycie punktu, podjęcie celu i wyjście. Wejście jest parametrem startu. LL-017 rozwija katalog MVP do czternastu czynności z §2.4.1. LL-039 dodaje dalsze karty z §10.2. Karty kontekstowe z przykładu cechowego są zastosowaniami interakcji I33, rozmowy i I24, nie kolejnymi obowiązkowymi pozycjami katalogu MVP.

| Karta MVP | Warunek w grze i zachowanie edytora |
|---|---|
| Poczekaj na zmianę warty | Powiąż znane zdarzenie z limitem czasu. Pokaż alternatywę przy braku zdarzenia. |
| Przeczekaj w ukryciu | Wymagaj poznanego punktu i czasu trwania. |
| Przemknij się | Tryb ruchu zaznaczonego odcinka. Wyświetl koszt czasu i test z katalogu. |
| Odwróć uwagę | Wybierz dostępny efekt przedmiotu i zarezerwuj jednostkę stosu. |
| Uśpij strażnika | Dostępność według danych gry. Pokaż koszt, warunek i okres działania efektu. |
| Przekup | Wymaga dostępnej opcji rozmowy i kwoty w sakiewce. Pokaż wynik odmowy. |
| Ogłusz | Karta symulacji z testem, konsekwencją oceny i możliwością niepowodzenia. |
| Otwórz drzwi | Wybierz dostępny wariant interakcji. Pokaż wymaganie, czas i pozostałe użycia. |
| Wespnij się | Przelicz możliwość przejścia dla obciążenia w chwili tego kroku. |
| Zgaś pochodnię | Wymaga aktywnego obiektu w danych świata. Zmianę uwzględnij od zakończenia akcji. |
| Rozbrój pułapkę | Dostępna tylko dla poznanego punktu z właściwą interakcją. Nieznana nie tworzy podpowiedzi. |
| Obejdź | Wymaga istniejącej drogi alternatywnej w modelu wiedzy. Pokaż różnicę czasu. |
| Zabierz łup | Sprawdź konkretny egzemplarz, slot, masę i zmianę kosztów dalszej trasy. |
| Wyjdź | Zweryfikuj miejsce, obciążenie i czas końca. Zakończ wizytę raz. |

**Karta zwinięta** pokazuje ikonę, nazwę, czas i szansę albo informację, że nie ma rzutu. **Szczegóły** pokazują cel, wymagane zasoby, liczbę prób, hałas w jednostkach gry, źródło wiedzy, efekty, wynik porażki, gałąź B i składniki szansy. Karty nieosiągalne z jawnego powodu pozostają wyszarzone z wyjaśnieniem. Nie generuj pozycji zależnej od nieznanego obiektu. Najpierw proponuj czynności wymagane przez etap, potem opcjonalne, następnie zablokowane.

W późniejszym katalogu uwzględnij czynności kieszonkowe, odcisk, zwrot, przebrania, przedmioty czasowe, podmianę i przekazanie. W MVP eliksir można przypiąć jako dodatek do akcji. Osobny blok użycia eliksiru wymaga rozszerzenia. Nie naliczaj obu wariantów jednocześnie.

Szansa testu to baza karty + umiejętność + przedmiot + efekt czasowy − trudność + sytuacja, ograniczona do 5–95%. Czynności pewne nie dostają sztucznej szansy porażki. Nieznany parametr daje zakres z dozwolonych danych, nie wynik obliczony na ukrytym stanie. Przykład roboczy odczytu to 55% bazy + 10 p.p. Inteligencji = 65%. Wcześniejsze porównanie wzoru dodaje 20 p.p. za cenę 10 minut. Nie przypisuj efektu dwukrotnie.

### 6. Walidacja przed startem

| Poziom | Przykład | Reakcja |
|---|---|---|
| Błąd | Brak drogi, celu wizyty, arkusza, obowiązkowego zwrotu lub legalnego wyjścia | Zablokuj wykonanie. Wskaż krok i przycisk poprawy. |
| Błąd | Cykl reguł, nieistniejący krok docelowy, niewykonalne obowiązkowe okno | Zablokuj do usunięcia przyczyny. |
| Ostrzeżenie | Pogłoska, niepewny wynik, niewielki margines, wariant awaryjny bez czasu na dokończenie | Pozwól przejść dalej z objaśnieniem skutku. |
| Informacja | Pominięty cel dodatkowy, niewykorzystane miejsce w torbie, wcześniejsze przybycie | Pokaż bez wymuszania decyzji. |

Sprawdź oddzielnie ścieżkę główną i osiągalne odnogi. Awaryjne wyjście bez celu jest legalnym zakończeniem niepowodzeniem. Plan główny musi zawierać możliwość zaliczenia wymaganej części bieżącej wizyty, z uwzględnieniem ALL, ANY, wykluczeń i pozostałych wizyt. Nie żądaj ukończenia całej wielodniowej umowy jednego dnia. Nie stosuj limitu 30 kroków i trzech kart z testem z wyszukiwarki LL-029 jako ograniczenia planu gracza.

Torba startowa ma cztery sloty. Symuluj stosy, zużycie, obciążenie i rezerwacje po każdym kroku. Dla wykluczających się gałęzi rezerwuj największe wymagane zużycie w pojedynczym wykonalnym przebiegu, nie sumę wszystkich odnóg. Dwa różne narzędzia muszą fizycznie znaleźć się w torbie. Sakiewka proponuje kwotę potrzebną na najdroższej ścieżce z 20% zapasu. Zapas nie jest obowiązkowy. Obowiązkowy koszt przekraczający posiadane środki blokuje start.

Zmęczenie F przy wejściu wpływa na działania fizyczne według LL-007. Przy progach 50/75/90 stosuj odpowiednio −3/−6/−10 p.p. do testu i +5/10/15% czasu. Rozmowa i czekanie nie są wysiłkiem. Ustal czas i modyfikatory raz na początku czynności. Końcowe F prognozuj z faktycznego wysiłku i szczytowej masy. Zmiana progu po rozliczeniu wpływa na kolejną wizytę.
### 7. Prognozowanie wyniku

Cztery tryby korzystają z tych samych reguł symulacji, ale mają różne źródła danych i różny cel.

| Tryb | Dane | Losowanie | Wynik |
|---|---|---|---|
| Podgląd na osi | Wiedza gracza | Wartości oczekiwane | Szacowane czasy i pozycje znanych postaci |
| Prognoza | Kopie modelu wiedzy | Zwykle 8–16 wspólnych próbek | Rozkład wyników i przyczyn |
| Próba na sucho | Model wiedzy | Stałe ziarno planu | Jeden powtarzalny przykład przebiegu |
| Wykonanie | Pełny świat i stan wizyty | Odrębne ziarno wizyty | Zapis wyniku, kosztów i odkryć |

Po każdej zmianie zwiększ numer wersji oceny. Po 300 ms bez edycji uruchom pracę w tle na niezależnych kopiach stanu. Anuluj starsze zadania, a spóźnione wyniki odrzuć według numeru wersji. Przeliczaj po zmianie czasu, stanu faktu, celu, hipotezy, pozycji kart, wyposażenia, F, efektu i reguły awaryjnej. Samo przesunięcie wskaźnika podglądu nie zmienia planu. Dla słabego telefonu celem jest 8 przebiegów do 2,5 s. Przy ograniczonym budżecie pokaż faktyczną liczbę zakończonych prób i „ocena wstępna”.

W każdym przebiegu wykonaj całą sekwencję z przejściami, zużyciem, czekaniem i regułami awaryjnymi. Nie mnóż szans kolejnych kart jako prognozy całego planu. Wydziel strumienie według rodzaju testu, obiektu, roli i numeru próby. Przesunięcie niezależnej karty nie przelosowuje odczytu. Różne próby tej samej karty mają różne ID. Zestaw próbek dla porównania A/B pozostaje stały w ramach wizyty. Nie udostępniaj rzeczywistego ziarna wykonania.

- **Sukces wizyty** — liczba przebiegów z wykonaniem wymaganych etapów i poprawnym zakończeniem podzielona przez liczbę ukończonych przebiegów. Dla wizyty pośredniej opisz ją jako zaliczenie etapu.
- **Schwytanie** — osobny odsetek przebiegów kończących się tym wynikiem. Nie obliczaj jako dopełnienia sukcesu, bo istnieje też powrót bez celu.
- **Niepewność wiedzy** — osobny opis wynikający z niepoznanych stref i spornych danych zgodnie z LL-016. Nie dawaj informacji o liczbie nieznanych osób ani nie odejmuj tej oceny drugi raz. Przy braku modelu danego ryzyka pokaż „brak oceny”, nie 0%.
- **Precyzja próby** — w szczegółach podaj liczebność, liczbę sukcesów i proponowany 95-procentowy przedział Wilsona dla proporcji. Dla 15/16 to około 72–99%. To rozrzut małej próby modelu, niezależny od niepewności mapy. Przy 16/16 pokaż „Wszystkie 16 prób udane” bez obietnicy gwarantowanego wyniku.
- **Diagnoza** — podaj do trzech głównych przyczyn, identyfikator pierwszego kroku problemowego, liczbę użyć B, liczbę sukcesów po B, typowy czas, najpóźniejsze zakończenie, pozostałe zasoby i wynik opcjonalny. Nie myl późnego powrotu bez celu z sukcesem.

Cel błędu prognozy do 5 p.p. przy pełnej wiedzy z LL-068 sprawdzaj na dużym zbiorze niezależnych wykonań, grupując podobne prognozy. Pojedyncza paczka ośmiu czy szesnastu przebiegów nie daje takiej precyzji. Próg 23/32 z LL-029 służy dopuszczaniu map, nie blokuje świadomego wyboru gracza.

### 8. Próba na sucho

Przycisk uruchamia jeden pełny przebieg na kopii znanego świata. Gdy plan ma błędy konstrukcyjne, pokaż pierwszy błąd z przejściem do poprawki. Dla prawidłowego planu otwórz oś próby, zachowując obrys pierwotnego planu. Wyróżnij pierwszy moment rozbieżności, test, czas, zmianę stanu, uruchomioną regułę, niewykonane kroki i wynik wizyty. „Popraw ten krok” wraca do edycji bez utraty reszty.

Próby są bezpłatne, bez limitu. Nie zmieniają czasu świata, wyposażenia, złota, F, H, reputacji, wiedzy, postępu budowy, treningu, relacji ani liczników ochrony. Nie odsłaniają przyczyny niedostępnej w modelu wiedzy. Identyczny stan i plan dają identyczny ślad. Przy edycji unieważnij wynik, zachowując możliwość świadomego porównania z zapamiętaną wersją. Wykonanie może różnić się od próby ze względu na inny przebieg testów i prawdziwy stan świata.

### 9. Plan B i odruchy

Przy karcie wybierz „Plan B”, warunek, zakres, działanie i punkt dalszego przebiegu. Pokaż czas, wymagane przedmioty i stan celu po przejściu odnogi. Podgląd gałęzi na osi rozpoczyna się przy kroku wyzwalającym. Koszt warunkowej akcji nie wydłuża podstawowego przebiegu. Nie przedstawiaj wyniku gałęzi jako wykonanej czynności przed aktywacją.

- Bazowo jeden slot. Spryt na rangach 1, 3 i 5 daje po jednym kolejnym, razem maksymalnie cztery. Wyświetl np. „1/2 reguł”. Przeniesienie aktywnej reguły do innej karty zachowuje limit. Po utracie dostępnego slotu wymagaj wyboru, nie kasuj szkicu.
- Warunki z modelu planu obejmują check_failed, step_timeout, path_blocked, time, suspicion_on_me, seen_by i alarm. W interfejsie pokaż polskie nazwy i odwołania do jawnych kroków. Błędna pogłoska może zakończyć krok z przyczyną wrong_info. Nie pozwól, aby edytor sprawdzał prawdziwość pogłoski.
- Odpowiedzi obejmują legalną kartę, ograniczone ponowienie, przejście do późniejszego kroku, pozostawienie dopuszczalnego łupu albo przerwanie i powrót. Nie przenoś postaci do następnego miejsca bez czasu dojścia. Nie usuwaj przedmiotów powierzonych wbrew regułom umowy.
- Reguły użytkownika sprawdzaj co tik w kolejności od góry. Pierwsza pasująca przejmuje sterowanie. Proponowana ochrona przed pętlą to pojedyncze użycie reguły na wizytę, skoki wyłącznie w przód i odrębny ograniczony licznik ponowienia tam, gdzie pozwala karta. Nie odpalaj ponownie tej samej reguły wskutek jej własnego błędu. Nie wolno rozliczać akcji dwa razy przy przerwaniu.
- Automatyczny odwrót od 20 minut przed końcem okna nie zużywa slotu. Proponowany priorytet to zakończona wizyta, obowiązkowy odwrót, pierwsza reguła użytkownika, odruch postawy, zwykła kolejka. Już rozpoczętego wyjścia nie przerywaj drugim odwrotem. Przy czynności nieprzerywalnej oznacz oczekujący odwrót i ostrzeż o ryzyku przekroczenia okna. Sprawdź drogę z aktualnym obciążeniem. Odwrót nie gwarantuje sukcesu.
- Postawa ostrożna jest domyślna. Preferuje przerwanie w razie istotnego zagrożenia. Śmiała kontynuuje wykonalne działania zgodnie z regułami gry. Żadna nie pomija wymaganego etapu ani nie tworzy brakującego zasobu. Jeśli obowiązkowy krok stał się niemożliwy bez dopuszczalnej alternatywy, zastosuj powrót z odpowiednią przyczyną. Raport odróżnia decyzję gracza, automatyczny odwrót i odruch.

### 10. Zapis i uruchomienie

Plan pozostaje wersjonowanymi danymi zgodnymi z §8.7. Zapis obejmuje plan_version, quest_id, visit, wersję wiedzy i profilu, loadout, stance, start, steps i contingencies. Krok przechowuje stałe id, do, znany target lub to, wymagania, parametry, opcjonalne until, timeout_min i max_tries. Reguła ma ID, priorytet, warunek, akcje i wskazanie dalszego kroku. Przechowuj numer dnia przy godzinach przez północ. Wyliczane pozycje i prognozy nie są źródłem prawdy o zasobach.

„Dalej” pokazuje zestawienie celów, dzień powrotu, stan torby, sakiewkę, ryzyko, pozostałe premie i dostępne reguły. Cofnięcie zachowuje plan. „Ruszamy” jeszcze raz sprawdza aktualność wersji, zasoby i terminy. Przy zmianie danych wymaga ponownego potwierdzenia. Identyfikator i ziarno właściwej wizyty są stałe przed ostatecznym zatwierdzeniem. Zablokuj wielokrotne dotknięcie. Zamroź plan i rozlicz pełną symulację raz, atomowo zapisz wynik, koszty, odkrycia i ślad przed licznikiem. Restart nie tworzy nowej wizyty. Do ujawnienia raportu nie zdradzaj wyniku przez zmianę stanu planera. Raport czyta ślad, nie losuje ponownie.

### 11. Przykład „Sygnatura cechu”

Kontynuacja LL-016. Postać zna miejsce spotkania i aktualną serię VII. Zadaniem tej wizyty jest odczytanie konkretnej pozycji, potwierdzenie jej u N20 i wykonanie odpisu w B07. Okno przykładowej lokacji w dniu 2 trwa 06.00–15.00, blok kalendarzowy od D1 23.00 do D2 23.00. Termin umowy D3 05.00. Po pełnej wizycie pozostanie sześć godzin. W przykładzie przyjęto uproszczone czasy i jeden arkusz w torbie.

| Czas | Przebieg bez komplikacji |
|---|---|
| 12.35–12.37 | Wejście do sieni E05 |
| 12.37–12.47 | Przejście przez hol S02 do archiwum T01 |
| 12.47–12.55 | Odczyt indeksu I33, 65% na test |
| 12.55–13.00 | Czekanie na obecność archiwistki, limit 30 minut |
| 13.00–13.15 | Rozmowa z N20 |
| 13.15–13.20 | Przejście do izby pisarza |
| 13.20–13.32 | Odpis I24, zużycie jednego arkusza |
| 13.32–13.44 | Powrót przez hol i wyjście |

W próbie demonstracyjnej pierwszy test zawodzi o 12.55. Plan B ponawia odczyt do 13.03. Rozmowa rozpoczyna się od razu, ponieważ N20 już jest na miejscu. Wyjście następuje o 13.47. Osiem minut ponowienia przesunęło koniec tylko o trzy minuty, bo pozostałe pięć zastąpiło oczekiwanie.

| Wejście | Bez planu B | Jedno ponowienie, 8 min | Pomocniczy spis, 18 min |
|---|---:|---:|---:|
| 12.35 | 10/16 | 15/16 | 16/16 |
| 13.20 | 10/16 | 10/16 | 10/16 |

Przy wejściu o 13.20 odczyt kończy się o 13.40. Bez komplikacji rozmowa trwa do 13.55. Po ponowieniu skończyłaby się o 14.03. Pokaż „Plan B nie mieści się przed końcem spotkania. Przesuń wejście wcześniej”. W tym przykładzie dodatkowa karta porównania wzoru poprawia test, ale także zajmuje dziesięć minut i przy późnym wejściu może całkowicie zablokować spotkanie.

### 12. Warunki odbioru

- Przesunięcie odpisu przed rozmowę i brak arkusza blokują start. Cofnięcie przywraca komplet zależności. Zmiana kolejności nie przepina reguły do innego kroku.
- Wejście o 12.35 daje powyższy ślad i prognozy demonstratora. Przy limicie krótszym niż wymagany czas oczekiwania sprawdź regułę przekroczenia czasu. Zweryfikuj zdarzenie dokładnie na granicy.
- Dwie reguły spełnione w tym samym tiku uruchamiają tylko pierwszą. Testuj brak slotu, utratę zasobu, cykl, automatyczny odwrót, nieosiągalne wyjście i brak podwójnego użycia.
- Dwa światy różniące się ukrytym faktem dają tę samą prognozę i próbę. Wielokrotna próba nie wpływa na pełny stan, zapis, koszty ani ziarno. Spóźniony wynik oceny nie zastępuje nowej wersji.
- Testy czasu obejmują 23.59/00.00, 04.59/05.00, końce okien, zmianę F 49/50 i 89/90, ciężar po podjęciu celu i wygaśnięcie potwierdzenia w trakcie planu.
- Na telefonie w poziomie sprawdź edycję 8–12 kroków przez nową osobę w 90 s, PL/EN, pola dotyku, TalkBack, tryb offline, wznowienie, podwójne potwierdzenie i poprawę po nieudanej wizycie.

**Zakres demonstratora HTML.** Cztery znane strefy, automatyczne dojścia, siedem kart scenariusza, kolejność i cofanie, oś czasu, porównanie, jedna reguła i 16 powtarzalnych próbek o numerach 105–120. Próba odtwarza próbkę 105. Używa minut i uproszczonego losowania. Wskaźnik niepewności dotyczy ustalonej wiedzy przykładu. Nie symuluje pełnej obsady, schwytania, wszystkich odruchów, prawdziwego wykonania, trwałego zapisu ani całego katalogu gry. Prototyp jest narzędziem do sprawdzenia decyzji projektowych.
