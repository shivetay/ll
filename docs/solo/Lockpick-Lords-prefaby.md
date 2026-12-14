## Katalog 48 prefabów do zleceń solo

Rodziny obejmują 6 wejść, 8 łączników, 8 sal, 8 zapleczy, 8 stref zadaniowych, 6 modułów pleneru oraz 4 progi i zmiany poziomu. Każdy moduł ma dwa warianty funkcjonalne. Łącznie 96 wariantów. Ustalony próg odbioru LL-055 pozostaje na poziomie minimum 40 gotowych prefabów. Poniżej znajduje się projekt całej puli. Nie wliczaj samych zmian koloru, obrotów ani stanów otwarcia do liczby modułów.

### Jak czytać kartę

Przykład E01 ma gniazda II-X. W orientacji bazowej północ i wschód mają przejście wewnętrzne, południe jest zamknięte, zachód wychodzi poza mapę. Minimum 2 obejmuje X oraz przynajmniej jedno połączenie z resztą świata. Wzór HB.. oznacza poziomy mebel w rogu północno-zachodnim i duży obiekt w północno-wschodnim. Dolne narożniki są wolne. Wariant A obsługuje rozmowę, B interakcję z księgą.

### Geometria robocza

- Kafel ma 16 × 16 px. Proponowany moduł testowy ma 12 × 12 kafli, czyli 192 × 192 px. Większą przestrzeń buduj przez połączenie kilku instancji ze wspólnym zone_id. Moduł i strefa nie muszą odpowiadać sobie jeden do jednego.
- Początek (0,0) leży w lewym górnym rogu. X współrzędnej rośnie w prawo, Y w dół. Indeksy 0–11. Obwód to pola ściany, granicy terenu albo otwartego gniazda. Wnętrze testowe zajmuje pola 1–10 na obu osiach. Zostaw centralne pasy 4–7 wolne dla ruchu. Produkcyjny obrys może być węższy po ponownym teście dostępności i zgodności z grafem.
- Kod gniazd zawsze czytaj od północy zgodnie z ruchem wskazówek zegara N, E, S, W. I oznacza wnętrze o szerokości 2 kafli, A szerokie wnętrze 4, P ścieżkę zewnętrzną 2, R szeroką drogę 4, X punkt startu i powrotu gracza na granicy świata 2. Znak minus oznacza pełną krawędź. X nie jest przejazdem wozu. Dla taboru R leży po stronie mapy i tam zaczyna się ruch taboru.
- Wąskie gniazdo zajmuje pola 5–6, szerokie 4–7 na odpowiedniej krawędzi. Wymagaj zgodnej osi, przeciwnego kierunku, tego samego piętra, typu i szerokości. I łączy się z I, A z A, P z P, R z R. X nie ma sąsiada. Zmiana nawierzchni w ramach typu jest dopuszczalna z listwą lub krawężnikiem przejściowym. Kafel zachowuje własną powierzchnię w symulacji.
- Łączniki między typami to między innymi D03 dla A/I, D04 dla P/I i L08 dla R/P. Przejście piesze w module mieszanym nie oznacza ciągłości drogi dla wozu. Nie wolno skracać szerokiego gniazda przez częściowe zasłonięcie.
- Dozwolone obroty wynoszą 0°, 90°, 180° i 270°. Jeden obrót przenosi (x,y) na (11−y,x). Obracaj też obiekty, punkty interakcji, kierunki i kolizje. Odniesienia do stron świata na kartach dotyczą pozycji bazowej. Odbicia wyłączone w wersji pierwszej. Napisy i oznaczenia interfejsu pozostają czytelne.
- Minimum oznacza dolną granicę liczby czynnych gniazd poziomych. Warunki konkretnego wariantu mają pierwszeństwo, mogą wymagać większej liczby. Każda instancja E zachowuje X. Żadna para E nie łączy się bezpośrednio. D01 i D02 mają dodatkowo obowiązkowe połączenie pionowe poza minimum. W wersji jednopoziomowej pomiń oba.
- Gniazda pominięte w wybranym układzie zamknij na obu stronach połączenia. W pomieszczeniu użyj ściany, na zewnątrz granicy zgodnej z terenem. Brak przejścia musi wynikać z grafiki i kolizji. Przejście ukryte pozostaje w pełnym grafie. Widok klienta nie może go ujawnić.

### Meble i interakcje

Kod wyposażenia podaje kolejno narożniki NW, NE, SW, SE. W każdym licz od najbliższego wewnętrznego narożnika (1 lub 10 na każdej osi) do środka. H to belka lub mebel 3 × 1, V rząd 1 × 3, B bryła 2 × 2, C pojedynczy obiekt przesunięty o jedno pole w obu osiach w stronę środka, kropka oznacza brak stałej przeszkody. To uproszczone obrysy kolizji. Szczegóły widoczne na ścianach i posadzce pozostają dekoracją.

Rezerwuj cztery pola obsługi (3,3), (8,3), (3,8), (8,8). Pierwsze obsługuje główną interakcję wariantu A, drugie wariantu B, trzecie dodatkowego rozmówcę lub drugi przedmiot, czwarte zdanie przedmiotu albo cel opcjonalny. W D01 i D02 pierwsze pole jest punktem schodów dla obu wariantów. Dla schodów wymagaj tej samej pozycji modułu w rzucie, obrotu i wariantu na kolejnych piętrach. Pole jest miejscem użycia, nie stałą przeszkodą. Pozostaw dostępny sąsiedni kafel dla postaci. Wymagaj odrębnych ID obiektów na wspólnym polu obsługi w różnych stanach.

Stan A albo B wybierz przed wiązaniem celu. Warianty nie zmieniają się samoczynnie po akceptacji. Zmiana stanu wynikająca z czasu musi mieć zapisany harmonogram i ponownie zweryfikowane skutki dla celu. Każda karta określa lokalną możliwość. Wystawienie zlecenia wymaga zgodności typu, rangi, terminu, dostępnego wyposażenia i wiedzy.


## Wejścia i obrzeża

### E01 · Sień zajazdu

**II-X** · min. 2 · układ `HB..`

Dębowe deski, ława pod kołkami, rząd mokrych płaszczy. Przyjęcie gościa i punkt powrotu do miasta.

- **A** — Gospodarz przy ławie przyjmuje depozyt.
- **B** — Pusta ława z księgą zastępuje rozmowę wpisem.
- **Łączenie** — W orientacji bazowej od zachodu granica świata, dalej szynk lub korytarz. Zostaw miejsce na pojawienie się gościa.

### E02 · Brama w murze

**PPRX** · min. 2 · układ `CV.C`

Nasiąknięte wodą ciosy, odboje i koleiny pod łukiem. Wprowadza na dziedziniec i rozdziela ruch przyjezdnych.

- **A** — Wjazd wozów wymaga szerokiej drogi.
- **B** — Ruch pieszy korzysta z bocznej ścieżki.
- **Łączenie** — Szeroki wjazd prowadź na plac. Wersja piesza potrzebuje P.

### E03 · Furta ogrodowa

**PP-X** · min. 2 · układ `V..V`

Splecione gałęzie, skrzypiące deski, połamana donica. Odkrywane wejście do ogrodu lub zaułka.

- **A** — Zaproszenie ogrodnika dodaje punkt spotkania.
- **B** — Ślad herbowy daje fakt o właścicielu ogrodu.
- **Łączenie** — Wybierz przynajmniej jedno P. Przy wariancie ukrytym dodaj osobne źródło wiedzy.

### E04 · Przystanek na trakcie

**PPRX** · min. 2 · układ `BH.V`

Wytarte koleiny, słup z nacięciami i zadaszona ława. Początek lub koniec transportu na szlaku.

- **A** — Postój taboru rezerwuje szerokie połączenie.
- **B** — Samotny posłaniec czeka przy ścieżce.
- **Łączenie** — Tabor wymaga R i innego ID miejsca docelowego. Posłaniec wymaga P.

### E05 · Próg kamienicy

**II-X** · min. 2 · układ `HB.H`

Stłuczona posadzka, poczerniała tabliczka, mosiężny dzwonek. Wprowadza do domu, urzędu lub kantoru.

- **A** — Petent pobiera numer i spotyka pisarza.
- **B** — Prywatna wizyta zaczyna się od potwierdzenia nazwiska.
- **Łączenie** — Połącz z funkcjonalnym wnętrzem. Wyklucz depozyt, komnatę i skarbczyk.

### E06 · Przystań towarowa

**PPRX** · min. 2 · układ `HC.C`

Ciemne pale, liny z konopi i smugi soli na pomoście. Obsługuje odbiór dostawy i powrót z nabrzeża.

- **A** — Łódź dostarcza pakunek w wyznaczonym oknie.
- **B** — Tragarz wystawia dokument przy pomoście.
- **Łączenie** — Przynajmniej jedna droga lądowa. Nie umieszczaj pola startowego na wodzie.

## Łączniki

### L01 · Korytarz prosty

**-I-I** · min. 2 · układ `..HH`

Niskie belki, kurz przy listwach, pas startego drewna. Łączy dwa odległe wnętrza na jednej osi.

- **A** — Wnęka skrywa oznaczenie sali docelowej.
- **B** — Stół woźnego pozwala potwierdzić obecność gościa.
- **Łączenie** — Oba końce czynne. Nie zamykaj jednego końca dekoracją.

### L02 · Zakole

**II--** · min. 2 · układ `.C..`

Pęknięty narożnik muru i zaokrąglony kamień u podstawy. Zmienia kierunek ciągu wewnętrznego o ćwierć obrotu.

- **A** — Tabliczka wskazuje właściwe skrzydło.
- **B** — Półka mieści odbieraną przesyłkę.
- **Łączenie** — Połącz oba sąsiednie boki. Nie dopuszczaj ruchu po przekątnej narożnika.

### L03 · Rozwidlenie

**II-I** · min. 3 · układ `.BV.`

Trzy łuki z różnymi znakami kamieniarskimi, wyszczerbiony cokół. Rozdziela główną drogę i odnogę zadaniową.

- **A** — Pisarz kieruje do jednego z biur.
- **B** — Plan na pulpicie potwierdza nazwę bocznej strefy.
- **Łączenie** — Wszystkie trzy ramiona czynne. Odnoga musi mieć funkcję lub wracać do pętli.

### L04 · Węzeł czterodrożny

**IIII** · min. 4 · układ `....`

Cztery belkowane przejścia, starty krąg na środku posadzki. Spina kilka skrzydeł bez dokładania kolejnej sali.

- **A** — Kamień cechowy jest punktem zbiórki.
- **B** — Herold odczytuje ogłoszenie o wyznaczonej godzinie.
- **Łączenie** — Wymaga czterech sąsiadów. Nie może przylegać do drugiego L04.

### L05 · Podcienia

**PPPP** · min. 2 · układ `V.V.`

Okopcone arkady, wilgotne płyty, haki po szyldach. Prowadzi pieszych pod zadaszeniem między ulicą i placem.

- **A** — Kupiec zajmuje boczne stoisko.
- **B** — Po zamknięciu stoiska zostaje tablica zamówień.
- **Łączenie** — Zachowaj dwa różne wyjścia P. Do wnętrza tylko przez próg.

### L06 · Krużganek

**IPII** · min. 2 · układ `H.VH`

Rytm kolumn i ciemne smugi wilgoci na wapiennej ścianie. Tworzy wewnętrzny obieg przy dziedzińcu.

- **A** — Kronikarz potwierdza pochodzenie księgi.
- **B** — Odsłonięty dziedziniec daje obserwację wydarzenia.
- **Łączenie** — Minimum jedno I. Wersja otwarta wymaga P do placu lub ogrodu.

### L07 · Galeria reprezentacyjna

**IAIA** · min. 2 · układ `.H.H`

Spękane portrety, obdarty chodnik i rzeźbiony gzyms. Rozprowadza ruch z dużej sali do prywatnych pomieszczeń.

- **A** — Pochód gości przechodzi między dwiema salami.
- **B** — Boczna wystawa pozwala porównać portret z miniaturą.
- **Łączenie** — Pochód wymaga dwóch A. Wystawa wymaga A i I.

### L08 · Przecznica

**PRPR** · min. 2 · układ `C.C.`

Koleiny, rynsztok z polnych kamieni i poszarpane płachty. Łączy szlak z pieszą częścią osady.

- **A** — Przejazd taboru zachowuje oś drogi.
- **B** — Dzień handlowy prowadzi do bocznego straganu.
- **Łączenie** — Przejazd wymaga obu R. Handel wymaga R i P.

## Sale wspólne

### S01 · Szynk

**IIII** · min. 2 · układ `BHBB`

Zadymiony strop, wyszczerbione kufle i ławy o nierównych nogach. Skupia klientów tawerny i umożliwia sprawdzanie relacji.

- **A** — Wieczór cechu sprowadza dwóch świadków.
- **B** — Po zamknięciu rachunek pozostaje przy ladzie.
- **Łączenie** — Zostaw dwa dojścia. Zapewnij sąsiedztwo kuchni lub sieni.

### S02 · Hol petentów

**IIII** · min. 2 · układ `H.BH`

Zmatowiała posadzka, ławy, deska z woskowymi numerami. Porządkuje kolejność spotkań w urzędzie lub kantorze.

- **A** — Dyżur pisarza umożliwia potwierdzenie dokumentu.
- **B** — Wywieszony wykaz zastępuje dyżur źródłem faktu.
- **Łączenie** — Przynajmniej jeden próg, korytarz lub gabinet. Kolejka poza środkiem.

### S03 · Aula cechowa

**IAII** · min. 2 · układ `HVVH`

Długie stoły, sczerniały emblemat i grube knoty świec. Mieści zebranie cechu, wybór rozmówcy i wymianę dokumentów.

- **A** — Zjazd mistrzów rezerwuje dwie osoby do rozmowy.
- **B** — Po zebraniu dostępny jest protokół na stole.
- **Łączenie** — Dwa przejścia, co najmniej jedno I. Szeroki bok może prowadzić do galerii.

### S04 · Nawa

**IAIA** · min. 2 · układ `V.VV`

Surowe łuki, wyślizgany kamień, ławki i ślady wosku. Organizuje wspólne wydarzenie i dostęp do bocznych izb.

- **A** — Nabożeństwo gromadzi uczestników w określonym czasie.
- **B** — Pusta nawa udostępnia napis fundacyjny.
- **Łączenie** — Co najmniej jeden bok I do krużganka lub kaplicy. Wersja uroczysta wymaga A.

### S05 · Sala obrad

**IIII** · min. 2 · układ `BB.H`

Porysowany stół pod ścianą, pieczęcie i ciężkie krzesła. Zapewnia dwa miejsca dla stron ugody.

- **A** — Jawna sesja pozwala zebrać podpisy jednocześnie.
- **B** — Przerwa rozdziela strony na dwa terminy.
- **Łączenie** — Połącz z kancelarią, holem albo łącznikiem. Nie zajmuj pól spotkań dekoracją.

### S06 · Sala balowa

**IAIA** · min. 2 · układ `.VV.`

Resztki złocenia, odbarwiony parkiet i ciężkie zasłony. Wydarzenie z gospodarzem, gośćmi i muzykami.

- **A** — Bal wymaga szerokiego wejścia dla gości.
- **B** — Próba muzyków udostępnia listę obecności.
- **Łączenie** — Bal wymaga A do galerii lub drugiej sali. Próba wymaga dwóch dostępnych boków.

### S07 · Izba kupiecka

**IIII** · min. 2 · układ `HH.C`

Długa lada z ciemnego dębu, odważniki i pęki sznurków. Rozdziela obsługę klientów od wydawania towarów.

- **A** — Odbiór zamówienia u sprzedawcy.
- **B** — Weryfikacja rachunku na końcu lady.
- **Łączenie** — Zapewnij dostęp do zaplecza lub gabinetu. Nie licz dwóch stron lady jako przejścia.

### S08 · Wielka sala

**IAII** · min. 2 · układ `H.CV`

Dym nad paleniskiem, ciemne tarcze herbowe i zużyte kilimy. Główny punkt zbiórki dworu albo zamku.

- **A** — Audiencja wymaga obecności gospodarza.
- **B** — Po uczcie pozostaje lista zaproszonych.
- **Łączenie** — Co najmniej dwa wyjścia, jedno do łącznika, sali albo zaplecza. Nie łącz wprost z granicą świata.

## Zaplecza

### B01 · Kuchnia

**IIII** · min. 1 · układ `CV.H`

Osmalony komin, gliniane dzbany i oszczerbiony blat. Przygotowanie dostawy lub spotkanie z kucharzem.

- **A** — Wydawanie posiłku uruchamia odbiór tacy.
- **B** — Po pracy na blacie zostaje spis zamówień.
- **Łączenie** — Połącz z salą, spiżarnią lub przejściem. Pole wydawania musi być wolne.

### B02 · Spiżarnia

**II--** · min. 1 · układ `VVCV`

Wysokie półki, worki gruboziarnistej soli i beczułki. Przechowuje oznaczone zapasy, rozróżnia ich partie.

- **A** — Jedna dostawa wymaga odczytania etykiety.
- **B** — Dwie partie wymagają porównania dat.
- **Łączenie** — Dopuszczalny koniec odnogi. Zapewnij sąsiedztwo kuchni, składu lub łącznika.

### B03 · Stajnia

**PIPR** · min. 2 · układ `VH.H`

Wilgotna słoma, ciemne przegrody i wyszczerbione żłoby. Postój woźnicy lub potwierdzenie podróży.

- **A** — Zmiana zaprzęgu wymaga dojazdu.
- **B** — Chłopiec stajenny przekazuje wiadomość przy wybiegu.
- **Łączenie** — Dojazd wymaga R. Wersja piesza wymaga P. Nie wystawiaj NPC na torze przejazdu.

### B04 · Pracownia

**IIII** · min. 2 · układ `CB.C`

Pobrużdżony stół, resztki wosku i metalowe formy. Identyfikacja dzieła rzemieślnika lub właściwej repliki.

- **A** — Mistrz porównuje przedmiot ze wzorem.
- **B** — Próbnik materiału pozwala potwierdzić serię.
- **Łączenie** — Zachowaj sąsiedztwo składu, izby kupieckiej lub drugiej pracowni.

### B05 · Skład towarów

**IIII** · min. 1 · układ `CVCV`

Sterty skrzynek z markami cechów, ciemne deski i pył. Grupuje rzeczy do wyceny lub odbioru.

- **A** — Partia cechowa ma jedną wspólną markę.
- **B** — Partia mieszana wymaga zsumowania wartości różnych rzeczy.
- **Łączenie** — Przy transporcie wymagaj drugiego przejścia lub miejsca zawrócenia. Nie stawiaj ładunku w gnieździe.

### B06 · Wozownia

**PRPR** · min. 2 · układ `V.BV`

Koła pod ścianą, czarne smugi smaru i łaty na dachu. Zmiana środka dostawy między traktem a placem.

- **A** — Przejezdna wozownia obsługuje tabor.
- **B** — Rozładunek kończy się odbiorem pieszym.
- **Łączenie** — Przejazd wymaga R po obu stronach. Rozładunek wymaga P i R.

### B07 · Izba pisarza

**II-I** · min. 1 · układ `HV.C`

Przekrzywiony pulpit, fiolki atramentu i strzępy pergaminu. Pozwala sprawdzić odpis lub datę wpisu.

- **A** — Dyżur pisarza daje potwierdzenie ustne.
- **B** — Wolny pulpit udostępnia kopię porównawczą.
- **Łączenie** — Połącz z archiwum, kancelarią, salą lub łącznikiem. Dwa dokumenty muszą mieć różne ID.

### B08 · Alkierz

**I--I** · min. 1 · układ `BH.V`

Siennik, łata na zasłonie, podróżna skrzynia przy ścianie. Tworzy prywatną odnogę dla gościa lub pozostawionej rzeczy.

- **A** — Lokator prowadzi rozmowę o ustalonej porze.
- **B** — Po wyjeździe czeka oznaczona zguba.
- **Łączenie** — Nie łącz dwóch alkierzy ze sobą. Jedno dojście do izby wystarcza.

## Strefy zadaniowe

### T01 · Archiwum

**II-I** · min. 1 · układ `VVVH`

Krzywe regały, teczki z płótna i pył na grzbietach. Właściwy dokument wybierany według sygnatury.

- **A** — Katalog przy pulpicie potwierdza numer.
- **B** — Archiwista wskazuje serię w określonym terminie.
- **Łączenie** — Zapewnij dostęp do obu punktów interakcji. Wyklucz bezpośrednie sąsiedztwo kuchni.

### T02 · Gabinet

**IIII** · min. 1 · układ `B.CV`

Wypolerowany brzeg biurka, kruchy lak i wytarta tapiseria. Mieści podpis, oryginał umowy lub prywatne spotkanie.

- **A** — Właściciel zatwierdza dokument.
- **B** — Podczas nieobecności zostaje egzemplarz do rozpoznania.
- **Łączenie** — Wariant rozmowy rezerwuje wolne miejsce obok biurka. Nie łącz bezpośrednio z innym gabinetem.

### T03 · Izba depozytów

**I---** · min. 1 · układ `HHH.`

Ściana numerowanych skrytek, poczerniałe okucia, misa z żetonami. Przypisuje jedną rzecz do konkretnego pokwitowania.

- **A** — Jeden właściciel odbiera depozyt.
- **B** — Dwie podobne skrytki wymagają porównania oznaczeń.
- **Łączenie** — Dokładnie jeden sąsiad wewnętrzny spoza grupy E. Dodatkowe podejścia zapewnia poprzedzająca strefa.

### T04 · Kancelaria

**IIII** · min. 1 · układ `HBHB`

Podwójne pulpity, wałki pergaminu i kałamarze na sznurach. Potwierdza ważność pisma i wydaje egzemplarz do przekazania.

- **A** — Jeden urzędnik rejestruje wniosek.
- **B** — Dwóch urzędników potwierdza kolejne etapy.
- **Łączenie** — Zachowaj sąsiedztwo holu, sali obrad, izby pisarza lub łącznika.

### T05 · Komnata prywatna

**II-I** · min. 1 · układ `B.VH`

Zapadnięte łoże, płowiejący baldachim i ciemna szkatuła. Mieści osobistą pamiątkę właściciela.

- **A** — Odzyskanie właściwego egzemplarza z monogramem.
- **B** — Porównanie portretu z wcześniej otrzymaną miniaturą.
- **Łączenie** — Dostęp z wnętrza. Wyklucz wejścia E i bezpośredni próg na plac.

### T06 · Kaplica boczna

**I--I** · min. 1 · układ `C..C`

Kamienna nisza, wyblakłe freski, zastygłe krople wosku. Potwierdza pochodzenie relikwii lub daru.

- **A** — Tablica fundatora dostarcza datę.
- **B** — Opiekun potwierdza przekazanie przedmiotu.
- **Łączenie** — W kościele połącz z nawą lub krużgankiem. Na zamku dopuszczaj galerię i wielką salę.

### T07 · Skarbczyk cechowy

**II--** · min. 1 · układ `CCCC`

Niski strop, oprawne w skórę kasety i metalowe znaki cechu. Przechowuje komplet kosztowności przypisanych do umowy.

- **A** — Wycena zbioru według dostępnych przedmiotów.
- **B** — Wielka kolekcja zachowuje tożsamość między wizytami.
- **Łączenie** — Brak bezpośredniego sąsiedztwa wejścia E. Sprawdź dostęp z obciążeniem i zachowanie wszystkich ID.

### T08 · Izba wagi

**IIII** · min. 2 · układ `C.HB`

Mosiężne szale, wyszczerbione ciężarki i wytarty kredowy rejestr. Weryfikuje wartość albo autentyczność dostawy.

- **A** — Ocena partii przy obecnym rzeczoznawcy.
- **B** — Samodzielne porównanie z próbką dostarczoną przez klienta.
- **Łączenie** — Dwa przejścia. Połącz z izbą kupiecką, składem lub gabinetem.

## Plener

### P01 · Stragan

**PPPP** · min. 1 · układ `HB..`

Krzywy stelaż, poszarzałe płótno, kosze na nierównym bruku. Zajmuje fragment targu i udostępnia konkretnego sprzedawcę.

- **A** — Dzień handlowy udostępnia zakup lub rozmowę.
- **B** — Po zamknięciu można odczytać nazwę dostawcy.
- **Łączenie** — Lada zajmuje bok, nie środek. Przynajmniej jedno P do przestrzeni pieszej.

### P02 · Scena i trybuna

**PPRP** · min. 2 · układ `HHHV`

Zbity z desek podest, wystrzępione proporce i mokry sznur. Wyznacza centrum wydarzenia i miejsce gospodarza.

- **A** — Festyn wymaga dwóch dróg pieszych.
- **B** — Turniej rezerwuje szerokie wejście dla uczestników.
- **Łączenie** — Festyn wymaga dwóch P. Turniej wymaga R i P. Godziny gospodarza muszą przecinać się z wydarzeniem.

### P03 · Ogród

**PPPP** · min. 2 · układ `V..C`

Zdziczały żywopłot, wyszczerbiona cembrowina i ciemne liście. Tworzy zewnętrzną pętlę oraz spokojne miejsce spotkania.

- **A** — Ogrodnik przekazuje wiadomość podczas pracy.
- **B** — Kamienna inskrypcja jest punktem obserwacji.
- **Łączenie** — Zachowaj minimum dwie ścieżki i wolne pole przy inskrypcji.

### P04 · Dziedziniec

**PRPR** · min. 2 · układ `C.V.`

Błoto w koleinach, starty bruk i wysoki słup z ogłoszeniami. Spina skrzydła budynku albo skupia transport.

- **A** — Zbiórka mieszkańców wymaga dwóch połączeń pieszych.
- **B** — Przyjazd ładunku rezerwuje szeroką drogę.
- **Łączenie** — Zbiórka wymaga obu P. Dostawa wymaga P i R. Nie zajmuj środka nieruchomym obiektem.

### P05 · Namiot podróżny

**PP-P** · min. 1 · układ `BV..`

Poplamiony len, drewniane kołki, mapy przyciśnięte kubkiem. Tymczasowe biuro obozu lub punkt zapisów na festynie.

- **A** — Pisarz obozowy potwierdza list przewozowy.
- **B** — Organizator turnieju odbiera zgłoszenie.
- **Łączenie** — Wejście P pozostaje na poziomie gruntu. Nie traktuj tkaniny jak przejścia do kamiennej sali.

### P06 · Plac przeładunkowy

**PRPR** · min. 2 · układ `CC.H`

Rozdeptana glina, kamienie przy rampie i widły kolein. Wiąże ruch pieszy z odcinkiem szlaku lub przystanią.

- **A** — Tabor przejeżdża między dwoma odcinkami drogi.
- **B** — Tragarz przekazuje pakunek pieszemu.
- **Łączenie** — Tabor wymaga obu R. Przekazanie wymaga P i R do spójnej drogi.

## Progi i kondygnacje

### D01 · Schody dolne

**I--I** · min. 1 · układ `HV..`

Wytarte stopnie z jasną krawędzią, ciemny spocznik. Rozpoczynają połączenie z wyższą kondygnacją.

- **A** — Kamienny bieg w baszcie łączy dwa poziomy wieży.
- **B** — Drewniany bieg w domu prowadzi na mieszkalne piętro.
- **Łączenie** — Wymagana dokładnie jedna para D02 piętro wyżej, zgodny materiał i wspólne ID pary.

### D02 · Schody górne

**II--** · min. 1 · układ `VH..`

Krawędź otworu, balustrada i widoczny koniec biegu. Udostępniają powrót na niższą kondygnację.

- **A** — Kamienny spocznik otwiera komnatę baszty.
- **B** — Drewniany spocznik otwiera piętro mieszkalne.
- **Łączenie** — Dokładnie jedna para D01 pod spodem. Wolne pole docelowe i możliwy powrót.

### D03 · Podest sali

**IAI-** · min. 2 · układ `.C.C`

Niski próg z szeroką okładziną i dwa boczne słupki. Rozdziela szeroki trakt sali na przejścia zwykłej szerokości.

- **A** — Wejście reprezentacyjne prowadzi do jednego wnętrza.
- **B** — Rozdzielenie gości otwiera oba boczne pomieszczenia.
- **Łączenie** — Obowiązkowo A. Wersja A wymaga jednego I, wersja B obu I. Nie zmienia piętra.

### D04 · Próg dziedzińca

**PIPP** · min. 2 · układ `.H.V`

Kamienny odpływ, mokra wycieraczka ze słomy i ślady butów. Łączy otwartą przestrzeń z wnętrzem na tej samej wysokości.

- **A** — Ganek spina ogród i izbę.
- **B** — Pasaż pieszy łączy dwa odcinki placu z izbą.
- **Łączenie** — Minimum jedno P i jedno I. Wersja B wymaga dwóch P. Nie przepuszcza wozu.

## Dwanaście wzorców połączeń

Czytaj rzędy od lewej. Kod bez przyrostka oznacza wariant A, małe b oznacza wariant B. Liczba po ukośniku to liczba ćwierćobrotów w prawo. Wszystkie stykające się boki łączymy poza parami E–E. Pozostałe gniazda zamykamy z wyjątkiem X na obrzeżu. Wzorce służą do kontroli połączeń. Nie są gotowymi ofertami ani docelowymi planami pięter.

| Rodzina | K | Rząd północny | Rząd południowy |
|---|---:|---|---|
| Tawerna | 1 | E01/0 S01/0 S07/0 B01/0 E05/2 | E05/0 B01/0 B05/0 B02/3 |
| Dom kupca | 3 | E05/0 S02/0 T02/0 S07/0 E05/2 | E05/0 B07/0 T05/0 B05/0 |
| Warsztat | 4 | E05/0 S07/0 B04/0 B04/0 E05/2 | E05/0 B05/0 T08/0 B05/0 |
| Targowisko | 5 | E03/0 L05/0 P02/2 P01/0 E03/2 | E03/0 P03/0 L05/0 P05/0 |
| Gospoda | 5 | E04b/0 L05/0 D04b/0 S01/0 E01/2 | E03/0 L05/0 D04b/0 B01/0 |
| Magazyn | 6 | E06/0 L05/0 D04b/0 B05/0 E05/2 | E03/0 L05/0 D04b/0 B05/0 |
| Dom cechowy | 7 | E05/0 S03/3 B07/2 T04/0 E05/2 | E05/0 S02/0 T01/0 S05/0 |
| Dwór | 9 | E05/0 S08/3 T02/0 S07/0 E05/2 | E05/0 B01/0 T05/0 B08/0 |
| Ratusz | 11 | E05/0 S02/0 T04/0 B07/2 S03/3 E05/2 | E05/0 S05/0 T01/0 S05/0 T02/0 |
| Kantor | 8 | E05/0 S02/0 S07/0 T08/0 E05/2 | E05/0 B07/0 T02/0 B05/0 |
| Pałac | 16 | E05/0 S08/3 T02/0 S03/1 S06/1 S03/0 | E05/0 S07/0 T05/0 S08/3 L07b/1 B01/0 |
| Zamek | 13 | E05/0 S08/3 L06/3 S03/0 S08/2 E05/2 | E05/0 B01/0 T05/0 B07/0 T06/0 |

### Składanie i odbiór

1. Wybierz rodzinę oraz wymaganą rolę celu według LL-041. Zarezerwuj cel, salę charakterystyczną, wejścia i połączenia. Wypełnij pozostałe miejsca łącznikami oraz strefami pomocniczymi. Duplikaty tego samego modułu dostają różne instance_id i osobne ID obiektów.
2. Przed obrotem wybierz dopuszczalny układ otwarć danego wariantu. W danych masksA i masksB reprezentują wyłącznie warunki lokalne dotyczące liczby i typu gniazd. Następnie sprawdź regułę sąsiada na obu kartach, typ lokacji oraz obsadę. Jeśli karta wymienia konkretny cel, przypisz go do rzeczywistego punktu. Żaden numer w atlasie nie zastępuje walidacji roli.
3. Potwierdź zgodność stykających się pól, brak nakładania i przejście po kaflach. Sprawdź każdy próg po obrocie. Przykładowo A galerii może prowadzić do A podestu, następnie z I podestu do gabinetu. Bezpośrednie A–I jest błędem. W przypadku dwóch zamkniętych boków nie twórz krawędzi grafu.
4. Najpierw odrzuć błędy lokalne, potem sprawdź cały graf, kalendarz, warunki umowy oraz warianty darmowe. Cofnięcie dopasowania nie resetuje limitu ośmiu kandydatów na ofertę. Dopiero pełny solver LL-029 potwierdza wykonalność.
5. Artysta przygotowuje podłoże, ściany, rekwizyty, obiekty interaktywne i warstwę zasłaniającą. Używa okopconego drewna, matowych metali, przetartej tkaniny i wilgotnego kamienia. Warianty rozpoznajemy po obsadzie i przedmiotach. W zacienieniu interakcję wyróżnia sylwetka i znak, nie sam kolor. Włączane po odkryciu oznaczenia nie wpływają na kolizje.
6. Zapisuj wersję katalogu, instance_id, prefab_id, zone_id, wariant, piętro, początek modułu, obrót, czynne gniazda, ID sąsiadów, pola interakcji i stan obiektów. Identyfikator pary schodów wiąże tylko dwa końce. Po wznowieniu nie losuj ponownie ustawień. Wersję geometrii uwzględnij w podpisie banku. Zmiana dekoracyjna bez zmiany mechaniki nie wymaga wymiany świata.
7. Testy negatywne obejmują nieparzyste schody, X wewnątrz mapy, brak P dla otwartego krużganka, brak A dla balu, odwrócone gniazdo, B06 z przerwanym przejazdem, samotny L04, E05 obok T03, obiekt na polu interakcji i zmianę widoku klienta przez nieodkryte przejście. Błąd ma podać ID instancji, wariant, bok lub pozycję i niespełniony warunek.

### Zakres prototypu

Atlas pokazuje geometrię roboczą i pozwala obejrzeć maski obu wariantów po obrocie. Dane JSON zawierają te same karty, układy otwarć i przykłady. Nie zawierają scen Godota, produkcyjnych grafik, pełnych zachowań NPC ani testów solvera. Rozmiar 12 × 12, pozycje pól obsługi, oznaczenia, maski i warianty są propozycją do próby w edytorze. Zasady rozgrywki pozostają wspólne z LL-041.
