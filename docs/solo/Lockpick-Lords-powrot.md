## Powrót do kryjówki po skoku • solo offline • projekt v1

### 1. Przeznaczenie i granice

Po raporcie LL-025 lub „Echach skoku” LL-036 gracz wraca do własnej kryjówki. Ma od razu zobaczyć, co wróciło, co wymaga jego uwagi, ile czasu ma na kolejną wizytę i co może zrobić bez wydatków. Może przejść od razu do zleceń. Rozładunek, sprzedaż, sen, naprawa i trening są niezależnymi decyzjami. Po samouczku rozliczenie u Borysa prowadzi do tego samego miejsca, bez obowiązkowej dalszej nauki, kampanii i PvP.

Źródła w GitHubie obejmują [ekwipunek](https://github.com/shivetay/ll/issues/34#issuecomment-7692356131), [ekonomię](https://github.com/shivetay/ll/issues/34#issuecomment-7692920805), [poziomy pomieszczeń](https://github.com/shivetay/ll/issues/34#issuecomment-7693220624), LL-007, LL-023–025, LL-036 i LL-040. Propozycje v1 obejmują układ panelu, kolejność rozładunku, oznaczenia rzeczy, sposób obsługi skrzyni odbiorczej, zaokrąglenie serwisu z rabatem oraz poniższe przypadki demonstracyjne. Nie zmieniamy katalogu cen, nagród ani progów odblokowania.

### 2. Stan wejściowy i różne wyniki

Źródłem rzeczy i pieniędzy jest zatwierdzone rozliczenie wizyty. Poziom, F, H, czujność, XP, PU, trwałość, wydane materiały, kary, łup i pozostałość sakiewki są już zapisane. Kryjówka nie powtarza żadnego z tych naliczeń. Przed odsłonięciem wyniku widać tylko stan dopuszczony przez LL-024, rezerwacje i neutralny licznik. Powrót po restarcie nie wywołuje nowego skoku ani drugi raz nagrody.

| Sytuacja | Główna informacja | Działanie przy stole |
|---|---|---|
| Udana wizyta pośrednia | Zachowane dowody, wymagane dalsze etapy, pozostały czas | „Zaplanuj następny etap” |
| Udana lub częściowa z kompletem wymagań | Łup, wypłata, pominięte dodatki, zakończona umowa | „Wybierz zlecenie” |
| Ucieczka z możliwością powrotu | Zachowane rzeczy, brakujący cel i przyczyna z raportu | „Popraw plan” z zaznaczeniem kroku |
| Pierwsze schwytanie | Grzywna i straty z raportu, odzyskane rzeczy powierzone, aktualny stan lokacji | Powrót do aktywnego zlecenia tylko przy dostępnej próbie |
| Zamknięta porażka, rezygnacja, upływ terminu | Końcowe rozliczenie, zachowany sprzęt i dostępna pomoc | Tablica, bez wznowienia zamkniętego kontraktu |
| Pierwszy powrót ze szkolenia | Rozliczenie, poziom i wolny PU. Wypożyczenia zakończone oddzielnie | Dowolne działanie, w tym samodzielny wybór oferty |

**Zasada własności.** „Nowe po skoku” jest widokiem istniejących ID. Gdy raport przydzielił rzecz do magazynu, karta pokazuje jej obecne miejsce, bez nowej sztuki. Gdy przydział wymaga wyboru, rzecz już jest własnością gracza w skrzyni odbiorczej z etykietą „Do rozłożenia”. W makiecie oddzielamy ten nowy łup od pozycji oczekujących z powodu przepełnienia. W grze licznik rozbija oba powody. Historyczna masa wniesionego łupu nie zmniejsza udźwigu kolejnej wizyty.

### 3. Wygląd i obsługa

Ekran poziomy 1280 × 720, kompozycja wzorowana na wcześniejszej kryjówce. Góra 88 px na czas świata, F, portfel, magazyn i torbę. Środek 544 px na kamienną piwnicę po lewej (około 60%) i przewijany panel po prawej. Na dole 88 px na bieżący termin, przycisk główny i drogę powrotu. Przy powiększeniu pisma panel przechodzi na całą szerokość. Pieniądze i koszt zmiany pozostają przy przycisku zatwierdzenia.

- Wnętrze ma niskie sklepienie, poczerniałe belki, mokry kamień, stare płótno, otwartą skrzynię, pulpit napraw i mapę przy świecach. Zimne światło z okna oraz bursztynowe akcenty na aktywnych miejscach. Pixel art z filtrem nearest. Ulepszenia zmieniają wyposażenie pomieszczeń, a przyciski pozostają na rozpoznawalnych miejscach.
- **1. Skrzynia** otwiera ostatnią dostawę, magazyn, stosy, filtry i rzeczy oczekujące. **2. Posłanie** porównuje dostępne warianty odpoczynku. **3. Warsztat** wybiera sprzęt do serwisu. **4. Stół planów** pokazuje aktywną umowę albo tablicę. Każde stanowisko ma odpowiednik na liście przycisków.
- Pozostają skróty do postaci, miasta, poczty, Echa, kalendarza na siedem dni, ćwiczeń i pozostałych pomieszczeń. Powrót ze sklepu lub notatnika zachowuje filtr i zaznaczenie, odświeża ilości i cenę. Budowa nie wyłącza funkcji ukończonego poziomu.
- Na wejściu wybierz pierwszy istotny problem — bliski termin obowiązkowego celu, brak rzeczy wymaganej w planie, rzeczy w odbiorze, stan sprzętu, zmęczenie. Przy braku problemów pokaż wolny stół. Jedno główne zalecenie i maksymalnie dwie dodatkowe wskazówki. Można je zamknąć. Nie przełączaj panelu podczas czytania.
- Kliknięcie wiersza pokazuje szczegóły. Przenoszenie i zmiana liczby działają również przez przyciski. Przed operacją pokaż stan przed i po. Domyślna odpowiedź przy koszcie, ryzyku utraty terminu lub sprzedaży to „Wróć”. Operacje na przedmiotach nie przesuwają zegara. Zużyty czas i sprzedaż nie mają przycisku cofającego rozliczenie.
- Wykonanie rozładunku może pokazać krótki ruch ikony do celu, naprawa zmianę paska z pojedynczym stukiem, odpoczynek zmianę światła i zegara. Przy wyłączonym ruchu zmiana statyczna. Wyciszenie nie zmienia stanu. Pola co najmniej 48 dp, przerwy 8 dp, nazwy PL/EN i czytnik podający liczbę, miejsce, trwałość, koszt i powód blokady.

### 4. Rozładunek i magazyn

**Pięć osobnych wielkości** — 12 stałych slotów postaci, 4–7 miejsc torby na wyprawę, udźwig łupu, liczba miejsc magazynu i złoto w sakiewce. Osobno są przebranie, dowody i rzeczy powierzone. Stały strój pozostaje założony. Sakiewka pokazuje rozliczony wkład, wydatki i zwrot. Niewydana kwota już jest w saldzie. Nie przeliczaj jej jako dochodu.

| Magazyn | Miejsca | Zapisane konfiguracje | Koszt uzyskania poziomu |
|---|---:|---:|---:|
| I Drewniana skrzynia | 40 | 5 | 0 |
| II Regały | 70 | 6 | 150 |
| III Magazyn | 110 | 7 | 450 |
| IV Wielki magazyn | 160 | 8 | 1200 |
| V Arsenał złodzieja | 250 | 10 | 2500 |

Wartości w kolumnie kosztu są cenami wejścia na dany poziom. Ulepszenie wymaga właściwego poziomu kryjówki. Nie sugeruj kosztownej rozbudowy jako jedynego sposobu odebrania rzeczy. Na V automatycznie skompletuj zapisaną konfigurację z własnych zasobów dopiero na żądanie. Podpowiedz dostępne zamienniki do potwierdzenia.

**Dostępne czynności**

- „Rozładuj całość” obejmuje wszystkie ruchome rzeczy ostatniej wizyty i nierozłożone pozycje, również ukryte przez filtr. Podaj liczbę ukrytych wierszy w podsumowaniu. Stałe wyposażenie, przedmioty związane i rezerwacje nie ruszają się. Nie rozbieraj postaci.
- „Zostaw zestaw” zachowuje w torbie dostępne pozycje wymagane przez wybrany szkic w odpowiedniej ilości. Odkłada nadwyżkę. Nie pobiera nic z magazynu i nie realizuje automatycznego kompletowania poziomu V. Uszkodzoną rzecz oznacz „Do naprawy”, nie uznawaj jej za sprawną.
- „Przenieś wybrane” obsługuje podzbiór i podział stosu. Wskaż ilość, miejsce docelowe i liczbę wolnych miejsc po operacji. Po zmianie filtra zachowaj wybór wraz z liczbą niewidocznych zaznaczeń. „Wyczyść” usuwa zaznaczenie.
- „Odbierz” ze skrzyni odbiorczej przenosi do magazynu tylko to, co się mieści. Jeśli nie ma miejsca, podaj rozwiązanie — domknij stos, spakuj inną rzecz, przenieś egzemplarz na postać albo sprzedaj dozwolony łup u pasera. Rzecz czekającą można sprzedać bezpośrednio u uprawnionego kupca na zwykłych zasadach. Brak automatycznej sprzedaży, usunięcia i opłaty. Nie używaj skrzyni odbiorczej do dowolnego odkładania zapasów z magazynu.
- „Później” zamyka widok. Zawartość pozostaje przypisana do miejsc. Nierozłożone nagrody nie znikają i nie blokują następnej wyprawy. Nie wolno ich użyć do zasilenia karty wprost z odbioru.

**Reguły stosów.** W torbie wytrychy po 5, eliksiry tego samego typu, kamienie, wosk i zwykłe jednorazowe po 3, lina oraz specjalne narzędzia po 1. Dla magazynu proponujemy użycie limitu katalogowego danej rzeczy, a przy jego braku tego samego limitu co w torbie. Nie łącz materiału „Wosk” i użytkowej „Porcji wosku”. Zgodność obejmuje definicję, jakość, ulepszenie, właściciela, możliwość obrotu i termin ważności. Egzemplarze z osobną trwałością i dowodami zachowują indywidualne ID. Stos przechowuje ilości części źródłowych.

**Kolejność automatyczna.** Na kopii stanu rozdziel chronione dowody i przedmioty bez limitu miejsc. Zapełnij rozpoczęte zgodne stosy. Przydziel pozostałe miejsca według ręcznego priorytetu, potem według kolejności w podglądzie, na końcu po ID. Dla każdej pozycji oblicz liczbę nowych stosów w górę z pozostałej ilości. Nadmiar z powrotu zapisz w bezpiecznym odbiorze. Nie twórz drugiej kopii rzeczy, która już tam czeka. Pokaż pełne zestawienie przed zatwierdzeniem. Własność rzeczy po operacji ma wynosić dokładnie tyle, co przed nią. Każdy przedmiot ma jedno miejsce i osobne flagi blokady.

### 5. Segregacja i wartość

| Kategoria | Domyślne przeznaczenie | Dostępne operacje |
|---|---|---|
| Gotówka i zwrot sakiewki | Portfel po LL-040 | Szczegóły transakcji |
| Łup zwolniony przez zlecenie | Magazyn lub odbiór | Wycena, ulubione, oznaczenie do sprzedaży, porównanie oferty |
| Przedmiot nierozpoznany | Oddzielna karta ze znanymi cechami | Sprawdź dostępne źródło wyceny. Bez zdradzania niepoznanej wartości. |
| Narzędzia i strój | Torba, postać albo skrzynia | Porównanie, naprawa, zmiana zestawu, dozwolony skup |
| Materiały i użytkowe | Odpowiedni stos | Podział, grupowanie, użycie w recepturze lub pakowaniu |
| Kwity, depozyty i rzeczy wymagane do zwrotu | Sekcja umowy | Pokaż etap i uprawnionego odbiorcę. Bez samodzielnej sprzedaży lub rozkładu. |
| Kolekcje, receptury, nagrody mistrzowskie | Album lub biblioteka bez miejsc magazynowych | Przegląd, status poznania, bez zwykłego obrotu |
| Skonfiskowane, zużyte, oddane i utracone | Wyłącznie raport historyczny | Pokaż przyczynę. Nie umożliwiaj odzyskania przez rozładunek. |

Filtry obejmują „Nowe”, „Łup”, „Wyposażenie”, „Zapasy”, „Zadaniowe”, „Do odbioru”, „Do naprawy”, „Do sprzedaży” i „Ulubione”. Sortuj po wartości skupu, rodzaju, rzadkości, trwałości, wadze, ścieżce i zestawie. W obrębie remisu zachowaj porządek po nazwie i ID. Karta ma ikonę, nazwę, ilość, typ, cechy, pochodzenie, miejsce, stan i blokadę. „Do sprzedaży” jest wyłącznie flagą. Ulubione, założone, potrzebne w aktywnym planie, ostatnie narzędzie podstawowe oraz chronione rzeczy wyklucz z szybkiej sprzedaży. Dla zwykłej rezerwacji szkicu pokaż możliwość ręcznej zmiany planu.

Przekazuj wybrane sztuki do LL-035 i LL-036. Osobno pokaż wycenę, gwarantowaną bieżącą cenę, zysk z oferty specjalnej, termin i saldo po potwierdzeniu. Przykład wyceny 36 daje 25 przy 70% albo 28 przy 80%, obie kwoty zaokrąglone w dół. Korzystaj z aktywnego uprawnienia kupca. Oferty O01 z Echa i przywileju Skarbca V nie sumuj na jednej sztuce. Nie doliczaj H do skupu. Zmiana godziny, ilości lub wygaśnięcie oferty unieważniają poprzednią wycenę. Zatwierdzenie przenosi własność i księguje środki dokładnie raz.

### 6. Regeneracja i terminy

Jedna wartość zmęczenia F od 0 do 100. Przy F 0–24 postać jest wypoczęta, przy 25–49 lekko zmęczona. Oba zakresy bez kary. Przy 50–74 fizyczne testy mają −3 pp, czas +5%. Przy 75–89 odpowiednio −6 pp i +10%. Przy 90–100 odpowiednio −10 pp i +15%. Siła V zmniejsza obie kary o połowę. Nie narzucaj snu przy F=100. Rozmowa, planowanie, serwis i handel nie dostają kary czasu.

| Działanie | Minuty świata | Efekt | Cena |
|---|---:|---|---:|
| Drzemka | 240 | F −25, do minimum 0 | 0 |
| Sen | 480 | F −60, do minimum 0 | 0 |
| Pełny odpoczynek | 720 | F do 0 | 0 |
| Pokój u Borysa | Do następnego świtu o 05.00 | F do 0. Przy zakupie o 05.00 upływa doba. | 25 |
| Posiłek | 0 | −10% przyrostu F podczas następnej wizyty, bez kumulacji | 10 lub darmowy przywilej Borysa |

Sypialnia I–V redukuje przyrost zmęczenia podczas wizyty o 0/5/10/15/20%. Stosuj najwyższy ukończony poziom. Łączna redukcja przyrostu z wszystkich źródeł maksymalnie 50%. Nie zmieniaj przez to kolejny raz wartości F już zapisanej po wizycie. Sen i pełny odpoczynek w kryjówce pozwalają na III–IV wybrać jedną premię, na V dwie różne. Wybór raz na dzień zakończenia odpoczynku, możliwy do pominięcia. Drzemka i pokój nie nadają wyboru. Zastąp starą premię dopiero po potwierdzeniu nowej. Premię konsumuje pierwsza rzeczywista wizyta, także nieudana. Próba i zwiad jej nie zużywają.

- Wypoczęty — przyrost F mniejszy o 10%.
- Skoncentrowany — +3 pp do wybranej kategorii testów.
- Lekki krok — hałas ruchu mniejszy o 5%.
- Pełen energii — +1 udźwigu.
- Jasny umysł — dokładność analizy +5% w granicach wiedzy.
- Pewny siebie — perswazja +5 pp.

**Porównanie czasu.** W każdym wariancie pokaż F i kary przed i po, godzinę pobudki, datę świata, najwcześniejszy powrót z następnego obowiązkowego etapu, listę pomijanych okazji i wpływ na obietnice. Oblicz minimalny czas pozostałych etapów wraz z oczekiwaniem, bez sumowania wykluczających się dróg. Własny zwiad wymaga 720 min i dodaje 6 F, wykonanie wizyty 1440 min. Zapas = termin umowy − najwcześniejszy możliwy koniec wszystkich wymaganych etapów. Zapas 0 jest legalny. Niezależnie obowiązuje ścisłe wyjście przed zamknięciem lokacji.

| Wariant przy F68, dzień 14 o 08.00 | Po odpoczynku | Najwcześniejszy powrót po 1 wizycie | Zapas do dnia 15 o 14.00 |
|---|---|---|---|
| Bez odpoczynku | F68, 08.00 | Dzień 15, 08.00 | 6 h |
| Drzemka | F43, 12.00 | Dzień 15, 12.00 | 2 h |
| Sen | F8, 16.00 | Dzień 15, 16.00 | Brakuje 2 h |
| Pełny odpoczynek | F0, 20.00 | Dzień 15, 20.00 | Brakuje 6 h |

W tym przykładzie rekomendacja brzmi „Drzemka usuwa karę i pozostawia dwie godziny zapasu”. Przy braku wiarygodnych danych pokaż niepewność. Gracz może świadomie odpocząć mimo konsekwencji, ale z góry spóźniony plan nie uzyska startu. Po potwierdzeniu przetwórz każdą przekroczoną granicę LL-007 oraz LL-036, w tym świt, terminy i wygasłe oferty. Odpoczynek nie zmniejsza H i nie przyspiesza budowy, zbioru ogrodu czy treningu czasu rzeczywistego.

### 7. Naprawy

Panel porządkuje rzeczy w kolejności niesprawne wymagane, pozostałe wymagane o zbyt niskim stanie na cały plan, osłabione, ostrzeżenia, reszta. Pokaż użycie w krokach, trwałość teraz i po planie z B, zakres przywróconych premii, cenę bazową, rabat, kwotę końcową i dostępne saldo. Do naprawy nie trzeba zdejmować własnego przedmiotu w kryjówce. Sprzęt z trwającej wizyty, w odbiorze, wypożyczony bez uprawnień, zużyte materiały, kosmetyka, biżuteria i rzeczy jednorazowe mają jawne powody niedostępności.

| Pozostała trwałość | Skutek | Komunikat |
|---|---|---|
| 51–100% | Pełne działanie | „Sprawne” |
| 26–50% | Pełne działanie z ostrzeżeniem | „Sprawdź zapas na plan B” |
| 1–25% | Połowa skalowalnych premii liczbowych | Pokaż wpływ na aktualny zestaw i prognozę |
| 0% | Brak premii, niemożliwe użycie wymaganego narzędzia | „Napraw lub zmień metodę” |

Licz progi na rzeczywistym stosunku, bez wcześniejszego zaokrąglania procentu. Nie dziel na pół slotów, liczby reguł i efektów unikalnych. Stan 0 nie usuwa przedmiotu. Gdy utrata premii zmniejsza pojemność, pokaż wybór rzeczy do odłożenia i bezpieczny odbiór. Nie kasuj zawartości torby.

**Wycena.** Koszt naprawy jednego przedmiotu do pełna = sufit z iloczynu podstawy serwisowej, 20%, ułamka brakującej trwałości i (1 − rabat warsztatu). Dla L podstawa wynosi 2400, dla M 3200, dla innych cena bazowa z LL-035. Poziom ulepszenia nie podwyższa ceny. Własny warsztat I–V daje 0/10/20/30/40% rabatu na naprawę. Rabat V za ulepszanie nie jest drugą zniżką serwisową. Rozliczaj liczbami całkowitymi, w górę raz na przedmiot, dopiero potem sumuj. Pełna trwałość kosztuje zero i przycisk jest nieaktywny.

Warsztat I–III obsługuje pojedynczą naprawę. IV–V odblokowuje „Napraw wybrane” i filtr szybkiego serwisu poniżej 50%. Dokładnie 50% daje ostrzeżenie, pozostaje poza szybkim filtrem. Pokaż listę i pozwól odznaczać. Nie pobieraj złota przed akceptacją. Brak salda zatrzymuje cały wybrany koszyk, można ręcznie wybrać tańszy podzbiór. Uwzględnij środki zablokowane przez inne operacje. Przy każdej zmianie ilości, stanu, warsztatu lub ceny ponownie wyświetl podgląd. Warsztat działa w 0 minut.

Przykład warsztatu IV — lina z hakiem nr 116, baza 95, trwałość 0/100, naprawa 14. Znoszone buty nr 7, baza 65, trwałość 25/100, naprawa 7. Razem 21. Bez rabatu odpowiednio 19 i 10. Użyj bieżącego maksimum konkretnego egzemplarza. Dodatkowa trwałość zmienia mianownik, nie tworzy drugiej opłaty. Przy rozbieżności opisów „jedno użycie” karty LL-017 i standardowych 5 punktów narzędzia LL-035 panel czyta już zaksięgowaną różnicę. Propozycja normalizacji — dla jawnego kosztu instancji stosuj wyłącznie ten koszt, dla ogólnej jednostki użycia profil przedmiotu. Nie doliczaj obu.

Po naprawie przelicz aktywne premie, udźwig, progi użyteczności, możliwość ponowień i ocenę. Rzecz czekającą w skrzyni odbiorczej najpierw odbierz. W razie braku środków pokaż posiadany zamiennik, alternatywną kartę albo dostępną pomoc według LL-040. Nie twórz darmowego wyposażenia z ponownego wejścia.

### 8. Stół planów i kolejne zlecenie

1. **Stan umowy.** Przy aktywnej pokaż pozostały cel, czas, numer wizyty i przyczynę wcześniejszego błędu. Otwórz aktualny szkic z LL-011. Gdy umowa jest zamknięta, otwórz istniejącą tablicę po uwzględnieniu H, rangi, przywilejów i gwarantowanych ofert. Wejście do kryjówki nie odświeża tablicy. Brak drugiej aktywnej umowy. Sam podgląd nie przyjmuje oferty.
2. **Lista potrzeb.** Zbierz wymagania odcinków, kart i gałęzi B. Pokaż „Masz w torbie”, „W magazynie”, „Odbierz”, „Napraw”, „Brak” i „Zbędne”. Licz zużycie w kolejności każdej osiągalnej ścieżki. Wspólne wymaganie alternatyw można zarezerwować raz, kolejne próby tej samej karty wymagają kolejnych zasobów. Waliduj stan również po transferach i podmianie. Nie wystarczy sam stan na początku.
3. **Kompletowanie.** Pozwól ręcznie spakować ilość, przywołać zapisany zestaw i porównać brakujące elementy. Na poziomie V po zatwierdzeniu uzupełnij z własnego sprzętu. Zakup, produkcja, wydatek złota i wybór zamiennika wymagają własnego podglądu. Schemat nie tworzy kopii przedmiotów. Miejsce specjalistyczne przyjmuje odpowiednią kategorię i wlicza się do siedmiu.
4. **Sakiewka.** Oddziel kwotę na wizytę od stanu portfela. Podpowiedz 120% maksymalnych planowanych wydatków jednej osiągalnej ścieżki w górę, ograniczone wolnym saldem. Pokaż również minimum samego planu. Brak opcjonalnego bufora nie blokuje startu. Zbyt mało na wymagany wydatek wymaga korekty. Nie rezerwuj pieniędzy podczas podglądu.
5. **Gotowość.** Twarde blokady to nieosiągalny termin, nielegalny udźwig, brak wymaganego przedmiotu, potwierdzony brak czasu na usługę, niedozwolona liczba prób lub zajęty obowiązkowy slot. Ostrzeżenia obejmują F, malejące premie, krótki zapas czasu, przyjętą hipotezę i wygasającą okazję. Nierozłożony opcjonalny łup, niepełna trwałość opcjonalnego sprzętu i niezużyte PU nie są powodem odmowy.
6. **Przejście.** „Sprawdź szkic” pokazuje wynik walidacji. „Próba na sucho” jest darmowa i nie zużywa bonusów. „Dalej” otwiera przygotowanie z czasem i kosztami. Dopiero „Ruszamy” sprawdza aktualność wersji, zamraża wyposażenie i uruchamia wizytę. Zmiana zestawu, H, F, terminu, premii albo stanu lokacji wymaga ponownego przeliczenia. Nie zastępuj planu bez potwierdzenia.

### 9. Spójność i scenariusz przejścia

ReturnView przechowuje tylko visit_id, odnośnik do rozliczenia, aktualny panel, filtr, zaznaczenia i ID szkicu. Każda pozycja ma item_instance_id lub stack_id z ilościami, właściciela, lokację, stan, ograniczenia i rewizję. Operacja ma operation_id, oczekiwane wersje, zmiany ilości, trwałości, pieniędzy, czasu i skutek dla szkicu. Podgląd nie zapisuje wydatków. Przy zatwierdzeniu ponownie odczytaj zasoby, sprawdź wersje, wykonaj całość atomowo i odeślij zapisany wynik przy powtórzeniu ID. Po awarii przed zatwierdzeniem zachowaj poprzedni stan. Po awarii po zatwierdzeniu odczytaj nowy stan bez powielania ruchów. Nie cofaj rozliczenia skoku z powodu błędu magazynu.

**Przykład pełnego przejścia.** Dzień 14 o 08.00, poziom F68, saldo 200, magazyn 39/40, w nim papier i porcja wosku 1/3. Torba 2/4 zawiera dwie porcje wosku oraz niesprawną linę. Dodatkowo wróciła zbywalna zapinka. Kwit depozytu jest chroniony. Postać ma buty o trwałości 25%. Wymagania demonstracyjnego wariantu to kwit, sprawna lina, arkusz, jedno wolne miejsce i doba na wizytę.

- „Rozładuj całość” domyka wosk do 3/3. Zapinka zajmuje ostatnie miejsce. Lina trafia do odbioru. Torba 0/4. „Zostaw zestaw” zachowałoby linę w torbie z ostrzeżeniem.
- Sprzedaż zapinki za 28 u Miedzianka daje 228. Odbierz linę i napraw ją oraz buty za 21. Pozostaje 207. Alternatywnie zachowaj zapinkę i zwolnij miejsce, pakując papier z magazynu. Sprzedaż nie jest wymagana.
- Drzemka do 12.00 daje F43. Po spakowaniu liny i papieru torba 2/4. Kwit pozostaje w sekcji umowy. Najwcześniejszy powrót dzień 15 o 12.00. Zostają dwie godziny zapasu. Sprawdzenie szkicu nadal nie uruchamia wizyty.

### 10. Kryteria odbioru

| ID | Próba i wynik |
|---|---|
| P01 | Wejście z raportu, Echa, restart i ponowne otwarcie pozostawiają jeden łup, jedną wypłatę i jeden zwrot. |
| P02 | Pełny magazyn zachowuje nadmiar. Odbiór po zwolnieniu miejsca działa raz, bez kupowania rozbudowy. |
| P03 | Wosk 1+2 zajmuje jeden stos. Sześć wytrychów zajmuje dwa miejsca. Różnych odmian nie łącz. |
| P04 | „Zostaw zestaw” nie odpina rezerwacji i nie uznaje rzeczy 0% za sprawną. Zmiana torby nie usuwa nadmiaru. |
| P05 | Sprzedaż zbiorcza pomija rzeczy chronione, depozyty i rzeczy ustawione jako ulubione. Dwuklik nie wypłaca drugi raz. |
| P06 | Sprawdź F 49/50, 74/75, 89/90, 100. F68 po 4/8/12 h daje 43/8/0. Przy 100 brak przymusowego snu. |
| P07 | Zapas 6 h po drzemce daje 2 h, po śnie −2 h. Powrót dokładnie na granicy jest legalny. Anulowanie nie zmienia daty. |
| P08 | Świt, wygasająca oferta, premia sypialni III i V, posiłek i zwiad nie duplikują efektów. |
| P09 | Sprawdź trwałość 0/1/25/26/49/50/51/100, limit serwisu zbiorczego IV i ceny 14+7=21. |
| P10 | Brak środków, zmiana wersji i dwuklik w warsztacie nie powodują częściowej opłaty ani podwójnego zużycia. |
| P11 | Osobne gałęzie i powtórzenie nie zawyżają ani nie zaniżają rezerwacji. Zestaw V nie kupuje braków samoczynnie. |
| P12 | Po schwytaniu nie można sprzedać utraconego łupu. Zamknięta umowa otwiera tablicę, aktywna właściwy etap. |
| P13 | Po samouczku sprawdź 120/130 złota bez innych premii, 1 wolny PU i wybór dalszego działania bez listu. |
| P14 | Przerwanie zapisu rozładunku, zakupu, naprawy i snu kończy się stanem sprzed albo po operacji. |
| P15 | Wariant bez środków i z pełną skrzynią daje drogę do bezpłatnej organizacji zasobów oraz odpoczynku. |
| P16 | PL/EN, duża czcionka, sterowanie bez gestów, czytnik, ograniczenie ruchu oraz brak sieci. |

**Zakres makiety HTML.** Cztery lokalne przykłady, skrzynia I, warsztat IV, sypialnia III. Działają filtry podzbioru rzeczy, zbiorczy i pojedynczy rozładunek, zachowanie zestawu, odbiór, przykładowy skup, naprawy, odpoczynek i wybór premii, ręczne pakowanie oraz podgląd wymagań. Przyjęto istniejącą ważną ofertę kupca tylko dla zbywalnej zapinki. Czas demonstracji jest ograniczony, po osiągnięciu 20.00 panel nie oferuje kolejnego odpoczynku w tym przykładzie. Szkic i tablica kończą się na podglądzie. Brak trwałego zapisu, całego katalogu, odtwarzania wszystkich zdarzeń kalendarza i integracji z Godot. Zmiana scenariusza lub odświeżenie resetuje przykład. P01–P16 dotyczą docelowej gry.
