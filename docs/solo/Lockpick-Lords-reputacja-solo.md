# Reputacja, rozgłos i konsekwencje porażki • solo

Priorytet 4. Wariant do wdrożenia i kalibracji dla gry offline po jednym zadaniu szkoleniowym. Bez kampanii i PvP. Podstawa to §2.7, §13.7 i §14.10–11 dokumentacji 2.4, [progresja](https://github.com/shivetay/ll/issues/33), [kalendarz](https://github.com/shivetay/ll/issues/7), [ekonomia](https://github.com/shivetay/ll/issues/35#issuecomment-7692917570) i [miasto](https://github.com/shivetay/ll/issues/36#issuecomment-7693933855). Poniższe rozstrzygnięcia rozbieżności są propozycją do testów w #68.

## 1. Co mierzymy

| Wartość | Zakres | Znaczenie |
|---|---|---|
| Reputacja gildii R | od 0, bez utraty nadwyżki ponad 3000 | Dostęp do ofert, usług i przedmiotów. Start 0. |
| Rozgłos H | 0–100 | Zainteresowanie władz. Start 0. Wpływa na ceny i trudność kolejnych działań. |
| Czujność | 0–100 dla danej lokacji w kontrakcie | Pamięć zdarzeń między wizytami. Próg 75 dotyczy tej lokacji, nie rozgłosu w całym mieście. |
| Alarm | Bieżąca wizyta | Wynik lokalny. Sam alarm nie powoduje drugiej kary finansowej. |
| Zaufanie | −100…100 na NPC | Zmiana tylko za konkretną decyzję, obietnicę lub warunek zlecenia. Nie obniżaj wszystkich relacji po porażce. |

Gildia może cenić znanego w całym mieście złodzieja. Wysokie R nie anuluje H. Kupno redukcji H nie kupuje reputacji. Poziom, zdobyte XP, wydane i wolne PU, odblokowane umiejętności i istniejące pomieszczenia pozostają po porażce.

## 2. Rangi i dostęp

| Ranga | Awans od R | Utrata poniżej R | Limit poziomu oferty | Przykładowy dostęp |
|---|---:|---:|---:|---|
| Pętak | 0 | — | 5 | Podstawy, tablica, warsztat |
| Kieszonkowiec | 100 | 85 | 5 | Pierwsze eliksiry i zlecenia na wydarzeniach |
| Włamywacz | 300 | 255 | 10 | Rzadki sprzęt i specjalistyczne narzędzia |
| Rabuś | 700 | 595 | 15 | Epicki sprzęt i zaawansowane usługi |
| Mistrz cienia | 1500 | 1275 | 22 | Piąta oferta i rozbudowane kontrakty |
| Legenda | 3000 | 2550 | 30 | Najtrudniejsze oferty i specjalny asortyment |

- Po każdej transakcji porównaj R z pełnymi progami awansu i z 85% progu dotychczasowej rangi. Równość chroni rangę. Przejdź wszystkie przekroczone progi. Zapisuj obecną i najwyższą zdobytą rangę. Samo R nie wystarcza do odtworzenia stanu.
- Pierwsze osiągnięcie każdej z pięciu wyższych rang daje po 1 PU, maksymalnie 5 w całej grze. Ponowny awans przywraca jedynie dostęp. Przykład 255 pozwala utrzymać Włamywacza, przy 254 następuje spadek, 299 jeszcze nie przywraca rangi.
- Zasada dotyczy nowych ofert i zakupów. Aktywne umowy oraz zarezerwowane usługi można dokończyć. Wymagany przedmiot lub usługa musi mieć zastępczą drogę dostępną po spadku. Nie usuwaj sprzętu, planów, dostępu do posiadanej kryjówki ani nagród w odbiorze. Na tablicy oznacz lub zastąp niedostępne oferty bez losowania całej puli przy wczytaniu.

## 3. Reputacja za wykonane zlecenie

K oznacza poziom kontraktu, L poziom bohatera. Podstawa B = 6 + 2K. Typ, poziom, limit rangi i ochrona nowicjusza są utrwalane przy przyjęciu. Bieżąca reputacja, portfel i rozgłos są odczytywane przy rozliczeniu. Przy kilku tagach stosuj jeden typ główny.

| Typ referencyjny | Mnożnik reputacji |
|---|---:|
| Skarbiec lub podrzucenie | 1,0 |
| Goście | 0,9 |
| Dokument | 1,2 |
| Wieloetapowe | 1,5 |

Pozostałe rodziny używają wartości z katalogu, przy braku wpisu 1,0 z ostrzeżeniem walidatora. Nagrodę za kontrakt wypłać raz, po domknięciu celów wymaganych. Udana wizyta pośrednia i ponowne otwarcie raportu nie dają dodatkowego R.

1. Jedna, dwie i trzy sakiewki dają współczynnik 0,8 / 1 / 1,2.
2. Dodaj 0,10 za wykonanie wymaganych wizyt bez wcześniejszego niepowodzenia i 0,10 za faktycznie zrealizowany warunek zatarcia śladów przy czujności poniżej 25. Obowiązkowe etapy nie są ponowieniami.
3. Dla jawnie oferowanego bonusu reputacji „bez zauważenia” dodaj 0,25 lub „bez alarmu” 0,15. Za ten sam rezultat tylko wyższa premia. Nie punktuj ponownie tego samego warunku w ocenie reputacji ani pod dwiema nazwami. Cele bez odrębnej premii wpływają na ocenę sakiewek.
4. Jeżeli L przewyższa limit rangi i K jest równy temu limitowi, dodaj 0,25 i zachowaj pełne XP oraz R. W pozostałych przypadkach przy K ≤ L−4 po premiach zostaje 50% R i XP. Złoto w obu przypadkach pozostaje na 60% dla K ≤ L−4.
5. Przyrost R = B × typ × min(1,50, suma współczynnika i premii) × współczynnik niskiego poziomu. Obliczaj na liczbach całkowitych o stałej precyzji. Dopiero końcowy dodatni wynik zaokrąglaj do najbliższej liczby, połówki w górę. Straty reputacji zaokrąglaj tak samo jako moduł, potem odejmij. R nie spada poniżej 0.

Przykład. K=10, dokument, 3 sakiewki, pierwsze podejście i bonus bez zauważenia. Wynik to 26 × 1,2 × min(1,50, 1,20 + 0,10 + 0,25) = 46,8, czyli +47 R. Na poziomie postaci 10 z limitem rangi 5 zwykła oferta K=5, dwie sakiewki i brak innych premii daje +20 R zamiast +8.

## 4. Rozgłos

| H po rozliczeniu | Stan | Zakupy w sklepie | Informator | Pozostałe efekty |
|---|---|---:|---:|---|
| 0–24 | Nieznany | ×1 | ×1 | Standard |
| 25–49 | Zauważony | ×1,10 | ×1,10 | Dodatkowa postać straży przy głównym wejściu na odpowiednich mapach |
| 50–74 | Poszukiwany | ×1,20 | ×2 | Poprzedni efekt i mnożnik rozpoznania przebrania ×1,25 |
| 75–100 | List gończy | ×1,30 | ×2 | Poprzednie utrudnienia, najwyżej 3 oferty, bez nowych pilnych zleceń |

- Efekty liczbowe w kolumnie zastępują poprzednią wartość. Koszt zakupu = cena bazowa × (1 − rabat do 20%) × jeden mnożnik, w górę. Przy cenie 100 i rabacie 10% na H=50 sklep pobiera 108, informator 180. Skup, grzywny i urzędowa redukcja nie otrzymują dopłaty. Przy H≥75 najpierw oblicz bonusy liczby ofert, potem ogranicz całość do 3. Aktywnej pilnej umowy nie anuluj.
- W rozmowach oznaczonych jako wrażliwe na rozgłos proponujemy −5 / −10 / −20 p.p. według trzech podwyższonych progów. Nie stosuj globalnej straty zaufania. Pokaż modyfikator przed decyzją. Darmowa informacja o stanie profilu oraz ścieżka powrotu pozostają dostępne.
- Utrudnienia nowej wizyty wyznacz przed zatwierdzeniem planu, sprawdź jego wykonalność i zamroź stan. Zmiana H powoduje odświeżenie prognozy przed rozpoczęciem. Nie modyfikuj rozpoczętej wizyty ani gotowego śladu.

### Spadek rozgłosu

Każde 1440 aktywnych minut (wizyta 1440, własny zwiad 720) usuwa 3 H. Przechowuj resztę 0–1439 minut. Pełne okresy zużywaj także przy H=0. Sen, pokój, czekanie i zmiana daty urządzenia nie redukują H. Zastępuje to dawną zasadę spadku za każdy świt zgodnie z LL-007.

- Zakończony sukces na co najmniej 2 sakiewki usuwa dodatkowe 8 H raz na kontrakt. Opcjonalny efekt „Zatarte ślady” z §14.11.2 może dać dalsze −5 tylko przy posiadaniu zdolności z tą właściwością i spełnieniu jej warunku. Nie przyznawaj go za samą nazwę celu. W wariancie bez wpisu w katalogu jest nieaktywny.
- W ratuszu Bernard obniża H o maksymalnie 20 za 30 × bieżący poziom bohatera. Pełna cena także przy H<20, wymagany jawny podgląd efektu i potwierdzenie. Przy H=0 lub braku środków nie pobieraj opłaty. Historię można sprawdzić bezpłatnie.
- Zsumuj wzrost i redukcje z tej samej transakcji, dopiero potem ogranicz do 0–100. Nie naliczaj −3 dwukrotnie za wizytę, która jednocześnie zamyka kontrakt.

## 5. Wynik wizyty a kontrakt

Raport pokazuje jedną z czterech ocen wizyty (udana, częściowa, ucieczka, schwytanie) oraz oddzielny stan kontraktu (aktywny, ukończony, nieudany, porzucony). Częściowy sukces z kompletem celów wymaganych kończy umowę z odpowiednią oceną. Sama część łupu bez wymaganego celu nie wystarcza do wypłaty kontraktowej. Poprawnie wykonany etap pośredni nie jest ucieczką bez celu.

| Wynik | Ubytek R z bazowego B | Wzrost H przed redukcją | Inne skutki |
|---|---:|---:|---|
| Pierwsze schwytanie | 50% | +20 | Grzywna i ryzyko konfiskaty. Przy czasie i wykonalnym planie można wrócić, lokalna czujność +40. |
| Drugie schwytanie w tej samej umowie | 50% | +20 | Nowa wizyta ma własną karę. Kontrakt kończy się. |
| Ucieczka bez celu, można ponowić | 0 | +5 | Zachowaj wyniesiony dozwolony łup, kontrakt aktywny. |
| Ucieczka kończąca umowę bez wymaganego celu | 25% | +5 | Zachowaj wyniesiony dozwolony łup. |
| Termin upłynął poza wizytą | 35% | +5 | Zamknij raz, bez doliczania wizyty. |
| Dobrowolne porzucenie | 35% | 0 | Brak nagrody i częściowych XP. Wyjątek dla oferty pomocowej. |
| Naruszenie obowiązkowego „bez śladów” | 40% | +10 | Przy czujności ≥75 w tej lokacji blokada użytego przebrania na 4320 minut świata. |

**Jedna przyczyna główna.** W ostatniej wizycie rozstrzygaj kolejno schwytanie, niespełniony twardy warunek, ukończenie wymaganych celów w terminie, ucieczkę bez celu, następnie pozostałe wygaśnięcia. Sprawdź najpierw możliwość kontynuacji. Przy schwytaniu na granicy terminu obciąż tylko za schwytanie. Jeśli pośredni etap został wykonany poprawnie, ale kontraktu nie ukończono przed wygaśnięciem, nalicz wyłącznie karę terminu. Inna umowa wygasająca równolegle ma własne rozliczenie.

W przypadku „bez śladów” pierwszeństwo ma §14.11.1 (40%). Wariant −15% z §13.7 nie jest drugą karą. Utrata opcjonalnej premii nie kończy umowy i nie daje odrębnej ujemnej reputacji. Ograniczenie przebrania dotyczy tej lokacji i użytego stroju. Nie usuwaj go z ekwipunku.

### Złoto, przedmioty i doświadczenie

1. Rozlicz faktyczne wydatki, oddaj niewydaną sakiewkę i zabezpiecz kwoty zarezerwowane przez inne transakcje. W to dostępne złoto przed grzywną, bez bieżącej nagrody, niesprzedanego łupu i przyszłych wpływów. Nie odliczaj wydatków ponownie.
2. Przy schwytaniu grzywna = floor(min(0,50 × (40 + 25K), 0,15 × W) × ochrona). Dla W=0 grzywna wynosi 0. Nie ma długu, ujemnego salda ani czekania na wykup. Grzywna jest całym kosztem wykupu.
3. Tracisz nieodłożony łup z tej wizyty. Zachowujesz wcześniejsze depozyty i wyposażenie. Zwykła konfiskata ma 30% szansy na jedną sztukę uprawnionego narzędzia z wizyty. Wyklucz ostatni wytrych, sprzęt stały, ulepszenia, rzeczy unikatowe, wypożyczone i zadaniowe. Wybór z posortowanej listy identyfikatorów, zapisany rzut i wynik. Pusta lista oznacza brak konfiskaty bez zastępczej opłaty. Zużytych materiałów nie przywracaj.
4. Przedmioty kontraktowe mają własny stan. Zwróć lub odtwórz niezbędny przedmiot przed kolejną dozwoloną próbą. Zakaz sprzedaży przed rozliczeniem i podwójnego pobrania łupu. Odzyskany łup możliwy do sprzedaży nie stanowi wypłaty od klienta.
5. Przy ostatecznej porażce XP = floor((30 + 12K) × typ XP × faktyczny udział zaliczonych etapów obowiązkowych × 0,25). Każdy etap tylko raz. Przy ponowieniu nie przyznawaj częściowych XP, a po sukcesie wypłać normalnie. Bez postępu i przy porzuceniu 0. Nie cofaj wcześniej zdobytego XP.

## 6. Ochrona i odzyskanie samodzielności

- Szkolenie u Borysa bez grzywny, konfiskaty, utraty R, wzrostu H i licznika porażek. Darmowe powtórzenie. Nagrody szkoleniowe tylko raz, zgodnie z #53. Nie przenosimy wyjątków z dawnej kampanii na wszystkie ręcznie napisane kontrakty.
- Pierwsze trzy przyjęte losowe kontrakty dostają stałą flagę ochrony. Zapisz ją na całe zlecenie, również po restarcie i ponowieniu. Samo przeglądanie, odświeżanie i samouczek nie zużywają puli. Porzucenie nie przywraca miejsca. Mnożnik 0,5 przed zaokrągleniem dotyczy kary R, dodatniego H i grzywny, ryzyko konfiskaty spada do 15%. Czas, F, czujność, łup i zużycie pozostają rzeczywiste. Premie nie są zmniejszane.
- Licz serię ostatecznie przegranych, rzeczywiście rozegranych kontraktów. Jedna zamknięta umowa daje najwyżej +1. Samo porzucenie i bezczynne wygaśnięcie nie zwiększają ani nie kasują serii. Wygaśnięcie po rozegranej wizycie liczy się. Ukończenie celu głównego resetuje serię również po utracie premii.
- Po pierwszej porażce raport pokazuje do trzech przyczyn, po drugiej jedną konkretną podpowiedź z dostępnej wiedzy. Po trzeciej zapewnij ofertę „Burzowa noc” o K = min(limit rangi, max(1, L−3)), bez kosztu wejścia, pilnego terminu i kary za porzucenie. Oferta zajmuje jeden ze zwykłych slotów, także na liście gończym. Nie znika wskutek odświeżenia, dopóki seria trwa. Premia pogodowa nie może uczynić oferty niewykonalną.
- Od czwartej zapewnij potrzebny bezzwrotnie zużywany zestaw szkoleniowy wyłącznie wewnątrz pomocowej wizyty, bez sprzedaży i przenoszenia. Od piątej Borys daje bezpłatną wskazówkę do tej oferty. Pomoc nie gwarantuje sukcesu, nie wypłaca gotówki i nie blokuje innych wyborów.
- Przy 0 złota, H=100, F=100 i najniższej randze ma istnieć dostępny wariant bez zakupu na każdym etapie. Zawsze zapewnij bezpłatny odpoczynek oraz przynajmniej jedną wykonalną zwykłą lub pomocową ofertę. Przy kolizji z wymaganiem oferty na limicie rangi zapewnij drugą w tym samym limicie slotów. Dostęp do ratusza pozostaje otwarty.

## 7. Prezentacja i trwałość

- Profil pokazuje R, nazwę rangi, próg awansu i utraty oraz H ze skutkami. Na najwyższej randze pokaż próg utrzymania. Kolor uzupełnij tekstem i ikoną. Dwa różne symbole dla gildii i listu gończego. W mieście cena z rozbiciem na bazę, rabat i podwyżkę. Stan kontaktu to osobne pole.
- Karta oferty pokazuje maksymalną grzywnę według aktualnego portfela, procent utraty R, wzrost H, warunek obowiązkowy, ochronę oraz możliwe ponowienie. Przed porzuceniem pokaż konkretne liczby i domyślną opcję powrotu.
- Raport rozdziela próbę i kontrakt. Pokaż wartości przed i po, faktycznie utracone rzeczy, stan umowy, pozostały czas i najbliższą czynność. Gdy nie ma dalszej próby, zaoferuj tablicę. Wskazówki nie ujawniają niepoznanych faktów.
- Identyfikator wizyty zabezpiecza łup, grzywnę, losowanie, aktywne minuty i F. Identyfikator zamknięcia kontraktu zabezpiecza wypłatę, XP, pomoc i serię. To samo zdarzenie nie może trafić do obu jako kara. Zapisz rozliczenie, ziarno, bieżącą i najwyższą rangę, liczniki, aktywne blokady i historię zmian atomowo przed ujawnieniem wyniku. Nie zdradzaj wyniku przez zmianę cen lub rangi podczas odliczania. Dozwolone zakupy w tle nie mogą naruszyć zarezerwowanych środków.
- W razie migracji zachowaj istniejące saldo i nagrody. Nie wnioskuj o dawnych wypłatach wyłącznie z R. Zapisz wersję reguł. Odtwarzanie, powrót z tła, brak sieci, awaria zapisu i ponowne odebranie raportu nie zmieniają wyniku.

## 8. Przypadki kontrolne

| Sytuacja | Oczekiwany wynik |
|---|---|
| K=10, W=375 po wydatkach 125 z 500, R=267 Włamywacz, H=40, końcowe schwytanie, połowa celu bazowego | Grzywna 56, portfel 319, strata łącznie 181, R=254 i spadek, H=57 po +20−3, 18 XP. |
| Ten sam przypadek z ochroną | Grzywna 28, portfel 347, R=260, ranga utrzymana, H=47, 15% ryzyka, 18 XP. |
| L=10, K=5, R=285 Kieszonkowiec, H=40, dwie sakiewki bez innych premii | R=305, Włamywacz, H=29. PU tylko jeżeli to pierwszy awans. |
| K=10, R=267, H=40, bazowy typ, 3 sakiewki, pełne premie | Limit +39 R, wynik 306. H=29 bez dodatkowej zdolności. |
| Pierwsze schwytanie z czasem, potem sukces | Kara pierwszej wizyty pozostaje. Jedna końcowa nagroda, brak premii za pierwszą próbę, zero częściowych XP. |
| Schwytanie i koniec terminu w tym samym rozliczeniu | Jedna grzywna, jedna strata 50% B, jeden wzrost H, jedna porażka. |
| H=100, 3 oferty, 0 złota | Wykonalne bezpłatne zlecenie. Siedem zwycięstw po 2 sakiewki i jednej wizycie bez innych zdarzeń obniża H do 23. |

Betę ocenić na podstawie liczby wizyt do zejścia poniżej 75 i 25 H, czasu odzyskania rangi, porzuceń po drugiej porażce, kosztu konfiskat i tempa awansu w porównaniu z #68. Proponowane kryteria bezwzględne to zero zablokowanych profili, ujemnych sald i podwójnych kar za jedną przyczynę.
