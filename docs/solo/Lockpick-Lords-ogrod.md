# Ogród zielarski • widok kryjówki i mechaniki solo offline v1

Gracz wraca ze skoku. Potrzebuje Nocnicy do mocniejszego naparu, widzi gotowe zioła i wolną grządkę. Może odebrać plon, wybrać zasiew pod przypiętą recepturę albo połączyć zdobyte znaki, by odkryć rzadką odmianę. Cała obsługa ogrodu jest dobrowolna. Po samouczku gra pozostaje otwarta, bez kampanii, PvP, usychania podczas nieobecności i płatnego przyspieszania.

**Podstawa projektu** • [rozbudowa kryjówki](https://github.com/shivetay/ll/issues/34#issuecomment-7693220624), [laboratorium i ogród](https://github.com/shivetay/ll/issues/35#issuecomment-7712878414), [magazyn i warsztat](https://github.com/shivetay/ll/issues/35#issuecomment-7712302192), [miasto](https://github.com/shivetay/ll/issues/34#issuecomment-7693935823), [relacje](https://github.com/shivetay/ll/issues/34#issuecomment-7694288128), LL-007, LL-015, LL-034, LL-035 i LL-055.

**Co pozostaje bez zmian.** Ogród od IV poziomu siedziby, pięć stopni, 2–6 grządek, sześć upraw, dotychczasowe tempo wzrostu, przedziały plonów, próg Rosy pełni, liczniki Botaniki i Księżycowych zbiorów, pogodowy kalendarz świata i Noc Księżyca co 14 dni. Wartości nasion i Botaniki pozostają propozycjami z laboratorium.

**Nowe propozycje do balansu.** Pielęgnacja raz na zasiew, znaki gatunków, magiczne krzyżowanie, sześć odmian, podział cyklu na cztery fazy oraz wpływ pogody. Pogoda i faza pomagają w odkrywaniu odmian. Nie opóźniają podstawowej produkcji mikstur. Wszystkie zasady krzyżowania to fikcyjna mechanika łączenia znaków w grze.

## 1. Układ ekranu i nawigacja

- Wejście z przekroju kryjówki, podsumowania po zleceniu, brakującego składnika w laboratorium, magazynu, nasion w sklepie i kalendarza. Zachowaj źródło, zaznaczoną grządkę, roślinę, żądaną ilość, recepturę i przewinięcie. Po odebraniu wróć do tej samej receptury. Zbiór nie rozpoczyna automatycznie warzenia.
- Poziomo 1280 × 720. Góra pokazuje siedzibę, ogród, godzinę świata i saldo. Pięć zakładek — Grządki, Nasiona, Krzyżowanie, Kalendarz, Szklarnia. Po lewej około 67% szerokości zajmuje ilustracja widoku 3 × 2, po prawej karta zaznaczenia. Pod spodem wynik ostatniej operacji, ostrzeżenie o pojemności lub droga do laboratorium. Na węższych ekranach siatka 2 × 3, dalej karta z powrotem do właściwego pola. Dostępny alternatywny widok listy.
- Nad grządkami bieżąca pogoda, faza i aktywne wydarzenie. Numer grządki pozostaje stały w całym profilu. Pole pokazuje sylwetkę, nazwę, stan, liczbę zleceń lub wynik zbioru. Na karcie widać gatunek bazowy, odmianę, zastosowanie, postęp, stan magazynu, opiekę, każdą premię osobno, liczbę znaków i dokładny rezultat.
- Wąskie ostrołukowe okna, zaparowane szyby, wilgotny kamień, drewniane skrzynie z okuciami, latarnie i dachy miasta w tle. Księżycowy kwiat ma jasne gwiaździste płatki, Nocnica fioletowe kielichy, Srebrnolist stalowe liście. Odmiany mają własny detal i pieczęć. Mgła osiada na szybie, deszcz pozostawia smugi. Po zapisaniu zbioru krótki szelest, ikona materiału przesuwa się do magazynu i pojawia się wpis w zielniku. Nie uruchamiaj animacji nagrody przy samym odczycie.
- Cel dotykowy min. 48 dp, odstępy 8 dp, tekst PL/EN, nazwy zamiast polegania na kolorze. Czytnik mówi np. „Grządka 4. Księżycowy kwiat. Gotowy. Jedna sztuka i dwa znaki. Poznasz recepturę Rosy pełni”. Przy ograniczeniu ruchu pomiń przejścia i pogodowe animacje. Wyłączony dźwięk nie wpływa na odczyt. Przy dużym tekście zapewnij przewijanie karty oraz stałe przyciski potwierdzenia.

## 2. Rozbudowa i szklarnia

Poziom siedziby ogranicza poziom pokoju. Siedziba IV umożliwia budowę I–IV, a V również ukończenie ogrodu księżycowego. Szklarnia jest trzecim etapem ogrodu. Nie wymaga drugiego zakupu ani osobnej działki.

| Stopień | Koszt kroku / suma | Budowa w zleceniach | Grządki | Funkcja i zmiana wyglądu |
|---|---:|---:|---:|---|
| I Doniczki zielarza | 300 / 300 | 0 | 2 | Zioła łąkowe, parapet, gliniane donice i konewka |
| II Mały ogród | 700 / 1000 | 0 | 3 | Srebrnolist i Nocnica, drewniane skrzynie, zielnik znaków |
| III Szklarnia | 1500 / 2500 | 1 | 4 | Księżycowy kwiat, oszklone łuki, stół krzyżowania i pierwsze trzy odmiany |
| IV Ogród alchemika | 3500 / 6000 | 2 | 5 | Kryształowa orchidea, regał okazów i dwie nowe odmiany |
| V Ogród księżycowy | 7000 / 13 000 | 3 | 6 | Kwiat pięciu esencji, luneta, ostatnia odmiana i Księżycowe zbiory |

Przed budową pokaż wymagany poziom domu, saldo po zakupie, zajęte miejsca budowy, czas i funkcje. Siedziba IV ma dwa równoległe miejsca budowy, V trzy. Jedna aktywna rozbudowa ogrodu. Pobierz złoto raz za krok. Stopnie I–II nie zajmują miejsca po zatwierdzeniu. W czasie prac można obsługiwać wszystkie dotychczasowe grządki. Nie zmieniaj ich ID, roślin, opieki, odkryć ani gotowych plonów. Po zakończeniu dodaj wolną grządkę. Przejście III → V kosztuje 10 500 i wymaga pięciu rozegranych zamknięć, pod warunkiem opłacenia kolejnego stopnia po IV. Brak automatycznego zakupu następnego poziomu.

## 3. Nasiona, gatunki i zapasy

| Klucz | Roślina | Ogród | Zlecenia | Plon bazowy | Nasiono / wartość 1 szt. | Przeznaczenie |
|---|---|---|---:|---:|---:|---|
| 183 | Zioła łąkowe | I | 1 | 2–3 | 6 / 6 | Standardowe preparaty, badania i transmutacja |
| herb.silver | Srebrnolist | II | 2 | 2 | 10 / 10 | Klarowna mikstura, +10% czasu bazowego |
| herb.night | Nocnica | II | 2 | 1–2 | 12 / 12 | Skoncentrowana mikstura, +10% względnie do siły |
| herb.moon | Księżycowy kwiat | III | 3 | 1 | 16 / 24 | Pierwszy własny zbiór uczy receptury 219 |
| herb.orchid | Kryształowa orchidea | IV | 4 | 1 | 25 / 40 | Alternatywa dla próbki i opłaty za obserwację zaawansowaną |
| herb.five | Kwiat pięciu esencji | V | 5 | 1 | 40 / 60 | Zamiennik Rosy pełni podczas mistrzowskiego przygotowania |

Wartości w złocie są porównawcze. Nie obiecują wypłaty w skupie. Identyfikatory pięciu nowych surowców rozszerzają katalog 250 pozycji, a Zioła łąkowe zachowują ID 183. Nasiono, plon, znak i wpis w zielniku to cztery osobne typy danych. Nie da się posiać materiału z magazynu, uwarzyć mikstury z nasiona ani zamienić znaku na monety.

- Flora na rynku i Tymon w Zielonej Fiolce zapewniają odnawialny dostęp do zwykłych nasion po spełnieniu wymagań gatunku. Minimum jedna zwykła droga zdobycia każdego dostępnego gatunku poza losową rotacją. Przed zakupem pokaż cenę bazową, ofertę z rabatem i rozgłosem, stan nasion oraz saldo. Święto plonów co 20 dni w godz. 08.00–17.00 proponuje −10% na nasiona w globalnym limicie rabatu 20%. Dzień targowy po pięciu rozegranych kontraktach może rozszerzać ofertę.
- „Ogród marzeń” Flory, „Ostatni kwiat” Matki Piołun i „Ogród nadziei” Siostry Anny pozostają alternatywnymi nagrodami osobistymi. Zwykła dostępność nie wymaga tych zadań. Przedmiot prezentowy „Rzadkie nasiona” za 40 jest inną pozycją niż pojedyncze nasiono do siewu. Powtórzenie nagrody imiennej nie tworzy drugiej paczki.
- Proponowany woreczek na nasiona ma osobne liczniki według gatunku i odmiany. Nie zajmuje grządek ani torby skoku. Plony zajmują miejsce w magazynie dopiero przy odbiorze. Przechowuj rzeczywisty koszt nabycia nasion osobno od wyceny plonu. Raz opłaconych nasion nie odejmuj ponownie przy zbiorze lub warzeniu.
- Sortuj po brakach przypiętej receptury, czasie, rzadkości i nazwie, remisy po kluczu. Wyłącz „Posiej” z widoczną przyczyną, jeśli brakuje nasion, wolnego pola lub progu. Pokaż „Kup u Flory”, „Sprawdź u Tymona” albo „Połącz znaki”. Wróć do tego samego pola po zakupie.

## 4. Siew i pielęgnacja

**Stany pola** — niedostępne → wolne → zasiane → rosnące → gotowe → wolne. Opieka jest cechą zasiewu. Na wolnym polu wybierz dowolny dostępny gatunek, również duplikat innej grządki. Przed zgodą pokaż nazwę, wariant, koszt jednego nasiona, czas do zbioru w zleceniach, spodziewany zakres plonu i potrzeby laboratorium. Akceptacja usuwa jedno nasiono i tworzy unikalny zasiew na poziomie 0. Anulowanie nic nie zmienia. Zajętego pola nie można nadpisać. W v1 nie ma wyrywania upraw ani domyślnego ponownego siewu.

Każde zakończone, faktycznie rozegrane zlecenie daje +1 do wzrostu wszystkim aktywnym uprawom i +1 do trwającej budowy. Sukces oraz rzeczywista porażka liczą się jednakowo. Kontrakt wieloetapowy daje postęp raz na końcu. Porzucenie, wygaśnięcie bez próby, symulacja, samo czekanie i otwarcie raportu nie przesuwają liczników. Nowy siew po powrocie nie korzysta ze skoku już rozliczonego. Postęp kończy się na wymaganym progu. Gotowy plon czeka dowolnie długo, bez usychania i naliczania kolejnych cykli.

| Decyzja | Skutek |
|---|---|
| Zostaw uprawę | Normalny termin, pełny zakres plonu i co najmniej jeden znak |
| Pielęgnuj | Jedna bezpłatna akcja na zasiew przed dojrzeniem. Dwa znaki i górna wartość bazowego zakresu u ziół oraz Nocnicy |
| Obejrzyj prognozę | Sprawdź szansę na dodatkowy znak bez wykonywania pielęgnacji |
| Posiej ponownie | Po odbiorze otwórz wybór z poprzednim gatunkiem. Pobierz kolejne nasiono dopiero po nowej akceptacji |

Akcje ogrodu nie kosztują czasu świata ani zmęczenia. Pielęgnacja ma krótki efekt wizualny zależny od pogody, np. regulacja okiennicy we mgle lub ustawienie osłony w chłodzie. Nie ma utraty zdrowia roślin ani obowiązkowego harmonogramu wizyt. Przy jednym zleceniu do dojrzenia zadbaj o pole przed wyjściem. Jeśli odmiana już gwarantuje dwa znaki i gatunek ma stały plon, pokaż „Pełna premia” zamiast sugerować dalszy zysk.

## 5. Zbiory i współpraca z laboratorium

1. Przy osiągnięciu dojrzałości zapisz podstawę plonu. Dla 2–3 i 1–2 po 50% na każdy wynik, o ile opieka nie wymusza górnego. Użyj osobnego strumienia LL-007 z ID siewu i wersją danych. W tym samym momencie zapisz warunki i znaki. Nie przeliczaj ich o świcie ani po wczytaniu.
2. Przy odbiorze dolicz premie liczone na gatunek. Badanie „Podstawy botaniki” za 400 daje +1 co trzeci własny zbiór od badania. Ogród V daje +1 co piąty od ukończenia V. Oba liczniki zaczynają się od zera przy odblokowaniu. Licz odbiory grządek, a nie sztuki, wspólnie dla wszystkich pól i odmian danego gatunku. Premie mogą się spotkać, przy jednoczesnym starcie na 15. odbiorze. Jeśli przywilej został odblokowany po dojrzeniu, dopuszczamy jego użycie od pierwszego skutecznego odbioru po odblokowaniu.
3. Potwierdzenie podaje podstawę, obie premie, znaki, łączną ilość, miejsce i spodziewane odkrycie. Przy braku miejsca zachowaj plon i stan liczników. „Zbierz wszystko” przetwarza pola w kolejności rosnących numerów, symuluje liczniki i scalanie stosów, a potem pokazuje wynik każdej pozycji. Jeśli całość się nie mieści, nie wykonuj częściowego odbioru bez zgody. Zaproponuj ręczne odebranie wskazanych grządek.
4. Przykład dwóch pól Ziół łąkowych z podstawą 2 każde. Botanika ma 2/3, a Księżycowe zbiory 4/5. Pierwsze pole daje 4, drugie 2. W magazynie przybywa 6, oba liczniki wskazują 1. W dwóch niezależnych kartach podgląd może wskazywać tę samą premię. Po pierwszym odbiorze odśwież drugi kosztorys przed zatwierdzeniem.
5. Pierwszy własny odbiór Księżycowego kwiatu, również jego odmiany, zapisuje plan Rosy pełni 219 dokładnie raz. Sam siew, kupno, transmutacja ani przekazanie składnika nie odblokowują go. Pierwszy zbiór nie daje od razu piątej premii. Nie zmieniaj źródła 220, które pozostaje próbą Alchemii.
6. Zaktualizuj magazyn i braki przypiętej receptury. Trzy Napary Cichego Kroku wymagają 3 szkła, 9 ziół i 6 pyłów przed rabatami. Przy siedmiu ziołach i dojrzałym polu z plonem 2 pokaż „Po odbiorze wystarczy”. Dopiero po odbiorze zmień możliwość warzenia. Dostępne plony i przyszłe zbiory pokazuj oddzielnie.

## 6. Krzyżowanie i rzadkie odmiany

W szklarni III otwiera się stół z dwoma miejscami na magiczne znaki. Mechanika wykorzystuje wyłącznie symbole otrzymane przy odbiorze. Nie pobiera eliksirów, plonów ani obsianych roślin. Zielnik pokazuje oba wymagane symbole, liczby w zapasie, wygląd wyniku, bazowy plon, czas, próg i brakujący warunek. Gracz wybiera docelową odmianę lub dwa znaki. Kolejność pary nie ma znaczenia. Nieznana para pokazuje „Brak wpisu w zielniku” bez utraty zasobów.

**Zasada znaków.** Każdy skuteczny odbiór daje jeden znak gatunku. Gdy zasiew był pielęgnowany, pasuje pogoda lub faza w chwili dojrzenia albo zasiano odmianę, wynik to dwa znaki łącznie. Nie kumuluj tych warunków. Znaki są osobistą walutą zielnika. Nie zajmują magazynu, nie mają ceny, nie wypadają z transmutacji. Zapisuj je od pierwszego zbioru w ogrodzie I. Widok zielnika od II, łączenie od III.

| Próg | Para, po jednym znaku | Odmiana i wygląd | Materiał po zbiorze | Wzrost |
|---|---|---|---|---:|
| III | Zioła łąkowe + Srebrnolist | Miedziana koniczyna • miedziane obrzeża | Zioła łąkowe | 1 |
| III | Srebrnolist + Księżycowy kwiat | Szron na srebrze • białe żyłki | Srebrnolist | 2 |
| III | Nocnica + Księżycowy kwiat | Fioletowy zmierzch • ciemna obwódka płatków | Nocnica | 2 |
| IV | Księżycowy kwiat + Kryształowa orchidea | Lunaria • świetlisty środek kielicha | Księżycowy kwiat | 3 |
| IV | Kryształowa orchidea + Nocnica | Szklana korona • granatowe kryształy | Kryształowa orchidea | 4 |
| V | Kwiat pięciu esencji + Kryształowa orchidea | Gwiazda alchemika • pięć złoconych ramion | Kwiat pięciu esencji | 5 |

Zatwierdzenie zużywa po jednym znaku z dwóch różnych zbiorów gatunkowych. Daje jedno nasiono wskazanej odmiany bez losowej porażki, opłaty lub zegara. Pierwsze odkrycie odblokowuje ilustrację i wpis 1/6…6/6. Powtórzenie wymaga kolejnej pary i daje wyłącznie nasiono. Po skompletowaniu sześciu proponujemy jednorazową dekorację „Zielnik pod szkłem”, bez wpływu na ekonomię. Nasiona odmian są przypisane do profilu. Nie sprzedawaj ich ani nie rozkładaj na znaki.

Odmiana zastępuje zwykły zasiew na jednej grządce, zużywa własne nasiono i daje plon gatunku bazowego z gwarancją dwóch znaków tego gatunku. Nie zwraca obu znaków rodzicielskich i nie wytwarza następnego nasiona. W magazynie plon ma zwykłe ID, a pochodzenie pozostaje w historii. Nie mnoży siły mikstur ani podstawowego plonu i nie tworzy dodatkowej receptury. Zasiew rzadkiej odmiany to alternatywa dla powtarzania pielęgnacji i cel kolekcjonerski. W v1 nie ma nieskończonego łańcucha kolejnych generacji odmian.

## 7. Pogoda i fazy Księżyca

Pogoda pochodzi z bieżącego dnia miasta, wspólnego z LL-007 i harmonogramem NPC. Nie losuj osobnej pogody przy wejściu do szklarni. Jeśli miasto używa innej nazwy, mapuj ją przez tabelę danych. Nierozpoznana pogoda jest neutralna. W kalendarzu pokazuj siedem dni, fazę, spodziewaną pogodę, pasujące gatunki, Noc Księżyca i Święto plonów. Gdy prognoza nie jest potwierdzona, oznacz niepewność. Nie wyznaczaj daty zbioru na podstawie samego upływu dni.

| Pogoda | Gatunki z dodatkowym znakiem | Wskazówka wizualna |
|---|---|---|
| Deszcz | Zioła łąkowe, Srebrnolist | Smugi na szybach |
| Przejaśnienia | Zioła łąkowe, Kryształowa orchidea | Światło na liściach |
| Mgła | Nocnica, Księżycowy kwiat | Zaparowane szyby |
| Chłód | Srebrnolist, Kwiat pięciu esencji | Szron na futrynie |

| Dni cyklu | Faza w świecie gry | Gatunki z dodatkowym znakiem |
|---|---|---|
| 1–4 | Ubywający Księżyc | Srebrnolist, Kryształowa orchidea |
| 5–7 | Nów | Zioła łąkowe, Nocnica |
| 8–12 | Przybywający Księżyc | Zioła łąkowe, Księżycowy kwiat |
| 13–14 | Pełnia | Księżycowy kwiat, Kwiat pięciu esencji |

Numer w cyklu = 1 + reszta z dzielenia (dzień świata − 1) przez 14. Dzień świata zmienia się o 05.00. Noc Księżyca występuje w dniu 14, 28, 42 itd. od 21.00 do 05.00. Dzień 13 ma pełnię bez wydarzenia. Północ nie kończy nocy. Nie dodawaj trzeciego znaku za jednoczesną pełnię, mgłę i wydarzenie. Zegar systemowy oraz zmiana strefy telefonu nie wpływają na ten cykl.

**Kolejność rozliczeń.** Najpierw ustal końcową godzinę kontraktu i należny dzień miasta, potem zastosuj zmianę pogody i fazy, zamknij kontrakt raz, przesuń wzrost oraz budowę, utrwal wynik dojrzałych pól i udostępnij nowe stanowisko. O wyniku decyduje czas rozliczenia świata, nie czas otwarcia raportu. Przy końcu o 04.59 użyj warunków starego dnia, przy 05.00 nowego. Jeśli uprawa dojrzała podczas pełni, odbiór po zmianie fazy zachowuje przyznane znaki. Czekanie na pełnię bez rozegrania zlecenia niczego nie przyznaje.

## 8. Ekonomia i tempo

- Przy losowaniu 50/50 zwykłe zioła dają średnio 2,5 sztuki o wartości porównawczej 15 przy koszcie nasiona 6. Zadbane dają 3 warte 18. Dla Nocnicy odpowiednio średnio 1,5 warte 18 i 2 warte 24 przy koszcie 12. To wartość użycia w recepturach. Nie dodawaj tych kwot do salda.
- Porównanie sześciu grządek ziół na V bez badań przy pięciu rozegranych zleceniach i natychmiastowym ponownym siewie daje 30 zasiewów za 180, średnio 75 zwykłych sztuk oraz 6 dodatkowych z licznika V. Przy pełnej opiece wynik to 90 + 6. Przy Botanice od początku dolicz 10. Ceny zbycia sprawdzaj wspólnie z LL-035. Zwykła sztuka ziół przy bazie 6 daje w skupie bazowym 2. Przyglądać się nadwyżce przy masowych zbiorach oraz rabatach.
- Propozycja zapobiegająca stałemu dochodowi z samego odsprzedawania upraw — dla każdego zebranego zasiewu ogranicz łączną wypłatę do mniejszej z kwot standardowego skupu i faktycznej ceny zużytego nasiona. Partie połączone w magazynie zachowują własny limit i wypłacone kwoty. Przy częściowej sprzedaży ogranicz każdą transakcję do kosztu przypisanego wyłącznie do sprzedawanych sztuk według reguły poniżej. Dla darmowych nasion pokazuj „Do użytku własnego” i nie wykonuj sprzedaży za zero. Ograniczenie dotyczy tylko zbywania plonów ogrodowych. Nie przypisuj roślinom z innych źródeł tego samego limitu.
- Przy wytwarzaniu rozdziel rzeczywisty koszt nasiona między uzyskane sztuki bez ponownego pobrania. Dla kosztu C i plonu N koszt sztuk 1…k = podłoga(C × k / N). Przydzielaj koszty kolejnym zużytym lub zbytym sztukom raz po identyfikatorze partii. Nie wykorzystuj ponownie kosztu przypisanego do sprzedaży jako kosztu wyrobu. Testuj ścieżki uprawa → warzenie → skup oraz transmutacja → zapasy. Ogród nie daje bezpośrednio XP, reputacji, obrotu zleceń ani postępu następnej budowy.

## 9. Dane i zapis offline

Siedziba przechowuje poziom, aktywną budowę, koszt i pozostałe zamknięcia. Pole ma stały numer, ID zasiewu, gatunek, ewentualną odmianę, wersję definicji, koszt nasiona, moment siewu, wymagane i wykonane kroki, opiekę oraz utrwalony stan dojrzałości z podstawą plonu i znakami. Profil ma osobne liczniki odblokowanych premii dla każdego gatunku, nasiona, znaki, odkrycia, znane plany, odebrane nagrody oraz wykaz rozliczonych kontraktów.

Każda operacja ma ID i rewizję danych. Przy potwierdzeniu sprawdź pole, zasoby, uprawnienia, saldo i pojemność. W przypadku zmiany pokaż nową wycenę i wymagaj ponownej zgody. W jednym lokalnym zapisie utrwal pobranie oraz wynik, nowe liczniki, plan 219 i paragon. Dopiero potem animacja. Ponowienie tego samego ID zwraca poprzedni paragon. Awaria przed zapisem pozostawia cały stan sprzed operacji, po zapisie odtwarza cały wynik. Nie wykonuj ponownie wzrostu przy otwieraniu raportu.

Przy migracji z laboratorium przypisz istniejące uprawy do stałych ID i przenieś rośliny, ich postęp, gotowe wyniki i historię bez ponownego siewu. Jeśli wiarygodna historia potwierdza własny odbiór Księżycowego kwiatu, uzupełnij 219 raz. Sam materiał w magazynie nie jest dowodem. Nieznane odmiany zachowaj z diagnozą do odzyskania. Nie usuwaj upraw po zmianie katalogu.

## 10. Kryteria odbioru gry

| Test | Wynik |
|---|---|
| OG01 | Progi 2–6 pól, poprawna blokada siedziby i 13 000 za pięć stopni. Brak podwójnego pobrania. |
| OG02 | III → IV trwa dwa zamknięcia, IV → V trzy. Poprzednie pola działają w czasie prac. |
| OG03 | Zajęte pole nie przyjmuje drugiego nasiona. Anulowanie i podwójny dotyk nie zmieniają ilości. |
| OG04 | Rzeczywista porażka daje jeden krok. Próba, porzucenie, odczyt raportu i sam świt nie dają kroku. Wieloetapowe zamknięcie liczy się raz. |
| OG05 | Pielęgnacja raz na zasiew. Bez pielęgnacji plony nie giną. Sprawdź najniższy i najwyższy wynik ziół i Nocnicy. |
| OG06 | Pełny magazyn zachowuje podstawę plonu, znaki i liczniki. Zbiór grupowy nie przydziela tej samej premii dwukrotnie. |
| OG07 | Pierwszy własny kwiat daje 219 raz. Zakup i transmutacja nie. Próba 220 pozostaje osobna. |
| OG08 | Wszystkie sześć par działa w dowolnej kolejności. Błędna para niczego nie pobiera. Wynik zużywa dwa znaki i daje jedno nasiono. |
| OG09 | Odmiana liczy się do gatunku bazowego. Opieka, pogoda i pełnia łącznie dają maksymalnie dwa znaki. |
| OG10 | Granice 04.59/05.00 i 20.59/21.00, dni 13/14/15 i 28. Odbiór po świcie nie zmienia wyniku dojrzałości. |
| OG11 | Sprawdź 3., 5. i 15. odbiór oraz osobne daty badania i budowy V. Przetestuj podział i scalanie partii przy skupie. |
| OG12 | Przerwanie zapisu przy zakupie, siewie, zbiorze, łączeniu znaków i budowie nie duplikuje efektów. |
| OG13 | Powrót do właściwej receptury, PL/EN na telefonie, czytnik, duży tekst, obsługa bez animacji i bez rozpoznawania koloru. |

**Zakres makiety.** Lokalny HTML przedstawia przykładową noc w ogrodzie V oraz scenariusz budowy III → IV. „Dzień +1” zmienia kalendarz, „Rozlicz zlecenie” symuluje zamknięcie. Próba zachowuje stałe przykładowe wyniki i pogodę, bazowe ceny oraz ograniczone saldo. Pielęgnacja ma jedno działanie. Dla odmian zastosowano wspólną iskrzącą pieczęć. Makieta demonstruje pojedyncze zbiory. Pomija pełny zapis profilu, globalny handel, pojemność magazynu, zbiór zbiorczy, badania botaniki i integrację ze sceną Godot. Zmiana scenariusza albo odświeżenie resetuje dane. OG01–13 to kryteria przyszłej implementacji.
