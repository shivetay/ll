## Symulacja skoku • solo offline • projekt v1

**Decyzja gracza kończy się na „Ruszamy”.** Gracz wybiera plan, postawę i reakcje przed wizytą. Po zatwierdzeniu silnik oblicza skok, utrwala wynik, pokazuje neutralny licznik, następnie raport i powtórkę. Żadnego sterowania w trakcie, kampanii po samouczku ani PvP. Grywalna decyzja po porażce to poprawienie konkretnego kroku na podstawie wiedzy zdobytej w wizycie.

Punkty odniesienia to §2.6–7, §6.4–5, §9, §10.4–5, §14, LL-007, LL-009, LL-011, LL-017, LL-033 i LL-040. **Propozycje v1** obejmują kolejność remisów, liczby przyrostu i zaniku podejrzeń, długość odruchu, regułę kontaktu, końcówkę po zamknięciu i budżet zabezpieczający przed pętlą. Do kalibracji w LL-068. Nie zmieniamy cennika, nagród ani progów postaci.

### 1. Cztery tryby i powtórka

| Tryb | Dane wejściowe | Losowania i skutki |
|---|---|---|
| Podgląd osi | Wyłącznie aktualna wiedza i przyjęte hipotezy | Oczekiwane czasy, zakresy, bez losu i zapisu. |
| Próba na sucho | Kopia modelu wiedzy, szkicu, profilu i torby | Jedna stała próbka, powtarzalny ślad. Bez kosztu i odkryć. |
| Ocena | Ten sam model wiedzy | 8–16 wspólnych próbek dla A/B. Osobno sukces, schwytanie, brak czasu, uruchomienia B i obszar niewiedzy. |
| Wykonanie | Pełny stan świata i osobno wiedza postaci | Jedno ziarno wizyty. Jedna transakcja kosztów, zmian i wyniku. |
| Powtórka | Zapis zdarzeń i znane graczowi przestrzenie | Odczyt bez wywoływania symulatora, także po zmianie wersji balansu. |

Wykonanie zna całą mapę w celu rozstrzygania zdarzeń. Wybór drogi, warunków B i odruchu postaci czyta wyłącznie informacje dostępne postaci w danej sekundzie. NPC ma własną pamięć. Prognoza nigdy nie odwołuje się do niewidocznego NPC, ukrytej topologii ani prawdziwości pogłoski. Próba nie aktualizuje notatnika. Jeżeli dwie lokacje różnią się wyłącznie sekretem, mają identyczną talię, podgląd, próbę i prognozę.

### 2. Start, blokada i czas

1. „Dalej” sprawdza spójność ID, przejść, warunków, prób, okien przez północ, rezerwacji i powrotu. Niemożliwa konstrukcja blokuje zatwierdzenie. Hipoteza i ryzykowny margines wymagają jawnego wskazania na osi. Nie sprawdzaj tajnych danych.
2. Przed potwierdzeniem ustal stałe visit_id i ziarno. „Ruszamy” porównuje rewizje kontraktu, świata, profilu, przedmiotów i wiedzy. Przy zmianie wróć do przygotowania. Podwójne dotknięcie pobiera istniejącą wizytę.
3. Zapisz zamiar ze stanem początkowym i rezerwacjami. Uruchom symulację na kopii. Utrwal razem wynik, stan po wizycie, rozliczenie, fakty, ślad i czas odsłonięcia. Po awarii przed zatwierdzeniem odtwórz tę samą kopię i ziarno. Po zatwierdzeniu czytaj wynik. Nie wykonuj ponownie operacji gospodarczych.
4. Kalendarz używa całkowitych minut od świtu, symulacja sekund od wejścia, prezentacja rzeczywistych sekund urządzenia. Wizyta kosztuje 1440 minut raz. Czekanie wewnątrz jest wliczone. Wyjście musi być wcześniej niż koniec okna lokacji. Powrót kalendarzowy na granicy terminu kontraktu jest dozwolony. Świt o 05.00 i północ to odrębne zdarzenia.
5. Proponowany licznik §2.6 wynosi 10 + 3 × planowane minuty, zaokrąglone w górę i ograniczone do 30–180 sekund. Użyj planu sprzed losowania, żeby długość nie zdradzała wyniku. „Skok trwa” pokazuje ilustrację i czas. Blokuj dalszą zmianę czasu świata, wyposażenia wizyty i drugi start. Dozwolone zakupy z wolnego salda zapisuj oddzielnie. Nie ujawniaj wyniku przez ceny, pasek F, H, rangę, ofertę ani powiadomienie. Po restarcie odczytaj zapisany stan licznika. Przy wiarygodnej ciągłości zegara monotonicznego kontynuuj pozostały czas. Przy jej utracie pokaż [utrwalony raport](../start/04-zapis.md) zgodnie z LL-052, bez ponownego rozliczenia.

### 3. Jedna sekunda symulacji

Wszystkie okresy mają postać [początek, koniec). Karta od 12.47.00 przez 480 s kończy się o 12.55.00. W sekundzie granicznej najpierw rozlicz pełny poprzedni przedział, potem decyduj o kolejnym. Na t=0 pomiń skutki wcześniejszego przedziału. Każda faza czyta zamrożone wejście i zbiera zmiany przed ich zastosowaniem.

| Faza na granicy t | Rozstrzygnięcie |
|---|---|
| 1. Termin i ruch | Odczytaj zamiary ruchu z poprzedniej sekundy. Rozstrzygnij zajętość, fizyczny kontakt i obowiązujące od t blokady przejść. Kontakt uprawnionego ścigającego ma pierwszeństwo przed A14. Zamknięcie wyjścia dokładnie w t blokuje jego ukończenie. |
| 2. Zakończenia | Zatwierdź legalny ostatni tik karty, jeden test i skutek albo porażkę. Rozmowa kończąca się w chwili końca dyżuru jest ważna. A14 kończy wizytę od razu, jeżeli spełnia ścisły termin. Nigdy nie wykonuj kolejnych faz dla wyniku terminalnego. |
| 3. Zmiany świata | Wygaszaj statusy, zmień bloki harmonogramu i stan stref, przyjmij zaplanowane wiadomości. Wykonaj zdarzenia kalendarza we właściwej kolejności. Rozlicz zdarzenie A01 przed jej limitem, po zmianie obecności. |
| 4. Obserwacje | Zbierz zdarzenia ukończonych działań i ruchu. Każdy NPC ocenia ten sam obraz świata. Wyznacz nowe wspomnienia i reakcje, następnie zatwierdź je jednocześnie. Nie przekazuj informacji łańcuchowo przez kilku NPC w jednym tiku. |
| 5. Alarm i wiedza | Połącz zgłoszenia i zegary jednym maksimum, przypisz przyczyny. Zapisz publiczne sygnały, dostrzeżone fakty i błędne informacje. Dopiero ten stan wolno czytać regułom postaci. |
| 6. Sterowanie | Sprawdź odwrót, przerwanie, plan B, odruch i kolejny krok. Sprawdź cel oraz rezerwacje. Wydaj koszt startowy dokładnie raz. Kolejna karta może zacząć się w sekundzie zakończenia poprzedniej. |
| 7. Następny przedział | Wyznacz zamiary na [t,t+1), uwzględnij pozycje, czas, masę i dostępność punktu. Zdarzenie powstałe po fazie 4 najwcześniej trafia do obserwacji w t+1. Zapisz zmiany, identyfikatory przyczyn i opcjonalny skrót kontrolny. |

**Remisy.** Terminalne schwytanie przerywa nawet kartę nieprzerywalną i blokuje jej skutek. Wyjście zakończone przed zamknięciem wygrywa z nowym odruchem. Zakończony odpis pozostaje wykonany, gdy w tej samej sekundzie pojawia się sygnał B. Termin alarmu wyliczony wcześniej wchodzi w fazie 1, nowe zgłoszenie fazy 5 nie działa wstecz. A01 z warunkiem „jest obecna” może zająć zero sekund, „właśnie przyszła” nie odtwarza historii. Łańcuch bezczasowych przejść obsłuż w fazie 6 bez dodatkowego tyknięcia NPC, kosztów i zmiany F. Limit ochronny 64 przejść na granicę. Jego przekroczenie oznacza błąd danych, wycofanie transakcji i diagnostykę bez kary.

### 4. Wykonawca kroków

- Krok przechodzi przez oczekiwanie, dojście, sprawdzenie, aktywność i jeden stan końcowy — ukończony, pominięty, zablokowany, nieudany albo przerwany. Przejście do innego punktu zawsze wymaga połączonej drogi. Przy remisie wybierz najkrótszy znany czas po obciążeniu, następnie stałe ID wyjścia i leksykograficzną kolejność ID odcinków. Zmiana przejścia lub masy unieważnia koszt pozostałej drogi.
- Na siatce przechowuj pozycję i resztę ruchu w tysięcznych kafla. Sprawdź wszystkie przekroczone pola i zamiany miejsc w odpowiedniej kolejności, także przy biegu. Dla konfliktu dwóch zwykłych aktorów pierwszeństwo ma wcześniejsza rezerwacja punktu, później stałe ID. Drugi czeka jedną sekundę i przelicza drogę. Zator przekraczający limit kroku daje step_timeout. Brak legalnego połączenia daje path_blocked. Rozmówcy i kolejki używają miejsc z profilu obiektu.
- Sprawdź tożsamość rzeczy, metodę, okno, koszt, wolne miejsce po operacji i potwierdzony dostęp. Spełniony wcześniej cel pomiń. Brak warunku przed startem kosztuje 0. Fałszywa hipoteza po faktycznym sprawdzeniu daje wrong_info i korektę jednego faktu. Nie cofaj przebytej drogi.
- W momencie startu zamroź czas, bazę testu, premie, F i aktywne efekty zgodnie z LL-017. Zużyj materiał, trwałość i zatwierdzone kwoty. Postęp reprezentuje pozostała liczba sekund. Wymagania ciągłe, np. obecność rozmówcy, sprawdzaj w każdym zajętym przedziale. Utrata celu kończy próbę z target_lost. Dla przekroczonego limitu oczekiwania zapisz step_timeout.
- Przy końcu testowanej karty los 0–9999 musi być mniejszy od szansy w setnych procenta. Dla 65% los 6499 przechodzi, 6500 zawodzi. Bez rzutu pomiń RNG. Transfer, cel, zmiana masy i dowód tworzą jedną operację. Nie zwracaj zużycia po niepowodzeniu. Wydany zasób, próba i efekt mają oddzielne klucze jednokrotnego zapisu.
- **Przerwania.** Ruch zatrzymuje się w osiągniętej pozycji, pozostałą trasę wyznacz ponownie. A01/A02 można wznowić z pierwotnym limitem. A32 zachowuje wyłącznie ukończone obserwacje. Przerwane A28/A31 tracą postęp. Nowa próba wymaga jawnego zezwolenia, czasu i nowego materiału. A23 ma niepodzielny zapis pary, A14 po rozpoczęciu przejścia nie przyjmuje drugiego odwrotu. Dla kart bez jawnego wyjątku można anulować pracę przed fazą końcową, bez automatycznego wznowienia. Zobowiązanie do odwrotu pozostaje w kolejce do pierwszej legalnej granicy.
- A12 rozwija jeden ciąg przejść, A09 w A14 nie powtarza opłaty. Aktywne sekundy fizyczne sumuj z faktycznie przepracowanych przedziałów bez nachodzenia. Zmianę F według LL-007 zastosuj po wizycie. Utrzymuj maksymalne rzeczywiste obciążenie i osobno koszt sakiewki.

### 5. NPC, pamięć i rozpoznanie w grze

Każdy aktor ma archetyp, stałą tożsamość osoby, instancję wizyty, rolę w tej lokacji, bieżący blok i cel, listę uprawnień, stan reakcji i czas jego końca. Harmonogram z LL-009 jest już wylosowany na wizytę. Nie losuj przesunięć ponownie po rozmowie, alarmie ani przy przewijaniu. Zadania zastępcze respektują istniejącą obsadę. Powrót prowadzi do aktualnego wykonalnego bloku, bez nadrabiania opuszczonych obowiązków i bez teleportacji.

| Rola | Co robi po zdarzeniu | Czego nie robi |
|---|---|---|
| Mieszkaniec, gość, służba | Wstrzymuje zajęcie, zapamiętuje własną obserwację. Przy potwierdzonym naruszeniu może przekazać relację zgodnie z profilem. | Nie otrzymuje automatycznie wiedzy całej lokacji ani uprawnienia do schwytania. |
| Usługodawca, np. N20 | Ma rezerwację stanowiska, uczestników i węzeł rozmowy. Zdarzenie odwołujące usługę kończy tylko zależne kroki. | Nie anuluje podpisanego dokumentu z powodu późniejszej zmiany dyżuru. |
| Dozorczyni N23 | Porównuje wpis z widoczną sytuacją, potwierdza przybycie, tworzy zgłoszenie przy rozbieżności. | Sam wpis w planie dnia nie dowodzi obecności. |
| Straż miejska N22 | Przejmuje zgłoszenie, przechodzi do sprawdzenia, potwierdzenia, pościgu lub przekazania alarmu według roli. | Odebrana relacja nie aktualizuje na żywo pozycji postaci. |
| Zwierzę z profilem tropienia | Aktualizuje stan gry w rytmie §9.4 co 5 tików. Rozproszenie A21 zawiesza własną reakcję na 600 s. | Nie prowadzi dialogów i nie nadaje kary relacji. |

**Pamięć.** Rekord ma origin_id, źródło bezpośrednie, tick, miejsce ostatniej obserwacji, kategorię, identyfikację osoby lub brak, siłę i termin. Przekazanie w t dociera najwcześniej w t+1 zgodnie z profilem komunikacji. Kopia zachowuje origin_id. Odbiorca przetwarza dane źródło raz, nowszy własny fakt ma pierwszeństwo. Każda fala wiadomości ma zbiór odwiedzonych odbiorców. Brak nieskończonego rozsyłania i mnożenia reputacji. Po wizycie utrwalaj wyłącznie fabularnie uzasadnione fakty kontraktu, zobowiązania i lokalną czujność. Chwilowe podejrzenie i alarm wygasają.

**Wskaźnik gry S.** Oddziel podejrzenie dotyczące miejsca od podejrzenia powiązanego z postacią. S należy do pary NPC–podmiot, 0–1000. Progi dotyczą umownych zdarzeń gry z §9. Nie dodawaj ponownie premii za kartę ani nie losuj drugiego testu umiejętności. Dla każdej pary i sekundy wybierz najwyższą klasę niezależnego sygnału, pozostałe zachowaj w śladzie. Przy remisie wybierz najniższe ID.

| Sygnał modelu gry | Zmiana | Znaczenie |
|---|---:|---|
| Zwykła czynność zgodna z rolą | 0 | Obecność gościa w dozwolonej strefie nie stanowi naruszenia. |
| Słaba niezgodność | +100 | Niepewny ślad w pamięci. |
| Wyraźny konflikt reguły | +250 | Sprawdzenie osoby lub miejsca zależnie od treści. |
| Potwierdzony ślad albo wiarygodne zgłoszenie | minimum 400 | Uruchamia sprawdzenie. Wiadomość sama nie identyfikuje postaci. |
| Bezpośrednie potwierdzenie niedozwolonej czynności | 1000 | Powiąż zdarzenie z postacią i potwierdź rozpoznanie. |

Po 10 pełnych sekundach bez nowego sygnału od 11. sekundy odejmuj 10 na sekundę do zera. Przy S≥400 zapisz Suspicious i przyczynę. Przy S≥700 rozpocznij Investigate, także gdy chodzi wyłącznie o miejsce. Przy S=1000 bez identyfikacji pozostaje sprawdzenie. **Wykrycie** wymaga powiązania z osobą i bezpośredniego rozpoznania naruszenia lub osiągnięcia 1000 przy ciągłej, aktualnej obserwacji zidentyfikowanego konfliktu. Sam wysoki wskaźnik miejsca nie wyzwala seen_by. Na potrzeby odruchu użyj tylko sygnałów o postaci, które zostały jej zakomunikowane w świecie gry. Warunek nie może działać jak podgląd cudzej pamięci.

**Przejścia stanów.** Rutyna → podejrzenie → sprawdzanie ostatniego faktu → poszukiwanie przez przypisane 300–480 sekund → powrót. Bez potwierdzenia i przy S<250 można zakończyć zwykłe podejrzenie. Bezpośrednie rozpoznanie przechodzi do Alert. Aktor z funkcją pościgu rozpoczyna Chase, zgłaszający realizuje RaiseAlarm zgodnie z czasem zadania w profilu. Gdy oba uprawnienia ma jedna osoba, wybiera przypisane zadanie priorytetowe, drugie oczekuje. Utrata bieżącej obserwacji zostawia ostatnią pozycję z datą. Po dotarciu bez nowego potwierdzenia rozpoczyna się Search. Brak celu po czasie kończy Search. Nowy niezależny fakt może zmienić zadanie. Statusy czasowe wygasają raz, potem aktor wybiera najpilniejszą nadal aktualną sprawę. Kolejność to niedostępność aktora, potwierdzone zdarzenie, rola alarmowa, sprawdzanie, zwykła rozmowa i rutyna.

**Schwytanie** jest wynikiem kontaktu w symulacji. Uprawniony i aktywny NPC w stanie Chase musi osiągnąć pole postaci albo minąć ją na tej samej krawędzi w przeciwnym kierunku w tym samym czasie. Porównuj odcinki z czasem przejścia, samo odwiedzenie pola w różnych chwilach nie wystarcza. Kontakt z cywilem lub samo rozpoznanie nie kończą skoku. Gdy kilku NPC spełnia warunek równocześnie, zapisz jeden wynik i przypisz najniższe ID jako główną przyczynę.

### 6. Alarm lokacji

| Stan | Zdarzenie przejścia | Skutek w symulacji |
|---|---|---|
| 0 Spokój | Start zwykłej wizyty | Harmonogram i indywidualne reakcje. |
| 1 Niepokój | Potwierdzony ślad wymagający reakcji strefy | Przydziel sprawdzenie dostępnej obsadzie. Zakończ zadanie po wyjaśnieniu. |
| 2 Alarm | Doręczone zgłoszenie poziomu 2, zdarzenie lokacji z tym poziomem albo zamknięcie okna przy postaci w środku | Zapisz pierwsze t2. Uruchom przypisane role rezerwowe i zaplanuj zmianę stanu bram i kraty kanału na t2+180 s. |
| 3 Obława | Alarm 2 trwa dłużej niż 15 min | W t2+901 zamknij zwykłe wyjścia, zastosuj wariant oświetlenia i obsady obławy. Pozostają tylko istniejące wyjątki przewidziane przez lokację. |

W v1 poziom jest najwyższym ogłoszonym stanem tej wizyty i nie maleje. Poszczególni NPC mogą wrócić do rutyny. Przy równoczesnych zgłoszeniach przyjmij maksimum i zachowaj źródła. Nie odtwarzaj niższego poziomu ani nie resetuj t2. Dodatkowe role pochodzą z puli lokacji, bez mnożenia osób. Alarm nie nadaje wszystkim aktualnej pozycji gracza. Zmiana przejścia wymusza sprawdzenie rozpoczętej trasy. Zamknięcie zajętej krawędzi zatrzymuje postać po stronie ostatniego legalnego pola.

**Granica wizyty.** Przy końcu okna postać pozostająca wewnątrz otrzymuje zdarzenie wykrycia i co najmniej alarm 2. Zablokuj realizację kolejnych celów. Propozycja v1 dopuszcza do 180 s wyłącznie na dokończenie spóźnionego odwrotu. Wyjście w tym okresie kończy się oceną ucieczki z naruszeniem okna, bez sukcesu terminowego. Wcześniejszy stan blokad nadal obowiązuje. Na granicy +180 s pierwszeństwo ma końcowe zatrzymanie przez zmianę warty. Jeżeli mapa jest poprawna, lecz nie ma dostępnej drogi, czekaj tylko do kolejnego zdarzenia mogącego zmienić sytuację lub do granicy. Uszkodzony graf wejściowy to błąd danych bez kary.

### 7. Decyzje automatyczne i B

**Porządek bez remisów** — wynik terminalny → obowiązkowy odwrót → pierwsza pasująca reguła gracza → odruch postawy → kolejka zwykła. Oceniaj co sekundę i na granicach zdarzeń. Wykonanie reguły nie cofa rozliczonego tiku. Trwający odwrót utrzymuje cel powrotu, przelicza jedynie znaną trasę. Nie rozpoczyna kolejnego odwrotu. Twardy odwrót włącza się na 1200 s przed końcem okna, również przy wejściu po tym progu. Nie zajmuje slotu. Obowiązuje do końca wizyty.

| Warunek w edytorze | Moment oceny |
|---|---|
| check_failed(krok) | Raz na nieudaną próbę, z ID kroku i numerem próby. |
| step_timeout(krok) | Po przekroczeniu dozwolonego czekania, jeżeli na granicy nie zaszło zdarzenie. |
| path_blocked | Po nieudanej walidacji bieżącego połączenia. Nie ujawnia nieznanej drogi. |
| time(dzień, godzina) | Przy pierwszym osiągnięciu lub przekroczeniu terminu, także po przeskoku. |
| suspicion_on_me(próg) | Przejście jawnego podejrzenia o postaci przez próg od dołu. |
| seen_by(osoba lub dowolny) | Nowe jawne wykrycie. Dla nieznanej osoby można użyć jedynie wariantu ogólnego. |
| alarm(n) | Pierwsze osiągnięcie co najmniej n, w tym przeskok 0→2. |

wrong_info, target_lost i resource_missing są przyczynami wykonania. Do reguły path_blocked przekaż wyłącznie faktyczną blokadę trasy. Pozostałe przyczyny bez przypisanej reguły przechodzą do zachowania domyślnego. Nie traktuj ich jak przegranego rzutu.

1. Jeden slot bazowy, do czterech. Proponowane profile z dziewięcioma ścieżkami dostają +1 za Inteligencję III i +2 za VI. Dla starych profili do migracji stosuj wyłącznie Spryt I/III/V. Nadmiarowe reguły zachowaj do wyboru przed startem.
2. Reguła ma ID, kolejność, zakres kroku lub wizyty, warunek, listę kart i wskazanie dalszego kroku. Porównuj kolejność, potem ID. Pierwszą zgodną oznacz jako zużytą przed wykonaniem. Zapisz wyparte reguły. Nie odtwarzaj jednosekundowego zdarzenia dla drugiej reguły później. Oczekującą reakcję na nieprzerywalny krok zapamiętaj wraz ze źródłem. Obowiązkowy odwrót może ją zastąpić.
3. Dopuszczalne odpowiedzi to legalna karta, ponowienie, przejście do późniejszego kroku, pozostawienie dozwolonego łupu i powrót. Skok do kroku wymaga dojścia i jego warunków. Nie wolno usunąć rzeczy powierzonej, stworzyć zasobów ani pominąć wymaganego dowodu. Po zmianie masy odśwież koszt drogi.
4. Odnoga zużywa czas i zasoby dopiero po uruchomieniu. Domyślnie jedna próba łącznie, maksymalnie trzy z talentami. Ponowienie wymaga zwiększonego limitu w planie. Wykonuj tylko skoki w przód poza kontrolowanym ponowieniem. Reguła działa raz na wizytę. Nie wolno jej uruchomić własną porażką. Nowe niezależne zdarzenie może uruchomić pozostałą regułę. W razie niemożliwej odpowiedzi zapisz powód i zastosuj odruch lub zachowanie domyślne bez drugiej reakcji na ten sam sygnał.
5. Bez alternatywy pomiń niewykonalny krok opcjonalny, o ile nie jest wymagany przez kolejny cel. Gdy wymagany krok stał się niemożliwy, zarządź powrót. Przy końcu planu bez A14 walidator wymaga uzupełnienia wyjścia, z wyjątkiem jawnej odnogi powrotu.

### 8. Odruchy postaci

| Zdarzenie | Ostrożna, domyślna | Śmiała |
|---|---|---|
| Jawne S≥400 dotyczące postaci | Przerwij ruch, wybierz osiągalny znany punkt A02 do trzech pól drogi zgodnie z §10.4. Bez punktu zatrzymaj ruch. | Kontynuuj wykonalny krok i zaznacz przyjęte ryzyko w raporcie. |
| Jawne wykrycie | Uruchom powrót do osiągalnego znanego wyjścia. | Dokończ najbliższy wykonalny cel obowiązkowy i wracaj, pomijając premie. Jeżeli już spełniony lub niemożliwy, wracaj od razu. |
| Alarm bez osobistego wykrycia | Przelicz legalność dalszego planu i margines wyjścia. Przy braku marginesu wracaj. | Zachowaj plan, jeżeli wykonalny. |
| Brak drogi lub celu | Wspólne zasady obowiązkowego powrotu i końca okna. | Tak samo. |

Proponowany odruch zatrzymania trwa maksymalnie 15 s postoju po dojściu. Po spadku jawnego S poniżej 250 przez 3 kolejne sekundy może skończyć się wcześniej. Po limicie wróć do poprzedniego celu, jeśli nadal jest legalny. Reaguj raz na epizod. Nowy wymaga wcześniejszego zejścia poniżej 250 na 3 s. Jawne wykrycie może podnieść priorytet w czasie postoju. Przy pracy tracącej postęp z powodu samego podejrzenia zaczekaj do legalnej granicy karty, następnie sprawdź aktualność sygnału. Wykrycie może przerwać pracę. Czas dojścia i postoju jest rzeczywisty. Premie ścieżek pobierz raz z profilu LL-033. Postawa nie dodaje gratisowego rzutu ani ruchu.

### 9. Ślad, rozliczenie i raport

**Wejście** — wersje planu, reguł, schematu i generatora, ID wizyty, kontrakt i numer etapu, stan mapy i obiektów, kalendarz, obsada i bloki, profil, wiedza, torba, postawa, kroki, reguły B, ziarno i tryb. Stosuj PCG32 z osobnymi strumieniami harmonogramu, testów, reakcji wymagających losu i rozliczenia. Klucz strumienia zbuduj ze stałego ID wizyty lub próbki, kategorii, kroku, podmiotu, celu i numeru próby. Nie stosuj indeksu tablicy ani liczby klatek. Uporządkuj kolekcje po trwałych ID i licz na liczbach całkowitych z precyzją ×1000, poza setnymi procenta testów.

**Zdarzenie** — event_id, tick, faza, kolejność, aktor, cel, krok, próba, typ, poprzedni i nowy stan, przyczyna, parent_ids, origin_id, widoczność, zmiany ekwipunku, czas i parametry testu. ID zdarzenia jest unikatowe w wizycie, odnośniki prowadzą wyłącznie wstecz. Przechowuj zmiany oraz odcinki ruchu, bez pustych klatek. Dla diagnostyki zapisuj dodatkowo wartości progów, źródło losowania i pierwszy rozbieżny stan. Ziarna wykonania i dane ukrytych aktorów pozostają poza interfejsem.

**Wynik** — ocena wizyty, stan kontraktu, zrealizowane etapy i dowody, najwyższy alarm, zmiany czujności, zaufania i wiedzy, koszty, F, łup, czasy, powód wyjścia, niewykonane kroki i wskaźnik śladu. Najpierw ustal możliwość kontynuacji. Ocenę wizyty oddziel od stanu umowy.

| Ocena | Przykład |
|---|---|
| Udana | Wymagany etap i wyjście na czas, spełnione warunki pełnej oceny. Poprawny etap pośredni może pozostawić aktywną umowę. |
| Częściowa | Wymagany cel osiągnięty, utracony bonus albo jawny ślad obniżający ocenę według umowy. |
| Ucieczka | Powrót bez wymaganego celu lub naruszenie twardego warunku bez schwytania. Nie wypłacaj kontraktu za sam dowolny łup. |
| Schwytanie | Potwierdzony kontakt lub granica końcowego zatrzymania. Pierwsze może pozostawić możliwość powrotu, drugie w tej samej umowie zamyka kontrakt. |

Jedna główna konsekwencja ekonomiczna według LL-040. Przy końcowym rozliczeniu kolejność to schwytanie, niespełniony warunek twardy, komplet wymaganych celów w terminie, ucieczka bez celu, pozostałe wygaśnięcia. Sam alarm nie nalicza kolejnej grzywny. Zachowaj konsekwencje wcześniejszej wizyty. Klucze operacji chronią koszt materiału, wypłatę etapu, podział łupu, XP i karę przed ponowieniem. Twardy warunek może zamknąć umowę mimo odzyskanego przedmiotu.

**Widok gracza.** Po liczniku pokaż ocenę, stan umowy, bilans i do trzech przyczyn. Od wyniku przejdź wstecz po parent_ids do najwcześniejszej jawnej decyzji mającej wpływ na rezultat. Grupuj powtórzenia tej samej przyczyny. Gdy źródło pozostaje nieznane, pokaż najbliższy obserwowalny skutek. Wyróżnij etykietą „Twój plan B”, „Odruch ostrożny”, „Odruch śmiały” albo „Odwrót obowiązkowy”. Dla nieuruchomionego B pokaż dominujący powód, np. „Powrót miał pierwszeństwo”. Przycisk „Popraw krok” zachowuje szkic, przelicza go na aktualnej wiedzy i nie kopiuje losu. Po zamknięciu umowy dostępna jest historia.

Powtórka ma pauzę, ×1/×2/×4/×8, skoki do zdarzeń i tekstową listę ze znacznikami czasu. Na mapie zachowaj mgłę. Oznaczenia kształtem i tekstem, pola 48 dp, napisy dla sygnałów, ograniczony ruch. Przy przewijaniu nie odtwarzaj zaległych dźwięków. Opisane w LL-017 animacje służą wizualizacji już rozliczonych zdarzeń.

### 10. Przykład z planera i przypadki graniczne

**K4, Sygnatura cechu.** N20 przyjmuje od 13.00 do 14.00. Wymagane są sygnatura, zgoda, odpis i powrót. Czas wynosi kolejno 2 min wejścia, 10 min dojścia, 8 min A28, A01 do obecności z limitem 30 min, 15 min A30, 5 min dojścia, 12 min A31, 12 min powrotu łącznie z A14. A28 ma 65%. Wariant pomocniczego spisu wymaga znanego spisu.

| Wejście i zdarzenie | Reakcja | Wynik |
|---|---|---|
| 12.35, sukces A28 o 12.55 | A01 czeka 5 min | Rozmowa 13.00–13.15, odpis 13.20–13.32, wyjście 13.44, 1 arkusz. |
| 12.35, błąd A28 i udana druga próba | Reguła B ponawia do 13.03, A01 trwa 0 | Rozmowa do 13.18, wyjście 13.47. Osiem minut pracy przesuwa koniec o trzy. |
| 12.35, błąd A28 i A29 | Spis do 13.13 | Rozmowa do 13.28, wyjście 13.57. |
| 13.20, błąd i udana druga próba | Sygnatura dopiero o 13.48 | Rozmowa skończyłaby się o 14.03. Nie rozpoczynaj A30 ani A31, zachowaj papier, wracaj. |

**Druga scena kontrolna.** W lokacji testowej o 20.00 rozpoczyna się 90-sekundowy ruch. Po 4 słabych sygnałach jawne S=400. W wariancie ostrożnym bez punktu A02 postać zatrzymuje ruch na 15 s, w śmiałym kontynuuje. Wariant z niezależnym zdarzeniem strefowym od t=20 ma alarm 1. W t=30 pojawia się jawne wykrycie, w t=45 dochodzi wcześniej zaplanowane zgłoszenie alarmu 2. Jawna reguła seen_by z powrotem ma pierwszeństwo przed śmiałym odruchem. Blokada w t=225, obława w t=946 tylko jeżeli wizyta nadal trwa. To syntetyczne zdarzenia do testu kolejności, a nie prawdopodobieństwa konkretnej mapy.

### 11. Optymalizacja, wdrożenie i odbiór

Przeskok do następnego zdarzenia wolno stosować wyłącznie przy dowodzie braku zmiany decyzji po drodze. Wyznacz minimum z końca kroku, zmiany bloku, progu pamięci, wiadomości, ruchu i kontaktu, obserwacji, terminu, wygaśnięcia efektu, reguły czasowej i zmiany alarmu. Jeżeli minimum nie jest pewne, wykonaj zwykły tik. Aktualizuj upływ, pozycje i wartości wygasające również w pominiętym przedziale. Wykonanie referencyjne bez przeskoków ma mieć identyczny uporządkowany ślad zmian i wynik. Na słabszym urządzeniu cel LL-067 to próba do 0,3 s i ocena do 2,5 s. Zmierz, nie zakładaj osiągnięcia budżetu.

**Kolejność dostarczania.** LL-012 zaczyna od zamku LL-008, pięciu poleceń, harmonogramu, wykrycia i śladu. LL-017 dodaje karty podstawowe, LL-018 reguły B, LL-019 pełne stany alarmu i pościg, LL-020 dodatkowe role. LL-039 rozszerza warianty działań. Wymagania dalszych etapów nie powiększają warunku odbioru pierwszego prototypu.

| ID | Próba | Oczekiwany wynik |
|---|---|---|
| S01 | Dwa uruchomienia identycznej wizyty, odwrócona kolejność NPC, arm64 i x86_64 | Identyczny stan i ślad. Przy błędzie podaj pierwszy tik, fazę i różniące się pole. |
| S02 | Światy z różnym sekretem | Przed wykonaniem brak różnicy. Po wykonaniu tylko ujawnione konsekwencje. |
| S03 | 13.45–14.00 i 13.46–14.01, obecność na granicy limitu | Pierwsza rozmowa dozwolona, druga zablokowana. Obecność wygrywa z limitem. |
| S04 | Przerwanie A31 sekundę przed końcem i odwrót w chwili zakończenia | Po jednym arkuszu w obu przypadkach, tylko drugi daje odpis. |
| S05 | Jedna relacja przez dwóch NPC oraz S=1000 dotyczące miejsca | Jedno źródło, bez automatycznego wykrycia osoby. |
| S06 | S=399, 400, utrzymujące się 400, nowy epizod po wyciszeniu | Zero, jeden, nadal jeden, potem drugi odruch. |
| S07 | Alarm 0→2, powtórne zgłoszenie, t2+179/180/900/901 | Jeden t2, zmiana przejścia przy 180, poziom 3 dopiero przy 901. |
| S08 | Dwa warunki B, wykrycie i odwrót na tej samej granicy | Tylko odwrót. Bez odwrotu tylko pierwsza zgodna reguła. |
| S09 | Wadliwa odnoga, skok wstecz, czwarta próba, rzecz powierzona | Walidator odrzuca pętlę, nadmiar i niedozwoloną utratę. Brak podwójnego pobrania. |
| S10 | A14 równocześnie z kontaktem, zamknięciem przejścia lub nowym odruchem | Odpowiednio schwytanie, blokada lub ukończenie. Nigdy dwa wyniki. |
| S11 | Koniec okna i +180 s | Wykrycie i minimum poziom 2, po limicie jedno zatrzymanie. |
| S12 | Restart przed zapisem, po nim, w liczniku i w raporcie | Jedna wizyta, jedna kara lub wypłata, brak przecieku. |
| S13 | Bez przeskoków i z nimi, odtworzenie i przewijanie | Równy ślad. Odtwarzanie nie dotyka stanu gry. |
| S14 | Cztery warianty K4, dwa różne wyniki ostatniej próby | Zgodne godziny, zużycie i liczba prób. Porażka ostatniej próby wymusza powrót. |
| S15 | Pierwsze i drugie schwytanie, termin i alarm w tej samej wizycie | Jedna konsekwencja główna na wizytę, poprawny stan umowy. |
| S16 | Otwarte przejście, ale niekompletny graf danych albo limit 64 | Diagnostyka i przywrócenie spójnego zapisu bez straty zasobów. |

**Zakres demonstratora.** Dwa scenariusze z ręcznie wybranymi wynikami i jawnymi zdarzeniami. Pokazuje rozliczenie osi, skutki postawy i B oraz kolejność progów. Nie zastępuje symulacji wszystkich map, PCG32, obliczeń percepcji przestrzennej, ruchu na siatce, zapisu gry i ekonomii. Testy powyżej są kryteriami implementacji silnika.
