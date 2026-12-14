## Biblioteka wyposażenia i interakcji • solo

Proponowana wersja 1 zawiera 72 rodzaje obiektów dla 48 prefabów. Każdy typ ma dwie odmiany wyglądu lub zastosowania. Wariant A/B należy do pomieszczenia. Odmiana obiektu wynika z jego roli w danym zleceniu. Nie mnożymy liczby unikatowych obiektów przez liczbę kolorów, ustawień ani stanów zużycia.

### Co widzi gracz

W szynku S01 pojawiają się trzy stoły i lada. Wieczorem przy stolikach są dwaj świadkowie. Każdy rozpoznawalny po innym znaku i powiązany z własną relacją. Po zamknięciu szynku przy ladzie można znaleźć rachunek. W obu wariantach droga przez salę pozostaje taka sama. O tym, która wersja trafia na mapę, decydują warunki zlecenia.

Po wskazaniu znanego obiektu pokaż jego nazwę, dostępną czynność, warunek, przewidywany czas i skutek. Gdy brakuje wiedzy, pokaż tylko obserwowalną cechę, np. „Dwie podobne kasety”. Po rozpoznaniu pokaż wynik, np. „Numer odpowiada pokwitowaniu”. Niedostępna czynność wyjaśnia znany powód, np. „Potrzebujesz podpisu drugiej strony”. Po zakończeniu pozwól przeczytać wpis ponownie bez kolejnej nagrody.

### Trzy warstwy

- M01–M24 to meble i trwałe wyposażenie. Zajmują dokładnie obrys z karty prefabu. Zachowują kolizję po opróżnieniu. Mebel nie ma domyślnej zawartości do zabrania.
- I01–I40 to obiekty, oznaczenia i miejsca użycia. Reprezentują interakcje z rzeczą, elementem świata lub konkretną osobą. Znacznik osoby nie jest drugim przedmiotem do zebrania. Pozycja grafiki może leżeć na meblu. Pole obsługi pozostaje w przestrzeni dostępnej dla postaci.
- W01–W08 to opcjonalne detale. Nie otrzymują akcji, wartości, faktów, kolizji ani premii. Wyłączenie tej warstwy nie zmienia przebiegu symulacji.

### Zasady rozmieszczania

1. Wczytaj kartę LL-055, wariant A lub B, maskę czynnych gniazd, piętro i obrót. Ten projekt zachowuje moduł 12 × 12 kafli po 16 px. Narożniki zapisane są w kolejności NW, NE, SW, SE. H oznacza 3 × 1, V 1 × 3, B 2 × 2, C jeden kafel przesunięty o jedno pole od obu krawędzi narożnika do środka. HV w katalogu dopuszcza H albo V. Kropka pozostaje wolna.
2. Ustaw dokładnie jeden mebel w każdym zajętym narożniku. Nie dodawaj nowej kolizji dla przedmiotu, który leży na blacie. Dla punktu bez mebla użyj znacznika posadzki, tablicy ściennej, istniejącej wnęki lub obiektu trzymanego przez aktora. Nie twórz dodatkowego stołu na wolnym polu. Ocena dostępności uwzględnia rzeczywisty obrys i pole obsługi.
3. Zarezerwuj główną interakcję w A na (3,3), w B na (8,3). Wyjątek stanowią D01 i D02, które w obu wariantach używają (3,3). Druga pozycja po znaku + przypada na (3,8). Dwie pozycje tego samego typu zawsze mają różne ID instancji. Dla ugody współdzielą ID dokumentu, ale każda zapisuje podpis innej osoby. Dla T04 oraz B02 są to odpowiednio dwie osoby i dwie partie.
4. Pole (8,8) przeznacz najpierw na wymagane zdanie rzeczy, potem na cel dodatkowy lub efekt otoczenia. Jedno pole obsługuje maksymalnie jedną czynność w tej samej chwili. Jeśli potrzebna jest druga, przenieś ją do zgodnego sąsiedniego modułu z wolnym polem albo odrzuć kandydata. Nie usuwaj celu głównego.
5. Na podstawie harmonogramu zarezerwuj sąsiednie dojście z jednej z czterech stron. Nie stawiaj stałych NPC na gniazdach i centralnych pasach 4–7. Sprawdź drogę do punktu przy zajętych pozostałych stanowiskach. Przejście taboru i połączenie schodów pozostają dostępne. Wariant A/B wybrany przy generowaniu nie zmienia się losowo podczas wizyty.
6. Obracaj jednocześnie meble, źródła efektów, oznaczenia, pola obsługi, kierunek frontu i gniazda. Ćwierćobrót w prawo przelicza (x,y) na (11−y,x). Tekst interfejsu pozostaje poziomy. Po obrocie sprawdź kafle, nie tylko graf.
7. Dodaj do dwóch detali W na moduł, najwyżej jeden tego samego typu. W tabeli wskazano pierwszy wybór. Przy kolizji wizualnej pomiń detal. Nie zakrywaj wskazówek, ikon, numerów ani konturu przejścia. Dekoracje losuj osobnym strumieniem. Wymiana ornamentu nie zmienia świata mechanicznego.

### Rozszerzenia na wolnym czwartym polu

| Obiekt | Zgodne moduły | Ograniczenia |
|---|---|---|
| I37 | B04, T02, T05, T07 | Podmiana wymaga oryginału i dostarczonej repliki. Nigdy dwóch kopii tego samego ID. |
| I38 | E01, B05, T04, P05 | Punkt nadania lub zdania. Obowiązkowy odbiór ma pierwszeństwo przed opcjonalnym dodatkiem. |
| I39 | L01, L06, B08, S08 | Tylko przy znanej lub możliwej do odkrycia kryjówce wskazanej przez generator map. |
| I40 | S01, B01, T01, T06 | Tylko ze źródłem światła i obsługiwaną akcją. Zmiana może wymagać ponownej walidacji planu. |

I37–I40 to kandydaci warunkowi. Punkty kryjówek i oświetlenia całej mapy nadal podlegają LL-041. Jeśli wymaganej funkcji brakuje, dobierz zgodny moduł zamiast zakładać, że dowolny mebel ją zapewnia.

### Stałe wyposażenie

| ID | Obrys | Nazwa | Wygląd | Funkcja | Odmiany | Warunek |
|---|---|---|---|---|---|---|
| M01 | HV | Ława | Wytarte siedzisko i klinowane nogi | Oczekiwanie przy rozmówcy | Zajazdowa z kołkami / urzędowa z numerami | Dłuższym bokiem przy ścianie. Nie doliczaj miejsc jako pól NPC. |
| M02 | HV | Lada | Ciemny dąb z jaśniejszym brzegiem | Wydawanie towaru i rachunków | Szynkowa z obręczami / handlowa z miarą | Front do wnętrza. Obie strony należą do jednego stanowiska. |
| M03 | HV | Stół roboczy | Porysowane klepki ze śladami wosku | Oparcie dla próbki, kopii lub tacy | Kuchenny z deską / rzemieślniczy z formami | Pole obsługi po stronie długiego boku. |
| M04 | HV | Regał | Ugięte półki i matowe wsporniki | Porządkuje partie lub sygnatury | Archiwalny z tasiemkami / spiżarniany z workami | Oznaczenia na froncie. Zasoby wyłącznie w przypisanych pozycjach. |
| M05 | HV | Przegroda | Ciosane pionowe szczapy | Wydziela boks albo część składu | Stajenna z wiązką słomy / magazynowa z numerem | Nie może domknąć aktywnego boku modułu. |
| M06 | HV | Balustrada | Wygładzona poręcz na słupkach | Czytelna granica schodów lub trybuny | Kamienna ze spękaniami / drewniana z klinami | Prowadź wzdłuż krawędzi. Nie wstawiaj na pole zmiany piętra. |
| M07 | HV | Kram | Krzywy stelaż pod postrzępionym płótnem | Obsługa handlu i zamówień | Otwarty z koszami / zwinięty z tablicą | Ustaw od strony placu. Stan zależy od godzin handlu. |
| M08 | HV | Żywopłot | Poszarpane pędy, brunatne liście | Porządkuje skraj ścieżki ogrodowej | Strzyżony / zdziczały z cierniami | Tylko plener. Korona nie zasłania oznaczeń. |
| M09 | HV | Ława chórowa | Wysokie oparcie z pociemniałą snycerką | Miejsce uczestników obrzędu | Prosta / z herbem fundatora | Ustaw zgodnie z osią nawy. Numer miejsca nie jest ID osoby. |
| M10 | HV | Stół obrad | Grube deski z wypalonym godłem | Posiedzenie, lista obecności lub ugoda | Cechowy z kubkami / urzędowy z kałamarzami | Przy dwóch stronach rezerwuj osobne punkty rozmowy. |
| M11 | HV | Szafa depozytowa | Rząd małych, ponumerowanych drzwiczek | Rozdziela depozyty według numeru | Kupiecka z żetonami / cechowa z plakietkami | Dla każdej komórki odrębne ID, zachowaj wspólny obrys. |
| M12 | HV | Obrzeże drogi | Niskie zużyte odboje i drobny tłuczeń | Oddziela pobocze od drogi taboru | Przydrożne z kamieni / portowe z pali | Wyłącznie na obrzeżu poza pasem R. |
| M13 | B | Kufer podróżny | Wypukłe wieko, dwa zmatowiałe pasy | Przechowuje powierzoną rzecz | Gościa z inicjałem / przewoźnika z plombą | Jeden właściciel na instancję. Wieko nie zajmuje kolejnego pola. |
| M14 | B | Biurko | Krzywy blat i jasne plamy po atramencie | Podpisy, rejestracja i odpisy | Pisarza z pulpitem / właściciela z lakiem | Zarezerwuj stronę piszącego i pole użycia, bez nakładania aktora. |
| M15 | B | Stół biesiadny | Stare drewno, ślady po dzbanach | Grupuje gości, wskazuje spotkanie | Nakryty / po uczcie z pustymi misami | Naczynia bez osobnych kolizji. Nie duplikuj rozmówcy. |
| M16 | B | Stos skrzyń | Zbite deski, starte znaki dostawców | Grupuje jednostki ładunku | Związany sznurem / częściowo opróżniony | Po odbiorze zostaje podstawa i ten sam obrys. |
| M17 | B | Łoże | Niski stelaż z zapadniętym siennikiem | Wskazuje prywatne pomieszczenie właściciela | Podróżne z wełną / dworskie z baldachimem | Tylko B08 lub T05. Zasłona gaśnie wizualnie nad postacią. |
| M18 | B | Warsztat mistrza | Masywny pień i zużyte imadło | Porównanie serii oraz wzornika | Jubilerski z formą / introligatorski z prasą | Tylko B04. Próbki należą do etapu, narzędzia pozostają w miejscu. |
| M19 | C | Beczka | Wypaczone klepki i ślady wilgoci | Wyróżnia partię towaru | Z obręczą / z wapienną kreską | Numer na boku widocznym od środka. |
| M20 | C | Słupek | Nacięcia w drewnie, starta podstawa | Punkt orientacyjny lub oznaczenie postoju | Drogowy z karbami / portowy z liną | Nie jest wejściem. Nie zajmuje gniazda. |
| M21 | C | Postument | Kruszące się krawędzie ciemnego kamienia | Podstawa eksponatu lub inskrypcji | Świecki ze znakiem / sakralny z woskiem | Po zabraniu eksponatu zostaje pusta podstawa. |
| M22 | C | Kaseta | Skóra zmatowiała na narożach | Zawiera pojedynczą część kolekcji | Z inicjałem / z numerem serii | Jedna pozycja kolekcji na instancję. Zachowaj stan po odbiorze. |
| M23 | C | Waga szalkowa | Ciemny trójnóg, wypolerowane mosiężne szale | Porównanie wartości albo próbki | Z odważnikami / z próbką odniesienia | T08 lub S07. Obie szale obsługuje jedna interakcja. |
| M24 | C | Kosz | Wystrzępiona wiklina i płócienny wkład | Zbiera drobne przedmioty jednej dostawy | Gospodarczy / targowy z etykietą | Wypełnienie jest dekoracją, dopóki etap nie przypisze przedmiotu. |

### Interakcje i punkty obsługi

| ID | Nazwa | Wygląd | Funkcja | Odmiany | Warunek |
|---|---|---|---|---|---|
| I01 | Znak depozytu | Rozcięty żeton z herbem | Powierz lub odbierz rzecz u gospodarza | Drewno / kość | Sprawdź parę właściciel–rzecz. Pokwitowanie zużywa się raz. |
| I02 | Księga wpisów | Gruby grzbiet i lniana zakładka | Wpisz albo potwierdź jedną pozycję | Goście / wnioski | Klucz wpisu tworzą księga, strona i etap. |
| I03 | Znak taboru | Wypalony symbol koła | Potwierdź przyjazd lub rozpocznij etap dostawy | Postój / przejazd | Wymagana droga R i aktualne okno taboru. |
| I04 | Drogowskaz | Dwie nierówne deszczułki | Odczytaj nazwę odcinka drogi | Pieszy / handlowy | Odsłania nazwę, tylko znane połączenia trafiają do planera. |
| I05 | Zaproszenie | Złożona karta w ciemnej wstędze | Potwierdź umówionego gościa | Ogród / audiencja | Wymaga właściwego gospodarza i terminu. Nie tworzy nowego NPC. |
| I06 | Znak właściciela | Płaski odcisk w barwionym wosku | Ustal właściciela lub producenta | Godło domu / marka cechu | Wymaga znanego wzorca lub dostępnego źródła porównania. |
| I07 | Tuba posłańca | Pociemniała skóra z przewiązką | Odbierz wiadomość | Zwinięta kartka / ustna wiadomość potwierdzona znakiem | Tylko w obecności przypisanego przekazującego wiadomość. |
| I08 | Numer petenta | Mała płytka z nacięciami | Zajmij miejsce i potwierdź obsługę | Zwykły / z wyznaczoną godziną | Jedno miejsce na aktora i termin. Odczekanie rozlicza zegar. |
| I09 | Lista nazwisk | Wytarta deseczka z wąskim arkuszem | Wskaż gościa z wykazu | Prywatna / publiczna | Ujawnij tylko wpis dopuszczony przez źródło wiedzy. |
| I10 | Pakunek | Płótno ściągnięte grubym sznurem | Podejmij lub przekaż ładunek | Kruchy / opieczętowany | Sprawdź udźwig, stan, właściwy punkt przekazania i potwierdzenie. |
| I11 | List przewozowy | Zwinięty arkusz z podwójnym oznaczeniem | Potwierdź odcinek dostawy | Portowy / lądowy | Przypisz do jednej partii i dwóch różnych miejsc. |
| I12 | Tabliczka sali | Starta litera w dębowej ramie | Rozpoznaj właściwe skrzydło lub izbę | Z numerem / z godłem | Odwołanie musi wskazywać istniejącą strefę tego świata. |
| I13 | Rejestr dyżuru | Woskowa tabliczka z krótkimi kreskami | Potwierdź dostępność urzędnika lub gościa | Wpis woźnego / poświadczenie pisarza | Fakt wygasa wraz ze zmianą dyżuru. |
| I14 | Plan pomieszczeń | Płótno z przetartymi liniami | Potwierdź nazwę strefy | Plan biur / plan galerii | Odsłoń wyłącznie powiązany fakt. Nie kopiuj pełnego grafu. |
| I15 | Znak zbiórki | Krąg wytarty w posadzce | Zarejestruj obecność podczas spotkania | Kamień cechowy / znak festynu | Bez kolizji. Obecność sama nie zastępuje wymaganej rozmowy. |
| I16 | Obwieszczenie | Arkusz pod ciężką listwą | Poznaj treść ogłoszenia | Odczyt herolda / wywieszony komunikat | Tylko wariant odczytu wymaga obecności herolda. |
| I17 | Znacznik sprzedawcy | Glazurowana plakietka z ceną | Rozmowa, wydanie zamówienia lub zakup | Kupiec / rzemieślnik | Potwierdź cenę przed zakupem. Zamknięty kram nie przyjmuje złota. |
| I18 | Tablica zamówień | Ciemna deska z kredowymi znakami | Odczytaj partię lub nazwę dostawcy | Kuchenna / straganowa | Po zmianie dostawy unieważnij wyłącznie poprzedni wpis. |
| I19 | Kronika | Ciężka oprawa z okuciami | Potwierdź pochodzenie księgi lub daru | Z komentarzem kronikarza / z wpisem opiekuna | Zwraca jeden identyfikator źródła na wpis. |
| I20 | Punkt obserwacji | Wypolerowany fragment parapetu lub znacznika | Potwierdź zdarzenie albo uczestnika | Stały widok / okno wydarzenia | Wymaga rzeczywistej widoczności i czasu. Ten sam fakt nie zwiększa licznika drugi raz. |
| I21 | Portret | Popękany werniks i ciemna rama | Porównaj podobiznę z miniaturą | Rodowy / cechowy | Wymaga próbki powiązanej z tym samym zadaniem. |
| I22 | Znak świadka | Metalowy krążek przy miejscu gościa | Uzyskaj relację jednej osoby | Świadek / druga strona sporu | Każdy rozmówca ma osobne ID. Dwa odczyty od jednej osoby nie tworzą dwóch relacji. |
| I23 | Rachunek | Nierówny pasek z kolumnami kwot | Porównaj cenę i nazwę odbiorcy | Z szynku / kupiecki | Kwota na rachunku nie zmienia salda. |
| I24 | Protokół | Pergamin spięty lnianym sznurem | Potwierdź treść decyzji, podpis lub odpis | Podpisany oryginał / odpis dokumentu | Kopia ma własne ID i odniesienie do oryginału. |
| I25 | Tablica fundacyjna | Wytarte cyfry w kamieniu | Potwierdź datę lub fundatora | Płyta w nawie / napis ogrodowy | Napis należy do miejsca. Nie trafia do torby. |
| I26 | Arkusz ugody | Dwa pola na podpisy pod tekstem | Zapisz zgodę wskazanej strony | Wspólna sesja / osobne spotkania | Dwa niezależne podpisy, ten sam dokument i jedna wypłata. |
| I27 | Lista uczestników | Płócienny zwój z naszytymi tasiemkami | Potwierdź osobę lub zapisz zgłoszenie | Lista gości / zapisy turniejowe | Rejestracja wymaga organizatora, odczyt tylko dostępnej listy. |
| I28 | Taca wydawcza | Deska z obtartymi uchwytami | Podejmij przygotowaną porcję | Jedna porcja / zamówienie grupowe | Jeden pakiet na zamówienie. Brak automatycznej regeneracji postaci. |
| I29 | Etykieta partii | Twarda karta z wyblakłym atramentem | Odczytaj serię lub porównaj daty | Znak magazynu / data dostawy | Porównanie wymaga dwóch różnych partii. |
| I30 | Próbnik | Rząd skrawków na zaśniedziałym kółku | Ustal zgodność ze wzorcem | Materiał / próbka wagi | Próbka klienta nie jest łupem. Zapisz wynik porównania. |
| I31 | Spis wartości | Płytka z rzędami drobnych nacięć | Wyceń dostępny zbiór | Partia mieszana / kolekcja | Do progu liczą się tylko dozwolone rzeczy faktycznie wyniesione. |
| I32 | Pamiątka | Przedmiot ze startym monogramem | Odzyskaj rzecz konkretnej osoby | Brosza / medalion | Sprawdź ID egzemplarza i stan przy zwrocie. |
| I33 | Katalog sygnatur | Kartki na sznurze z literowymi zakładkami | Rozpoznaj teczkę | Indeks rzeczowy / wskazanie archiwisty | Sygnatura musi prowadzić do obecnego dokumentu. |
| I34 | Pokwitowanie skrytki | Dwie odpowiadające sobie połówki znaku | Dopasuj żeton do depozytu | Jeden numer / para do porównania | Nie akceptuj drugiego egzemplarza o podobnej nazwie. |
| I35 | Znacznik wyceny | Mosiężna blaszka z odbiciem szali | Potwierdź wartość u rzeczoznawcy | Wycena jednostkowa / zbiorcza | Zapisuje oszacowanie, bez automatycznej sprzedaży. |
| I36 | Oznaczenie przejścia | Kamienna strzałka albo starty pas na progu | Przejdź do wskazanej strefy | Zmiana piętra / próg poziomy | Schody wymagają pary D01–D02. D03 i D04 zachowują piętro. |
| I37 | Para miniatur | Dwa podobne odlewy na kawałku sukna | Podmień wskazany egzemplarz | Emblemat / mała rzeźba | Dwa różne ID. Zamiana i zapis etapu następują razem. |
| I38 | Tacka na przesyłkę | Płaski drewniany zasobnik z godłem | Pozostaw przesyłkę klienta | Odbiór pisma / odbiór paczki | Wymaga właściwego odbiorcy i zgodnego ID przesyłki. |
| I39 | Wnęka wypoczynkowa | Wytarta zasłona, widoczny brzeg niszy | Udostępnij punkt przeczekania w planerze | Wnęka kamienna / zasłona z płótna | Wymaga potwierdzonego znacznika kryjówki w danych mapy. Nie wynika z samej dekoracji. |
| I40 | Kaganek | Mosiężna miseczka, krótki knot | Zmień stan miejscowego źródła światła | Ścienny / stołowy | Przekaż stan do symulacji oświetlenia. Bez źródła w danych pozostaje wyłącznie dekoracją. |

### Detale otoczenia

| ID | Nazwa | Wygląd | Funkcja | Odmiany | Warunek |
|---|---|---|---|---|---|
| W01 | Ślady błota | Rozmazana ziemia, brunatna krawędź | Wyróżniają próg | Suche / mokre | Podłoże przy zewnętrznym boku. Nie zmieniaj kosztu ruchu. |
| W02 | Sadza | Nieregularny czarny nalot | Pokazuje zużycie wnętrza | Nad paleniskiem / pod belką | Na ścianie bez tablicy i bez tekstu. |
| W03 | Tkanina | Sprana wełna z postrzępionym brzegiem | Rozróżnia pomieszczenia prywatne | Płachetka / kilim | Na pustym fragmencie ściany. Nie zasłania aktorów. |
| W04 | Rozlany wosk | Matowe plamy z grubszą kroplą | Wyróżnia pisarza albo kaplicę | Czerwony / naturalny | Na blacie lub cokole poza aktywną pieczęcią. |
| W05 | Słoma | Nieliczne złamane źdźbła | Wiąże stajnię z traktem | Luźna / przydeptana | Na gruncie w narożniku. Nie sugeruje przedmiotu do zabrania. |
| W06 | Zacieki | Chłodnoszare żyłki na zaprawie | Podkreślają wilgoć kamienia | Po deszczu / wapienne | Na murze lub cokole. Nie kopiuj konturu drzwi. |
| W07 | Pył | Nierówna cienka warstwa kurzu | Podkreśla wiek składu | Jasny osad / ciemny nalot | Na regale lub pakunku, nigdy na sygnaturze. |
| W08 | Przetarcia | Jaśniejsze włókna lub kamień | Wskazują zużycie mebla | Polerowany brzeg / drobne rysy | Wyłącznie na powierzchni wyposażenia. Nie oznaczają odkrytego faktu. |

### Przypisanie do 48 prefabów

Meble w kolejności NW, NE, SW, SE. Znak + wskazuje drugą instancję. Pole czwarte jest warunkowe. Warianty prefabów zachowują opisane wcześniej role.

| Prefab | Meble | A | B | Pole 4 | Detal |
|---|---|---|---|---|---|
| E01 Sień zajazdu | M01 M13 · · | I01 | I02 | I38 | W01 |
| E02 Brama w murze | M20 M12 · M20 | I03 | I04 | — | W06 |
| E03 Furta ogrodowa | M08 · · M08 | I05 | I06 | — | W01 |
| E04 Przystanek na trakcie | M16 M01 · M12 | I03 | I07 | — | W05 |
| E05 Próg kamienicy | M01 M14 · M01 | I08 | I09 | — | W01 |
| E06 Przystań towarowa | M12 M20 · M19 | I10 | I11 | — | W01 |
| L01 Korytarz prosty | · · M01 M03 | I12 | I13 | I39 | W02 |
| L02 Zakole | · M21 · · | I12 | I10 | — | W06 |
| L03 Rozwidlenie | · M14 M04 · | I13 | I14 | — | W04 |
| L04 Węzeł czterodrożny | · · · · | I15 | I16 | — | W06 |
| L05 Podcienia | M07 · M01 · | I17 | I18 | — | W01 |
| L06 Krużganek | M01 · M06 M01 | I19 | I20 | I39 | W06 |
| L07 Galeria reprezentacyjna | · M06 · M06 | I20 | I21 | — | W03 |
| L08 Przecznica | M20 · M20 · | I03 | I04 | — | W01 |
| S01 Szynk | M15 M02 M15 M15 | I22+I22 | I23 | I40 | W02 |
| S02 Hol petentów | M01 · M14 M01 | I13 | I09 | — | W08 |
| S03 Aula cechowa | M10 M01 M01 M10 | I22+I22 | I24 | — | W03 |
| S04 Nawa | M09 · M09 M09 | I15 | I25 | — | W06 |
| S05 Sala obrad | M14 M14 · M10 | I26+I26 | I26+I26 | — | W04 |
| S06 Sala balowa | · M06 M06 · | I05 | I27 | — | W03 |
| S07 Izba kupiecka | M02 M02 · M23 | I17 | I23 | — | W08 |
| S08 Wielka sala | M10 · M21 M01 | I05 | I27 | I39 | W03 |
| B01 Kuchnia | M24 M04 · M03 | I28 | I18 | I40 | W02 |
| B02 Spiżarnia | M04 M04 M19 M04 | I29 | I29+I29 | — | W07 |
| B03 Stajnia | M05 M05 · M05 | I03 | I07 | — | W05 |
| B04 Pracownia | M24 M18 · M22 | I30 | I30 | I37 | W08 |
| B05 Skład towarów | M19 M04 M19 M05 | I06 | I31 | I38 | W07 |
| B06 Wozownia | M12 · M16 M12 | I03 | I10 | — | W05 |
| B07 Izba pisarza | M03 M04 · M22 | I13 | I24 | — | W04 |
| B08 Alkierz | M17 M01 · M04 | I05 | I32 | I39 | W03 |
| T01 Archiwum | M04 M04 M04 M03 | I33 | I33 | I40 | W07 |
| T02 Gabinet | M14 · M22 M04 | I24 | I24 | I37 | W04 |
| T03 Izba depozytów | M11 M11 M11 · | I34 | I34+I34 | — | W08 |
| T04 Kancelaria | M03 M14 M04 M14 | I02 | I02+I02 | I38 | W04 |
| T05 Komnata prywatna | M17 · M04 M01 | I32 | I21 | I37 | W03 |
| T06 Kaplica boczna | M21 · · M21 | I25 | I19 | I40 | W04 |
| T07 Skarbczyk cechowy | M22 M22 M22 M22 | I31 | I31 | I37 | W07 |
| T08 Izba wagi | M23 · M02 M16 | I35 | I30 | — | W08 |
| P01 Stragan | M07 M16 · · | I17 | I18 | — | W08 |
| P02 Scena i trybuna | M06 M06 M01 M06 | I15 | I27 | — | W08 |
| P03 Ogród | M08 · · M21 | I07 | I25 | — | W01 |
| P04 Dziedziniec | M20 · M12 · | I15 | I03 | — | W01 |
| P05 Namiot podróżny | M14 M04 · · | I11 | I27 | I38 | W07 |
| P06 Plac przeładunkowy | M19 M20 · M12 | I03 | I10 | — | W01 |
| D01 Schody dolne | M06 M06 · · | I36 | I36 | — | W08 |
| D02 Schody górne | M06 M06 · · | I36 | I36 | — | W08 |
| D03 Podest sali | · M20 · M20 | I36 | I36 | — | W08 |
| D04 Próg dziedzińca | · M01 · M12 | I36 | I36 | — | W01 |

### Powiązanie ze zleceniami

| Typ | Przykład użycia | Co zalicza etap |
|---|---|---|
| Kradzież przedmiotu | T05, I32 | Wyniesienie konkretnego egzemplarza |
| Kradzież kieszonkowa | S06, I05 | Zaproszenie identyfikuje gościa. Etap sprawdza przeniesienie właściwego przedmiotu od przypisanego aktora. |
| Kosztowności | B05, I31 | Rzeczywista wartość dozwolonego łupu przy wyjściu |
| Odzyskanie własności | B08, I32 oraz E01, I01 | Zwrot właścicielowi w wymaganym stanie |
| Dokumenty | T01, I33 oraz B07, I24 | Kopia właściwego oryginału |
| Podmiana | B04, I30 i I37 | Zgodność wzoru i zamiana dwóch różnych przedmiotów |
| Podrzucenie | P05, I38 | Przesyłka we wskazanym miejscu |
| Rozpoznanie | L06, I20 | Wymagana liczba różnych faktów rozłożonych na mapie |
| Informacje | S01, dwa I22 i odrębne I23 w S07 | Dwie relacje i dowód rozstrzygający |
| Wydarzenie | P02, I15 | Obecność oraz rozmowa z gospodarzem w oknie wydarzenia |
| Poszukiwanie skarbu | T06, I25 i T03, I34 | Powiązanie wskazówki z właściwym depozytem i jego odnalezienie |
| Transport | E06, I10 i B05, I38 | Przekazanie tego samego pakunku w odpowiednim stanie |
| Dyplomacja | S05, dwa I26 | Dwa podpisy na jednej ugodzie |
| Wielki skok | T08, I30 i T07, I31 | Potwierdzenie autentyczności, następnie komplet rzeczy podczas osobnej wizyty |

### Stan, ekonomia i zgodność z silnikiem

- Zapisuj wersję katalogu, object_id, prefab_instance_id, template_id, variant_id, floor, obrót, pozycję prezentacji i użycia, owner_id, stage_id, powiązania z aktorem, przedmiotem, źródłem faktu i harmonogramem. ID instancji wyprowadź z ID świata, instancji modułu, roli i numeru pozycji. Nazwa i język nie są identyfikatorami.
- Rozdziel wiedzę gracza (nieznany, rozpoznany, potwierdzony, nieaktualny) od stanu świata (dostępny, zarezerwowany, wykonany, opróżniony lub przekazany). Przerwanie przed zatwierdzeniem zwalnia rezerwację. Nie przewijaj zegara ani wykorzystanych zasobów. Po zatwierdzeniu zapisz razem stan, zmianę torby, fakt i postęp etapu. Klucz powtórzenia to umowa, etap, instancja, czynność i numer wykonania. Ponowienie tego samego zdarzenia zwraca poprzedni wynik.
- Przedmiot jest w jednym miejscu naraz. Własność klienta i repliki są wyłączone ze sprzedaży. Cena, masa, stos i modyfikatory pochodzą z katalogu przedmiotów. Pełna torba pozostawia rzecz w świecie. Obiekt otoczenia nie trafia do ekwipunku. Nie przyznawaj XP ani reputacji za samo kliknięcie. Łup i wypłatę rozlicz zgodnie z LL-035 i LL-040.
- LL-017 pozostaje źródłem dostępności, czasu, hałasu i testów istniejących kart. Obiekt udostępnia kontekst działania. Rozmowa korzysta z istniejących reguł NPC, a odczyt wykonany w ramach etapu potwierdza fakt po zakończeniu działania. Proponowane czynności bez odpowiednika wymagają jawnego przypisania do reguły przed włączeniem szablonu. Brak przypisania wyklucza wariant, nie daje darmowej akcji.
- Gracz dostaje opis wyniku bez ujawniania ukrytych zależności. W powtórce pokaż stan z zapisanego zdarzenia. Wczytanie, odwiedzenie pomieszczenia ponownie i odtworzenie raportu nie odnawiają zawartości.
- Oprawa dla 16 px korzysta z matowego metalu, wilgotnego kamienia, wytartego drewna i przygaszonej tkaniny. Obiekt oznacz czytelną sylwetką. Interakcja ma wskaźnik po zaznaczeniu, ukończenie widoczny znak i tekst. Stan zamknięty i opróżniony muszą się różnić także w skali szarości. Nieznana wartość nie dostaje złotej poświaty.

### Odbiór

Sprawdź wszystkie warianty, obroty, maski gniazd i warunkowe czwarte pole. Wymagaj spójności dróg do stanowisk oraz zachowania wolnych gniazd. Odrzuć samotną połówkę pary schodów, brak drugiej osoby do ugody, dwie kopie jednej partii, przedmiot jednocześnie w świecie i torbie, niedostępnego aktora oraz dodatkowy obiekt wypierający etap. Dwa światy różniące się ukrytą zawartością mają ten sam podgląd przed rozpoznaniem. Wczytanie po podpisie jednej strony odtwarza dokładnie jeden podpis.

Atlas jest projektem rozmieszczenia na uproszczonej siatce. Jego pola nie stanowią produkcyjnych sprite’ów ani dowodu pełnej wykonalności czasowej. Katalog JSON przechowuje karty i przypisania. Dane prefabów, logika kart i ekonomia gry pozostają osobne.
