## Generator map i lokacji do zleceń • solo offline

### 1. Co zmienia się przy każdym zleceniu

Po samouczku gracz sam wybiera ofertę. Każda lokacja działa samodzielnie. Nie ma wymogu ukończenia poprzedniej mapy, aktów, drugiego listu ani PvP. Poziom K pochodzi z kontraktu. Lepsze wyposażenie postaci nie podnosi w ukryciu trudności tej samej mapy.

**Stałe dla miejsca** są rozpoznawalny obrys, charakterystyczna przestrzeń, materiały, funkcja pomieszczeń i lista obsługiwanych celów. **Losowane dla oferty** są wariant obrysu, sąsiedztwo pomieszczeń, dodatkowe strefy, obsada, godziny, miejsca celów, wydarzenia i źródła wiedzy. **Zachowane między wizytami** są geometria, tożsamość obiektów, zmiany po działaniach gracza, zebrane rzeczy i odkrycia z datą ważności.

Generator zleceń wybiera typ, K, warunki, termin i wycenę. Generator map odpowiada zgodnym światem albo konkretną przyczyną odrzucenia. Nie zmienia samodzielnie kwoty, celu ani terminu. Przed wystawieniem karty walidator sprawdza ich połączenie. Wartości wynikające z §14.7–9 i wcześniejszych zasad LL-041 są punktem wyjścia. Nowe zakresy dla miejsc, rozkład prefabów, rozmiary i strojenie oceny to propozycje do testów w LL-068.

### 2. Katalog początkowy

Dwanaście rodzin, 30 proponowanych szablonów kontraktów. Ostatnia kolumna to przydział szablonów. Przykładowe cele pokazują potencjał miejsca. Filtr typu, rangi, K, dostępności aktora i daty zawsze obowiązuje. Zwykła tawerna w mieście pozostaje usługą. Mapa zlecenia jest osobną instancją i nie usuwa usług miasta.

| Rodzina | K | Układ i odmiany | Przedmiot / gość / dokument | Liczba |
|---|---|---|---|---:|
| Tawerna | 1–10 | Wspólna sala z dwiema bocznymi izbami | Srebrny kubek / Żeton gościa / Rachunki | 3 |
| Dom kupca | 1–22 | Obieg wokół podwórza | Brosza / Sygnet kupca / Umowa | 3 |
| Warsztat | 1–10 | Dwie pracownie ze wspólnym zapleczem | Matryca / Znaczek czeladnika / Wzornik | 2 |
| Targowisko | 1–15 | Pierścień stoisk. Warianty festyn i turniej | Puchar / Medal zawodnika / Spis gości | 3 |
| Gospoda | 1–10 | Oś między dwoma postojami na szlaku handlowym | Kufer / Żeton woźnicy / List przewozowy | 2 |
| Magazyn | 1–30 | Równoległe ciągi składów z poprzecznymi łącznikami | Skrzynka / Żeton tragarza / Manifest | 3 |
| Dom cechowy | 6–30 | Dziedziniec z krużgankiem. Wariant kościół z klasztorem | Relikwiarz / Medalion / Kronika | 2 |
| Dwór | 6–30 | Skrzydła mieszkalne połączone galerią | Miniatura / Kamea / Testament | 3 |
| Ratusz | 11–30 | Hol rozdziela petentów i urzędników | Pieczęć / Odznaka / Dekret | 2 |
| Kantor | 6–30 | Dwa ciągi obsługi połączone izbą wagi | Sakiewka / Żeton klienta / Weksel | 2 |
| Pałac | 16–30 | Amfilada z pętlą przez ogród | Diadem / Order / Zaproszenie | 2 |
| Zamek | 11–30 | Dwa pierścienie. Warianty baszta i obóz wojskowy | Regalia / Sygnet posła / Akt nadania | 3 |

Odmiana zmienia regułę budowania przestrzeni i obsadę. Samo przemianowanie pomieszczeń jest niewystarczające.

- **Szlak handlowy** łączy dwa postoje, odcinek traktu i odnogę przy gospodzie. Cel transportowy ma dwa różne miejsca odbioru i zdania. Ruchomy tabor ma zapisaną godzinę przybycia i odjazdu.
- **Turniej i festyn** używają targowiska. W pierwszym przypadku środek zajmują arena i trybuna, w drugim scena i pierścień stoisk. Wymagany gospodarz jest dostępny podczas wydarzenia. Poza wydarzeniem taki wariant nie trafia na tablicę.
- **Kościół** ma nawę, boczne kaplice, zakrystię i krużganek. Godziny nabożeństwa zmieniają obecność postaci. Pasują tu kroniki i odzyskanie własności.
- **Baszta** składa się z kolejnych poziomów połączonych parami schodów z identyfikatorami obu końców. W pierwszej wersji jednopoziomowej baszta jest strefą zamku. Wariant piętrowy wymaga obsługi kondygnacji przez planer, symulację i powtórkę.
- **Obóz wojskowy** ma plac zbiórek, namioty, kuchnię i kancelarię. Wykorzystuje czasowe skupiska postaci i cele dokumentowe. Zamiast wnętrz zamkowych używa modułów terenu.
- **Miasto** obsługują również warsztat, kantor, ratusz i dom kupca. Inne rodziny zachowują własne role. Podstawowe usługi i relacje NPC nie zależą od wylosowania ich wariantu.

### 3. Umowa między modułami

| Dane | Zakres |
|---|---|
| Żądanie | quest_id, quest_seed, generator_version, catalog_version, K, typ, szablon, wariant, obowiązkowe etapy i alternatywy, dodatki, modyfikatory, czas świata, termin, źródła wiedzy i znacznik bezpłatnej drogi |
| Warunki walidacji | Profil referencyjny rangi oraz osobno faktyczne zasoby gracza, udźwig, zmęczenie, ceny usług, dostępność kontaktów i terminów. Dane osobowe profilu nie wchodzą do banku |
| Świat | castle.json, schedules.json i facts.json w formacie wspólnym z mapą ręczną. Mapa kafli powstaje z tych samych danych. Osobne przypisanie stage_id → entity_id lub lista ID dla celów zbiorczych |
| Raport | Ziarno, wersje, identyfikator wariantu, skrót geometrii i świata, K, wynik trudności, liczba podejść, wyniki na 32 próbach, zapas minut, koszty, wymagane fakty i kod odrzucenia |
| Zapis | Snapshot świata, aktywny CastleState, stan etapów, czas i wiedza gracza. Raport rozwiązania dostępny wyłącznie w narzędziach projektanta |

Każda strefa ma trwałe ID, funkcję, kondygnację, granice i listę połączeń. Każdy łącznik ma dwa końce, kierunek, szerokość, koszt czasowy, warunek dostępności i identyfikator faktu, jeśli jest odkrywany. Każdy obiekt ma strefę, kafel, rolę, stan i dozwolone interakcje. Eksport odrzuca zduplikowane ID, nieistniejące odwołania, nieparzyste schody i obiekty na polach niedostępnych. Błąd wskazuje plik, ID i pole.

### 4. Budowa mapy w kolejności wykonania

1. **Filtr rodzin.** Przetnij zakres K, wymagane cechy, kalendarz i obsługę etapów. Wybierz rodzinę, potem odmianę. Rodzina z dużą liczbą dekoracji nie dostaje dodatkowej szansy. Porównaj z ostatnimi 10 układami. W razie małej puli poluzuj wyłącznie preferencje różnorodności.
2. **Ziarno.** Z quest_seed wyprowadź ziarno mapy przez wersjonowany hash z ID szablonu, wariantu i numeru próby. Strumienie PCG32 z LL-007 rozdziel na graf, prefaby, obiekty, aktorów, harmonogram, wiedzę i dekoracje. Sortuj po trwałych ID, przy remisie używaj stałej kolejności. Operuj na liczbach całkowitych. Zmiana języka i dekoracji nie może wpłynąć na przejścia ani rozkład zdarzeń.
3. **Graf stref.** Umieść wymagane miejsca i strefę charakterystyczną. Połącz je szkieletem zgodnym z rodziną. Dodaj co najmniej jedną pętlę oraz boczne odnogi z funkcją, np. źródło wiedzy lub cel dodatkowy. Nie twórz pustych ślepych odnóg bez roli. Przelicz odległość od najbliższego wejścia. Dla przedmiotu wybierz najgłębszą zgodną strefę. Dla rozmowy wybierz miejsce publiczne z odpowiednim aktorem. Dla transportu sprawdzaj parę punktów. Głębokość nie zastępuje wymagań celu.
4. **Zależności.** Graf dróg może mieć cykle, graf wymaganych etapów musi być acykliczny. Sprawdź osiągalność iteracyjnie, zaczynając od dostępnych stref i przedmiotów. Dodaj obiekty osiągalne na tym etapie i przelicz dostęp aż do ustalenia zbioru. Odrzuć klucz wymagający samego siebie oraz cykl dwóch zależności. Zweryfikuj alternatywę dostępną dla rangi, wyjście i wymagany zwrot. Stan zużycia zasobów potwierdza pełna symulacja.
5. **Składanie kafli.** Najpierw osadź duże moduły obowiązkowe, potem łączniki, następnie odnogi. Dopasuj kierunek, szerokość, rodzaj podłoża i wysokość gniazd. Obrót lub odbicie jest legalne tylko dla oznaczonych prefabów. Przy kolizji cofnij ostatnie dopasowanie, po wyczerpaniu możliwości odrzuć układ. Zamknij niewykorzystane gniazda. Porównaj osiągalność na kaflach i w grafie dla każdego stanu przejść.
6. **Obiekty.** Co najmniej dwa wejścia, w tym jedno odkrywane podczas rozpoznania. Zapewnij powrót, co najmniej jedno miejsce obserwacji obejmujące strefę celu oraz kryjówkę na każde rozpoczęte 12 kafli głównej drogi. Sprawdź dostęp do pól interakcji. Po umieszczeniu rekwizytów ponów kontrolę przejść. Dodatkowy łup nie może zastąpić wymaganego egzemplarza.
7. **Obsada i czas.** Dopasuj plan dnia do funkcji miejsca. Zarezerwuj obecność osób wymaganych, potem dodaj pozostałe postacie i zdarzenia. Każdy kolejny punkt harmonogramu musi być osiągalny w podanym czasie. Uwzględnij przejście przez północ, rozrzut i zmiany między wizytami. Układaj najpierw plan wstępny, potem rozmieszczaj przeszkody i ponawiaj symulację. Żadna wymagana interakcja nie może zależeć od niedostępnej zdolności.
8. **Wiedza i odbiór.** Wygeneruj źródła faktów, pakiet klienta oraz oddzielny widok projektanta. Waliduj świat po zastosowaniu wszystkich efektów, w tym pogody, wydarzenia, H i stanu poprzedniej wizyty. Zapisz podpis dopiero po przejściu wszystkich kontroli.

### 5. Skala i budżet

| K | Strefy proponowane | Wejścia | Okno | Strażnicy | Psy | Pułapki | Stopień zamków |
|---|---:|---:|---|---:|---:|---:|---|
| 1–5 | 6–9 | 3–4 | 8–9 h | 2–4 | 0 | 0–2 | 1–2 |
| 6–10 | 9–12 | 3 | 7–8 h | 4–6 | 0–1 | 2–3 | 2–3 |
| 11–15 | 10–14 | 2–3 | 6–7 h | 6–8 | 1–2 | 3–5 | 3–4 |
| 16–22 | 12–16 | 2–3 | 5–6 h | 8–11 | 2–3 | 4–6 | 4–5 |
| 23–30 | 14–18 | 2 | 4–5 h | 10–14 | 2–4 | 5–8 | 5–7 |

Zakresy obsady z §14.7 są wzorcem dla zamków. Wariant społeczny lub otwarty wymaga własnego profilu, np. liczby rozmówców, nakładających się godzin i punktów obsługi. Nie wstawiaj do tawerny elementów pozbawionych funkcji tylko po to, aby wyrównać koszt. Dla prostego ręcznego poziomu MVP pozostają osobne wymagania dwóch wejść i jednej kondygnacji.

Budżet B = 10 + 6K. Dla K1, K10 i K30 wynosi 16, 70 i 190. Koszt zawartości z §14.7 służy do budowania kandydata. Każdy modyfikator uwzględnij raz. Rozróżnij koszt elementów i końcową ocenę z symulacji. Przy ocenie porównuj 9B ≤ 10 × wynik ≤ 11B. Przykładowo K10 dopuszcza 63–77. Im mniej podejść, mniejszy zapas czasu i więcej obowiązkowych faktów, tym trudniejszy układ. Kalibracja wyniku na podstawie raportu LL-029 należy do LL-068. Do czasu kalibracji koszt elementów wolno wyświetlać jako szacunek. Nie jest dowodem przejścia testu trudności.

### 6. Powiązanie wszystkich 14 typów z mapą

| Typ | Co rezerwuje generator | Powód odrzucenia |
|---|---|---|
| Kradzież przedmiotu | Jeden właściwy egzemplarz i wyjście | Niezgodny identyfikator lub brak możliwości wyniesienia |
| Kradzież kieszonkowa | Właściwy gość z przypisanym przedmiotem | Gość poza oknem wizyty |
| Kosztowności | Zestaw łupu o wartości co najmniej 50 × K | Po odjęciu rzeczy zastrzeżonych lub uwzględnieniu udźwigu próg jest nieosiągalny |
| Odzyskanie własności | Oryginał ze stanem i odbiorca | Brak możliwego zwrotu w wymaganym stanie |
| Dokumenty | Oryginał, cecha rozpoznawcza i akcja wykonania kopii | Brak dostępnego źródła cechy albo kopii |
| Podmiana | Dwa różne ID i wspólny punkt wymiany | Replika klienta niedostępna lub zbywalna |
| Podrzucenie przedmiotu | Przesyłka i zgodny punkt docelowy | Brak miejsca lub użycie innego przedmiotu |
| Rozpoznanie | 2, 3, 5, 7 lub 10 unikatowych obserwacji zależnie od pasma K | Powtórzone źródło tej samej informacji liczone podwójnie |
| Informacje | Dwie relacje i dostępny dowód rozstrzygający | Brak jednoznacznego ustalenia |
| Udział w wydarzeniu | Wydarzenie, gospodarz i dostępne miejsce spotkania | Puste przecięcie terminów |
| Poszukiwanie skarbu | Wskazówki przypisane do jednego depozytu | Wskazówka wymaga wcześniejszego znalezienia depozytu |
| Transport | Odbiór, przejście z ładunkiem i przekazanie | Dostępna droga działa tylko bez obciążenia |
| Dyplomacja | Dwie strony i dwa potwierdzenia | Druga strona nieosiągalna po pierwszym spotkaniu |
| Wielki skok | Minimum dwie wizyty, potwierdzenie autentyczności i komplet obiektów | Druga wizyta traci wymagany obiekt lub tożsamość mapy |

Sprawdź jednoczesną realizację opcjonalnych warunków z wybraną gałęzią główną. Niewykonalny dodatek usuń przed publikacją i ponownie wyceń ofertę po stronie generatora zleceń. Po akceptacji nie podmieniaj warunków.

### 7. Prefaby i oprawa

Proponowana pierwsza pula zawiera **48 modułów**. Próg odbioru LL-055 pozostaje na poziomie co najmniej 40. Każdy moduł zawiera rzeczywistą przestrzeń gry. Zmiana palety nie liczy się jako osobny prefab.

| Grupa | Liczba | Przykłady |
|---|---:|---|
| Wejścia i obrzeża | 6 | Sień, brama, skraj placu, przystanek na trakcie |
| Łączniki | 8 | Korytarz, zakręt, podcienie, krużganek, galeria |
| Sale wspólne | 8 | Szynk, aula, sala obrad, nawa, sala balowa |
| Zaplecza | 8 | Kuchnia, stajnia, pracownia, skład, wozownia |
| Strefy zadaniowe | 8 | Archiwum, gabinet, depozyt, kancelaria, komnata |
| Plener | 6 | Stragan, scena, ogród, dziedziniec, namiot |
| Zmiany poziomu i progi | 4 | Para schodów, podest, przejście między wnętrzem a placem |

W edytorze zapisz ID i wersję modułu, dozwolone rodziny, wymiary, gniazda, maskę kolizji, warstwy widoczności, punkty interakcji, minimalną wolną przestrzeń, warianty obrotu oraz listę obsługiwanych ról. Odseparuj elementy wpływające na symulację od dekoracji. Warstwy od podłoża po dach muszą pozwalać ukryć elementy zasłaniające aktywną strefę.

Kierunek wizualny to surowe średniowiecze. W tawernie przydymione belki, wytarte ławy i sadza. Na trakcie błoto, koleiny i mokre płótno. W ratuszu zgaszone tkaniny i zużyty kamień. W pałacu ślady dawnego bogactwa, spatynowane okucia, popękane posadzki. Czytelny kontur i symbol odróżniają obiekt interaktywny od dekoracji również bez koloru. Na ekranie 1280 × 720 w poziomie sprawdź zasłanianie małych obiektów, wybór sąsiednich stref i powrót z przybliżenia. Planer i powtórka korzystają z identycznego układu.

### 8. Wiedza, harmonogram i ponowne wizyty

- Klient ujawnia obrys, podstawowe strefy, cel i 1–2 fakty. Wpis o celu nie ujawnia automatycznie całej drogi ani nieznanych postaci. Każdy fakt ma właściciela, źródło, czas pozyskania, termin ważności i warunek unieważnienia. Źródło nie może wymagać tej samej informacji, którą ma dostarczyć.
- Widok gracza, automatyczna trasa, koszt, opis i miniatura korzystają wyłącznie z ujawnionej wiedzy. Porównaj dwa światy różniące się tylko ukrytym przejściem. Do odkrycia faktu obydwa podglądy mają być identyczne. Pełny świat jest dostępny dla wykonania i narzędzi autorskich.
- Po zakończeniu wizyty zachowaj zebrane ID, postęp, stan przejść, położenie przedmiotów powierzonych, czujność i skutki zdarzeń. Zmiana dnia może zmienić harmonogram. Unieważnij wyłącznie zależne obserwacje. Zebrany przedmiot nie odradza się. Nie przenoś skutków do innego niezależnego kontraktu.
- Wykryj z wyprzedzeniem stan po obowiązkowym etapie, który uniemożliwia kolejną wizytę. Przy zmianie CastleState wykonaj ponowną kontrolę pozostałych etapów bez zmiany geometrii. Jeśli plan stał się niemożliwy przez decyzję gracza, stosuj reguły umowy z LL-038. Wada danych generowania nie może być przypisana graczowi jako porażka.

### 9. Dopuszczenie mapy do gry

1. **Struktura.** Prawidłowe ID, brak kolizji i osieroconych stref, zgodne gniazda, realne pola interakcji, zgodność grafu z kaflami, wszystkie wymagane obiekty i minimum jedno osiągalne zakończenie każdej dozwolonej gałęzi.
2. **Czas.** Własne rozpoznanie kosztuje 720 minut, zakup informacji 0, wizyta 1440. Uwzględnij czekanie i osobny zwrot. Wyjście przed końcem lokalnego okna, zakończenie umowy najpóźniej w terminie. Nie naliczaj czasu symulacji wizyty drugi raz.
3. **Zasoby.** Standardowy ekwipunek rangi, brak eliksirów, umiejętności maksymalnie II. Obowiązkowe fakty do zdobycia w czasie lub za najwyżej 20% podstawowej wypłaty. Przy bezpłatnej ofercie sprawdź brak zakupów na każdym etapie także dla H100 i zerowego salda po darmowym odpoczynku. Powyżej K3 sam pakiet klienta nie może wystarczyć do ważnego planu.
4. **Plany.** Bot LL-029 szuka do pięciu odmiennych podejść. Różnicą jest wejście lub zasadnicza metoda, a nie przesunięcie startu. Limit wyszukiwania z §11.3 wynosi 30 kroków i trzy karty z testem. Minimum max(1, 4−floor(K/10)) ważnych podejść na wariant. Dla każdej autorskiej lokacji LL-054 pokaż dodatkowo co najmniej dwa sprawdzone podejścia. Zapas co najmniej max(1, 5−floor(K/8)) minut w krytycznym oknie.
5. **Powtarzalność.** Każde liczone podejście musi zakończyć całą wymaganą sekwencję sukcesem w co najmniej 23 z 32 symulacji. Nie sumuj sukcesów różnych planów. Sprawdź zwrot, jeśli występuje. Testuj również wspólną wykonalność dodatków. Rozróżnij przekroczenie limitu obliczeń, brak rozwiązania i uszkodzone dane.
6. **Próby i bank.** Jedno wspólne ograniczenie ośmiu kandydatów na pozycję tablicy, bez zagnieżdżonych ośmiu ponowień mapy. CI buduje przynajmniej 200 zatwierdzonych ziaren na wspieraną kombinację typu, K i szablonu. Lista wspieranych kombinacji jest jawna. Warianty i modyfikatory wpływające na mechanikę mają osobne podpisy walidacji. Nie stosuj certyfikatu suchego dnia do mapy zmienionej przez burzę.
7. **Telefon offline.** Wybór z banku, kontrola wersji, sumy, dostępności faktów i bieżących zasobów. Cel wydajności do 1,5 s na słabym urządzeniu dla przygotowania mapy z kontrolą, bez blokowania interfejsu. Mierz też czas całej tablicy. Pełny bot na urządzeniu dla zmienionego stanu między wizytami. Gdy zabraknie kandydata, użyj zgodnej rezerwy. Przy uszkodzeniu banku skorzystaj z lokalnej puli ratunkowej. Brak poprawnej zamiany zachowuje ostatni prawidłowy stan bez opłaty. Nie podmieniaj przyjętej mapy po aktualizacji.

Kody raportu obejmują NO_TEMPLATE, BAD_SOCKET, DISCONNECTED, DEPENDENCY_CYCLE, MISSING_TARGET, FACT_UNAVAILABLE, TIME_WINDOW, COST_LIMIT, NO_PLAN, SEARCH_LIMIT, SCORE_RANGE oraz BANK_MISMATCH. Dołącz wersję, ziarno, próbę i ID obiektu. Nie zapisuj danych osobowych. Oddziel statystyki odrzuceń dla rodzin i typów. Przy rozbieżności między urządzeniami porównaj pierwszy różny etap generowania, a następnie pierwszy różny tik.

### 10. Przykład i testy graniczne

**Tawerna, K1, ziarno 41, cel „Srebrny kubek” w atlasie.** Powstaje 9 stref, 9 połączeń i jedna niezależna pętla. Dwa wejścia widoczne na początku prowadzą do stref 1 i 7. Wejście do kuchni (4) ujawnia zwiad. Cel znajduje się w izbie (6). Przykładowe połączenie z pierwszej strefy to 1 → 2 → 5 → 8 → 9 → 6. Po zmianie rodzaju celu na gościa ten sam obrys obsługuje spotkanie bliżej części wspólnej. Ostateczne przypisanie ról w grze wymaga testu zgodności funkcji pomieszczeń.

| Przypadek | Wynik wymagany w grze |
|---|---|
| Te same dane, inny język i kolejność wczytywania | Ten sam skrót geometrii i świata |
| Po zmianie dekoracji pojawia się blokada przejścia | Odrzucenie modułu |
| Plan ma 22/32, inny 23/32 | Tylko drugi liczy się do minimum podejść |
| K10, zapas 3 min, ocena 70 | Odrzucenie, wymagane 4 min |
| Rozpoznanie i dwie wizyty, termin 2 doby | Odrzucenie, potrzeba co najmniej 3600 minut |
| Obowiązkowy obiekt zniknął po wznowieniu | Błąd zapisu, bez ponownego losowania |
| H100, pomoc i oferta na limicie rangi | Obie mapy osiągalne bez wydatków |
| Ósma próba odrzucona | Sprawdzona rezerwa, bez dziewiątej próby |

**Zakres atlasu HTML.** To pomoc projektowa. Pokazuje uproszczone grafy na wspólnej siatce, trzy rodzaje celów, zmianę ziarna oraz przykładową wiedzę klienta i stan po zwiadzie. Używa własnego prostego losowania. Wariantów specjalnych nie przedstawia jako odrębnych map. Nie tworzy produkcyjnych prefabów, harmonogramów, grafiki ani certyfikatu wykonalności. Ziarna atlasu nie są wpisami do banku gry.
