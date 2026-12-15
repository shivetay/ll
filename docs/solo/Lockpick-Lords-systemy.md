# Lockpick Lords • 22 mechaniki systemowe solo

Dokument dla projektantów, implementacji i QA. Kolejność 01–10 domyka reguły podstawowe, 11–22 opisuje proponowane rozszerzenia do osobnej kalibracji. Wszystkie działają w grze offline po jednym szkoleniu. Żadna aktywność miejska, pora roku ani próba mistrzowska nie stanowi bramki kampanii. Brak PvP, sezonów rankingowych, pobierania danych z sieci i przewijania świata przez zmianę daty telefonu.

**Status.** To specyfikacja i [uruchamialny model wybranych reguł](Lockpick-Lords-systemy.py). Obecny Godot ma minimalny profil i jeden lokalny zapis. Brak pełnego solvera, generatora i integracji gospodarki. Proponowane liczby, w szczególności okresy klimatu, ceny dynamiczne, punkty organizacji i cele po maksimum, wymagają prób w grze. Numer mechaniki nie jest numerem ekranu ani zgłoszenia.

Punkty odniesienia to [miasto i kryjówka](https://github.com/shivetay/ll/pull/82), [cykl umowy](https://github.com/shivetay/ll/pull/83), [postać](https://github.com/shivetay/ll/pull/84), [kontakty](https://github.com/shivetay/ll/pull/85), [budynki](https://github.com/shivetay/ll/pull/86) i [obsługa gry](https://github.com/shivetay/ll/pull/87). Przy rozbieżności ze starszym backlogiem przyjmujemy dziewięć ścieżek, „Tajemnicę zamkniętej skrzyni” i swobodny wybór kontraktów według [LL-003](https://github.com/shivetay/ll/issues/3) i [LL-053](https://github.com/shivetay/ll/issues/53).

**Oznaczenia.** L to poziom postaci, K poziom zlecenia, R reputacja gildii, H rozgłos, F zmęczenie, T zaufanie osoby. PU to punkty umiejętności. D1 zaczyna się o 05:00. Budżety w złocie przechowujemy jako liczby całkowite. Szansa 5–95% dotyczy testów losowych. Warunek dostępu sprawdzamy przed testem. Wszystkie niejawne wyniki pozostają poza interfejsem gracza do chwili ich ujawnienia.

# A. Podstawy

## 01. Aktywny kontrakt

**LL-038, 024, 025, 040.** W profilu istnieje najwyżej jedna główna umowa. Sprawa NPC, zamówienie i próba mogą czekać obok niej. Jeżeli wymagają osobnej rzeczywistej wizyty jako kontrakt, zajmują to samo miejsce. Powiązanie sprawy z celem bieżącej oferty nie mnoży wizyt.

| Stan | Zdarzenie i kontrola | Trwały skutek |
|---|---|---|
| Oferta | Przyjmij po kontroli wersji tablicy, wolnego miejsca, terminu i wykonalności | Zamroź K, L, limit rangi, mnożniki, typ, mapę, cele, ochronę, regulamin i termin. |
| Przygotowanie | Zwiad, rozmowa, wyposażenie, próba | Oddziel koszt zwiadu od darmowego szkicu. Zapisz wiedzę i rezerwacje. Nieważna prognoza wymaga ponownego sprawdzenia. |
| Zatwierdzony plan | Sprawdź rewizje, udźwig, czas wyjścia, koszty, zwrot własności | Zapisz ID wizyty, ziarno, stan świata, plan, aktywne efekty i rezerwacje. Kolejny dotyk czeka na wynik tego ID. |
| Rozstrzygnięcie | Symulacja na migawce | Utrwal ślad, wiedzę, rzeczy, zegar, skutki wizyty i ewentualne zamknięcie w jednej operacji. |
| Licznik i raport | Po zapisaniu wyniku odlicz czas prezentacji | Nie ujawniaj wyniku wcześniej. Raport odczytuje stan. Dalsza wizyta wymaga nowego ID. |
| Dalszy etap | Pozostał osiągalny cel i czas | Zachowaj stan miejsca, depozyty, czujność, klucze i terminy. Otwórz przygotowania tej samej umowy. |
| Zamknięta | Sukces, ostateczna porażka, wygaśnięcie albo porzucenie | Zwolnij rezerwacje, odnotuj zwrot, nadaj prawa do odbioru, odśwież tablicę raz. |

**Przykład.** „Sygnatura cechu” K4 ma dwie wagi po 50%. Po potwierdzeniu sygnatury zapisz 50%, bez połowy wypłaty. Przy dostarczeniu odpisu w chwili terminu uznaj sukces. Utrata dodatkowej pieczęci usuwa wyłącznie powiązaną premię. Przy terminalnej porażce po pierwszym kroku typ XP ×1 daje floor(78 × 0,5 × 0,25) = 9 XP. Przy dobrowolnym porzuceniu 0 XP i strata 5 R przed ochroną. W trakcie licznika wycofanie zablokowane.

**Odbiór.** Dwa wejścia z poczty i raportu dają jedno zamknięcie, jedną rotację i jedną wypłatę. Nieudana próba pośrednia nie kończy serii całych umów. Szczegóły w [raporcie](Lockpick-Lords-raport-i-powtorka.md) i [rozliczeniu](Lockpick-Lords-reputacja-solo.md).

## 02. Zapis, odczyt i migracja

**LL-015, 006, 066.** Obecne slot_0.json, plik tymczasowy, kopia oraz SHA-256 pozostają punktem wyjścia. Trzy lokalne miejsca z projektu widoku 46 są rozszerzeniem. Nazwa bohatera pozostaje etykietą. Nie identyfikuj nią plików.

| Zakres | Minimalne dane do odtworzenia |
|---|---|
| Instalacja | Język, oprawa, dostępność, prywatność, ostatni identyfikator profilu. Odmowa działa przed uruchomieniem usług. |
| Nagłówek | Wersja schematu, profilu, treści, generatora i symulacji, ID postaci, rewizja, suma, ostatni numer operacji. |
| Bohater i gospodarka | XP całkowite, historia PU i rang, F, H, portfel, rezerwacje, egzemplarze, pochodzenie partii, efekty, pomieszczenia, ogród, badania, dekoracje. |
| Świat | Minuty, ziarna i stany strumieni, dzielnice, organizacje, NPC, relacje, obietnice, pogoda, ceny, rotacje, wydarzenia i oferty. |
| Zlecenia | Etapy, terminy, obiekty, wiedza z ważnością, szkic, próby, migawka wejścia, wynik, prawa do odbioru i ślad. |
| Pozostałe | Samouczek, skrzynka, osiągnięcia, kolekcje, zamówienia, odebrane nagrody oraz identyfikatory ponowień. |

1. Przeczytaj nagłówek, sprawdź wersję, strukturę, sumę, ID i referencje. Brak obu zapisów nowej postaci prowadzi do kreatora. Pusty profil techniczny nie jest ukończonym bohaterem.
2. Starszą obsługiwaną wersję przepisuj krokami na kopii roboczej. Dla wcześniejszego profilu bez organizacji dodaj neutralne wartości, klimat wyprowadź z zapisanych minut. Nie przyznawaj historycznych nagród na podstawie samego poziomu. Brak dowodu uprawnienia oznacz do naprawy. Nowszy nieobsługiwany format pozostaw bez zmian.
3. Zapisz zależne pliki pod nową rewizją, następnie tymczasowy dokument wskazujący komplet. Opróżnij bufor, zweryfikuj odczyt, zachowaj poprzedni dobry komplet i podmień wskaźnik wersji. Usuń nieużywane pliki dopiero po weryfikacji. Nie zastępuj kopii uszkodzonym głównym plikiem.
4. Odzyskaj tylko pełną zgodną rewizję. Pokaż różnicę etapu. Brak miejsca zatrzymuje zatwierdzanie nowych kosztów. Jeśli obie kopie są błędne, odizoluj profil i udostępnij pozostałe. Znacznik świadomego usunięcia ma pierwszeństwo przed odzyskiem.
5. Szkic po 2 s bez edycji i przy wyjściu, operacje gospodarcze od razu. Przy odczycie starszej powtórki bez zgodnego odtwarzacza pokaż raport. Zachowaj ostatnie 10 śladów bez uzależniania salda od ich istnienia.

**Odbiór.** Przerwij przed zapisem roboczym, po nim, przy utrwalaniu kopii i przy podmianie. Po restarcie cały stan pochodzi z jednej rewizji. Migracja wykonana dwukrotnie nie daje nowych PU ani drugiego pakietu.

## 03. Zamknięcie aplikacji i powrót

**LL-007, 024, 052, 066.** Świat używa minut, [symulacja](Lockpick-Lords-symulacja-skoku.md) tików sekundowych, prezentacja rzeczywistych sekund monotonicznych. Czas telefonu nie odnawia usług, ogrodu ani terminu. Odliczanie dotyczy wyłącznie gotowego wyniku.

| Ostatni trwały stan | Po powrocie |
|---|---|
| Edycja | Odtwórz zgodny szkic i wybór. Wymuś ponowną prognozę po zmianie wersji zasobów. |
| Plan zatwierdzony bez wyniku | Wznów to samo obliczenie z pierwotnego ziarna. Brak zgodnej wersji wymaga odzyskania zgodnego stanu, bez losowania zastępczego i kary za błąd danych. |
| Wynik z licznikiem | Czas = ogranicz(10 + 3 × minuty planu, 30, 180) sekund. Po 42 s z planu 20 min zostaje 28 s. Gdy nie można wiarygodnie zmierzyć przerwy, otwórz zapisany raport. |
| Raport gotowy | Jeden wpis skrzynki na wizytę. Powrót i odczyt powiadomienia korzystają z tego samego wyniku. |
| Trening | Wznów zapisany postęp i pozostały czas według zasad sali. Brak wiarygodnego pomiaru zachowuje ostatni punkt treningu, bez fikcyjnego awansu świata. |
| Zatwierdzony zakup, odbiór lub usunięcie | Sprawdź ID operacji i dokończ brakujący krok lub odczytaj rezultat. |

Podczas licznika blokuj zmianę minut, drugi skok, porzucenie i modyfikację zarezerwowanego sprzętu. Zakupy dostępne w tle korzystają tylko z wolnych zasobów i wcześniejszego jawnego salda. Jeśli wydatek ujawniłby ukryty wynik lub kolidował z rozliczeniem, odłóż go do raportu. Wyłączenie alertów nie kasuje raportu. Testuj restart urządzenia, cofnięcie daty, podwójne otwarcie i przywrócenie z tła w sekundzie końca.

## 04. Stan postaci i kolejność efektów

**LL-033, 017, 022, 039.** Przechowuj źródła, wynik wyliczaj z bieżącej migawki. Każdy efekt określa ID źródła, parametr, jednostkę, zakres kart, warunek, grupę łączenia, początek, koniec i moment zużycia.

1. Zbierz pochodzenie, nabyte stopnie, aktywne synergie, posiadany i sprawny sprzęt, postawę, formę, wypoczynek, mikstury, F i warunki miejsca. Wymóg dostępu przed testem.
2. Usuń powtórzenia tej samej instancji. Dla wykluczających się efektów wymagaj wyboru przed wydaniem dawki. W grupie „najsilniejszy” zachowaj największą korzyść, przy remisie niższe ID. Kara z innego źródła pozostaje.
3. Sumuj dodatki w jednostkach parametru. Punkty procentowe poprawiają szansę, procenty względne modyfikują wartość. Zastosuj mnożniki według grup i limit końcowy. Przechowuj dokładność do tysięcznych, zaokrąglaj czas w górę raz do tiku.
4. Dla działania fizycznego progi F 50/75/90 dają −3/−6/−10 p.p. i +5/10/15% czasu. Siła V zmniejsza te kary o połowę. F nie wydłuża dialogu i czekania. Przyrost F ogranicza redukcja 50%. Akcja bez testu nie losuje.
5. Zamroź efekty na starcie karty. Ciągłą dostępność celu sprawdzaj aż do końca. Próba nie zużywa formy. Rzeczywista wizyta zużywa przypisane jednorazowe premie również przy porażce. Raport odtwarza składniki z chwili użycia.

**Próby graniczne.** Baza 67%, forma +6, F52 daje 70%, bez formy 64%. Fizyczne 101 s przy F52 daje 107 s. Redukcja hałasu 61% przy limicie 55% pokazuje nadmiar 6 p.p. Zmiana stroju odświeża prognozę. Wygaszenie premii po starcie nie zmienia poprzedniej karty. Zobacz [karty](Lockpick-Lords-karty-akcji.md) oraz [kondycję](Lockpick-Lords-czas-solo.md).

## 05. Współdziałanie systemów

**LL-015, 023, 034, 035, 040.** Jedna operacja ma ID, profil, wersje wejścia, oczekiwany koszt, zmiany i zapisany wynik. Powtórzenie tego samego żądania zwraca poprzedni wynik. To samo ID z inną treścią odrzuć. Nowy zakup na starej wycenie wymaga ponownego potwierdzenia.

| Właściciel | Reguła | Przykład konfliktu |
|---|---|---|
| Portfel | Dostępne = saldo − aktywne rezerwacje. Zarezerwuj największy koszt jednej wykonalnej drogi, w tym ponowienia na tej drodze. | Przy 200 i alternatywach 10/20 wolne 180. Wydanie 10 i zwolnienie reszty daje 190. |
| Magazyn | Jedna instancja ma jedno miejsce i właściciela. Rezerwacja wyklucza skup, przeróbkę, prezent i inne zamówienie. | Pełny schowek zachowuje prawo odbioru. Odbiór po zwolnieniu miejsca nie powtarza opłaty. |
| Świat | Cele w danej minucie, potem wygaśnięcia, świt, tydzień, klimat i wydarzenia. Rozpatrz wszystkie przekroczone granice. | Zwrot atlasu dokładnie w terminie zwalnia kaucję. Minuta później przepada wyłącznie kaucja. |
| Wiedza | ID faktu, obiektu, źródła, dokładność, chwila obserwacji, ważność. Ten sam dowód raz. | Dwa przedruki pogłoski nie potwierdzają informacji. Po terminie zachowaj historię bez premii. |
| Relacje | Jedno ID osoby w różnych budynkach. T, wpływy organizacji, R i H oddzielnie. | Zapłata w ratuszu zmienia H i przyszłe wyceny, nie usuwa wspomnień NPC. |

Rozróżniaj minuty, rozegrane zamknięcia i sukcesy. Po sukcesie lub rzeczywistej końcowej porażce raz przesuń wzrost, budowę i przysługi. Co 3 takie umowy rotacja dostawy, co 5 dzień targowy od następnego świtu. Po pięciu sukcesach osobna oferta Giełdy. Próba, porzucenie, oczekiwanie i bezczynne wygaśnięcie nie zasilają tych liczników. Rozliczenie etapów jednej sprawy nie daje kilku postępów. Reguły szczegółowe w [magazynie](Lockpick-Lords-magazyn.md) i [powrocie](Lockpick-Lords-powrot.md).

## 06. Gwarancja dostępnego zlecenia

**LL-041, 042, 054.** Po szkoleniu i po każdym zamknięciu sprawdzaj [tablicę](Lockpick-Lords-generator-zlecen.md). Rangi od 0/100/300/700/1500/3000 mają limity K 5/5/10/15/22/30. Utrata poniżej 85% progu. Każde proponowane K ogranicz do 1…limitu.

- Miejsce 1 to jedna wizyta bez obowiązkowych zakupów na L−2 albo pomoc z 07. Przy F100 wolno skorzystać z darmowego odpoczynku przed przyjęciem. Sprawdź dostępność po odpoczynku.
- Miejsce 2 to L. Przy L ponad limitem wymagana odrębna osiągalna umowa na limicie bez zakupów, również gdy obie pierwsze karty mają takie samo K.
- Miejsce 3 zmienia cel lub metodę. Czwarte daje L+2 albo L+3. Dodatkowe miejsca za Mistrza cienia i gabinet II. H≥75 ogranicza całość do trzech i wyłącza nowe pilne.
- Kandydat musi być osiągalny z bieżącą wiedzą albo legalnym pozyskaniem faktów, przy faktycznym budżecie i wolnych przedmiotach. Nie zakładaj konkretnego pochodzenia, inwestycji w pokój, aktywnej frakcji ani płatnego resetu.
- W razie kolizji usuń opcjonalny modyfikator, poluzuj historię powtórek według generatora, użyj zweryfikowanej rezerwy. Nie obniżaj wymagań wykonalności. Awaria odświeżenia zachowuje ważny zestaw i nie pobiera opłaty. Powrót z menu nie generuje nowych kart.

**Odbiór.** L10, limit 5, H100, gabinet II, pięć porażek. Pozycje 1 i 2 mają K5 i różne cele. Trzecia zwykła, brak czwartej i brak przymusu wydatku. Filtr „pilne” pokazuje pusty wynik z możliwością wyczyszczenia.

## 07. Odzyskanie płynności

**LL-035, 040, 068.** Kontroluj niezależnie brak środków i serię porażek. Już przy zerowym saldzie bez przegranych ma istnieć wariant bez zakupu. Kryjówka pozwala odpocząć za 0 przez 720 minut do F0. Pokaż ofertę z kosztem wejścia 0 i sposobem zdobycia obowiązkowego przedmiotu. Gdy torba pełna, udostępnij bezpłatne odłożenie rzeczy lub wybierz wariant bez fizycznego łupu.

| Seria końcowych porażek | Dostępna pomoc |
|---|---|
| 1 / 2 | Do trzech przyczyn, następnie konkretna wskazówka oparta na wiedzy gracza. |
| 3 | „Burzowa noc” na L−3 z limitem rangi. Bez pilności, kary za wycofanie i opłaty wejścia. Zachowaj przy odświeżeniu. |
| 4 | Niezbywalny zestaw szkoleniowy wyłącznie na wizytę pomocową. Po wyjściu nie pozostaje w magazynie. |
| 5 i więcej | Borys daje bezpłatną wskazówkę. Nie powtarzaj nagrody za jej odczyt. |

Serię zeruje wykonanie celu głównego. Porzucenie ani wygaśnięcie bez gry jej nie zmienia. Wygaśnięcie po rozegraniu liczy się jako końcowa porażka. Trzy pierwsze przyjęte losowe umowy mają ochronę przez wszystkie ponowienia. Mnożnik 0,5 dla strat R, dodatniego H i grzywny, 15% ryzyka konfiskaty. Nie konfiskuj ostatniego wytrycha, rzeczy klienta i podstawowego trwałego sprzętu.

**Test wyjścia.** L10 z limitem 5, złoto 0, F100, H100, sprzęt zużyty. Bezpłatny odpoczynek, potem zwykła druga karta K5, typ bazowy i dwie sakiewki bez dodatkowych premii. Po sukcesie 99 złota, 90 XP, 20 R. Grzywna przy zerze dostępnych środków wynosi 0. Pomoc sama nie wypłaca pieniędzy.

## 08. Balans długoterminowy

**LL-033, 040, 068.** [Progresja](Lockpick-Lords-progresja-solo.md) od L1 do L30 wymaga 28 204 XP. L1 kosztuje 100, potem 3/4/5 razy (30 + 12L) na zakresach 2–5/6–15/16–29. Nadwyżka przechodzi przez kolejne progi. Razem 29 PU za awanse, 6 za wielokrotności pięciu i 5 za pierwsze awanse rangi. Pełne drzewo kosztuje 117 PU. Nie zakładaj wszystkich zdolności jednocześnie.

Model startuje po szkoleniu z L2, R0. Zawsze wybiera K = min(L, limit rangi), podstawowy typ, dwie sakiewki, bez premii zachowania i kosztów. Sukces daje 40 + 25K złota, 30 + 12K XP, 6 + 2K R przed korektami. Przy K≤L−4 zostaje 60% złota, 50% XP i R. Jeżeli L przewyższa limit, a K jest na limicie, pomoc zachowuje pełne XP i zwiększa mnożnik R o 0,25. Obniżka złota zostaje. Porażka co N prób oznacza schwytanie po połowie celu, 1/8 bazowego XP w dół i stratę połowy bazowego R z ochroną pierwszych trzech umów. Uwzględnij utrzymanie rangi.

| Pomoc rangi | Porażka | L5 | L10 | L15 | L20 | L25 | L30 |
|---|---|---:|---:|---:|---:|---:|---:|
| Tak | Nigdy | 9 | 30 | 50 | 74 | 100 | 125 |
| Tak | Co 5 | 11 | 37 | 62 | 92 | 123 | 153 |
| Tak | Co 3 | 13 | 44 | 74 | 110 | 146 | 182 |
| Nie | Nigdy | 9 | 30 | 50 | 75 | 100 | 125 |
| Nie | Co 5 | 11 | 37 | 63 | 93 | 124 | 156 |
| Nie | Co 3 | 13 | 46 | 79 | 124 | 170 | 244 |

**Wniosek.** Przy porażce co 5 prób 153 mieści się w roboczym celu 140–165. Przy porażce co 3 próby pomoc skraca ścieżkę o 62 zamknięcia. Zachowaj ją do testów. Ten model celowo pomija decyzje gracza, wyposażenie, trening, H i atrakcyjność alternatywnych specjalizacji. Nie wyprowadza z wyników czasu rzeczywistej sesji.

**Plan kalibracji.** Porównaj dziewięć specjalizacji oraz profil mieszany na tych samych mapach, z wyrównanym kosztem PU, wyposażenia i wiedzy, dla każdego pochodzenia. Na progach tabeli zbieraj medianę i 90. percentyl liczby umów, czasu planowania, złota netto po wydatkach, serii strat i udziału ofert na limicie. Proponowany sygnał do analizy to ponad 15% różnicy mediany zysku na minutę między specjalizacjami przez dwa progi. Najpierw porównaj dostępność pasujących zadań, dopiero potem ceny. Przy pełnej wiedzy testuj błąd prognozy ≤5 p.p. na odrębnej próbie oraz ułożenie 8–12 kroków do 90 s przez nowego testera.

## 09. Walidacja generatorów

**LL-029, 030, 041, 042, 054.** [Generator map](Lockpick-Lords-generator-map.md) i ofert mają wspólny budżet ośmiu kandydatów na pozycję. Wersjonowane strumienie PCG32 rozdzielają układ, obiekty, mieszkańców, wiedzę, pogodę i dekoracje. Sortowanie po trwałych ID. Zmiana dekoracji nie zmienia celu.

1. Skontroluj schemat typu i zakres K. Sprawdź złącza prefabów, ciągłość przejść, cel, drogę powrotną, pojemność i brak cyklu zależności klucz–wejście. Wagi obowiązkowe dają 100%.
2. Uruchom kalendarz z pogodą i zastępstwami. Sprawdź dostępne źródła wiedzy, zdobycie dowodów, wszystkie niezbędne wizyty, opłaty, zwroty, wolne miejsca i terminy. Wyjście przed zamknięciem lokacji, rozliczenie umowy do terminu włącznie.
3. Szukaj do pięciu metod, do 30 kroków i trzech kart z testem w planie walidacyjnym. Inna godzina tej samej drogi nie stanowi odrębnej metody. Wymagaj max(1, 4−floor(K/10)) metod, każda co najmniej 23 sukcesy pełnego przebiegu na 32 próby. Niezależnie utrzymaj co najmniej dwa sprawdzone podejścia na lokalizację w ręcznej puli 10–12 miejsc i około 30 umów.
4. Odseparuj pełny świat walidatora od stanu wiedzy gracza. Sprawdź też dodatki łącznie. Trudność docelowa 10 + 6K z tolerancją ±10%. Odrzuć kandydatów poza pasmem. Nie sumuj 12 i 11 sukcesów różnych planów.
5. Wynik OK wymaga dowodu. SEARCH_LIMIT znaczy wyczerpany budżet, NO_PLAN brak wystarczających dróg po pełnym sprawdzeniu. Rozróżnij też brak wiedzy, koszt, termin, niespójny bank i błąd połączenia. W interfejsie nie pokazuj ukrytej przyczyny.

Po ośmiu odrzuceniach użyj lokalnego banku, minimum 200 sprawdzonych ziaren na wspieraną kombinację typu, K i szablonu. Ponownie sprawdź wersję oraz profil. Przy uszkodzeniu banku skorzystaj z minimalnej puli ratunkowej, bez dziewiątej próby. CI odtwarza wszystkie wpisy i porównuje pierwszy rozbieżny tik na obu architekturach. Raport zawiera wersje, ziarno, skrót świata, czasy, koszty, metodę i liczbę sukcesów. W modelu sprawdzamy jedynie klasyfikację dostarczonych wyników.

## 10. Jedna pełna ścieżka szkoleniowa

**LL-053, 033, 040.** „Tajemnica zamkniętej skrzyni”. Noc 1, 21:00, F0. Bez wymagań finansowych, specjalizacji, odliczanego terminu i kar. Każdy punkt wznowienia zawiera ID lekcji, efekt, wybór i następny krok.

| Etap | Czynność i informacja zwrotna | Odzyskanie |
|---|---|---|
| Kreator | Zatwierdź imię i pochodzenie. 120 złota, potomek kupca +35. | Jedno nadanie pakietu. |
| Tawerna | Borys słyszy stukanie. Przyjmij ustalenie źródła. | Zostaje jedna umowa, bez następnego listu. |
| Obserwacja | Oznacz skrzynię i kota. Wyjaśnij mgłę i różnicę między plotką i potwierdzeniem. | Podpowiedź wskazuje brakujący znacznik bez opłaty. |
| Pakowanie | Weź szkoleniowy zestaw i pokaż wolne miejsce. | Odtwórz użyczenie, bez sprzedaży i ponownej kopii. |
| Plan | Wybierz drogę, dodaj czekanie lub rusz od razu. Omów hałas i powrót. | Lista kroków dostępna zamiast przeciągania. |
| Próba | Obejrzyj skutek ruchu, przypisz plan B do kroku i popraw szkic. | Brak kosztu i nowych faktów z nieznanego świata. |
| Wykonanie | Utrwal plan i wynik. W skrzyni znajduje się mechaniczny dzięcioł. | Błąd pozwala wrócić do planera bez kary i utraty zestawu. Obudzony kot usuwa tylko premię. |
| Raport | Zwróć zestaw i rozlicz cel. Pokaż różnicę między próbą i wykonaniem. | To samo ID nagrody po restarcie i odczycie skrzynki. |
| Kryjówka | Swobodny wybór tablicy, miasta albo ćwiczeń. | Noc 1 o 21:00, F0. Brak kolejnego obowiązkowego kroku. |

Złoto +65 i dodatkowo 10 za sen kota. Bez wydatków 185/195 lub 220/230 u potomka kupca. 42 XP za zadanie i 58 za pierwsze szkolenie dają poziom 2, 1 PU i 0/162 XP. Powtórki na odizolowanej kopii nie zmieniają profilu. Sprawdź oba cele dla każdego pochodzenia, odtworzenie po każdym etapie i ponowienie przed wypłatą.

# B. Rozszerzenia do kalibracji

Poniższe parametry rozwijają dotychczasowe mechaniki. Można je testować oddzielnie. Wyłączenie nowej reguły zatrzymuje jej nowe oferty. Zachowaj warunki już przyjętych zobowiązań, opłacone rzeczy i wpisy w kolekcjach. Nowa gra bez rozszerzeń nadal musi przejść testy 01–10.

## 11. Frakcje i organizacje

**LL-033, 036, 038.** Organizacja ma wpływ od −100 do 100, początkowo 0. To stosunek grupy do postaci. R nadal wyznacza rangę gildii, T odpowiada za osobę. Nie przeliczaj automatycznie żadnego z tych wskaźników na pozostałe.

| Organizacja | Przykład czynności | Korzyść przy +40 / +80 |
|---|---|---|
| Kupcy | Zrealizuj zamówienie w terminie | Zapowiedź kategorii dostawy / wybór kategorii zamówienia |
| Rzemieślnicy | Przekaż własny wyrób | Podgląd schematu / alternatywna oferta wzoru |
| Szlachta | Oddaj kronikę rodu | Kontakt na przyjęciu / zaproszenie na edycję |
| Gildia | Dotrzymaj wybranego warunku dyskrecji | Wgląd w typ okazji / wybór jednego z dwóch wariantów dodatkowych |
| Mieszkańcy | Pomóż w przytułku | Wskazówka lokalna / wygląd szyldu kryjówki |

Za oznaczoną pomoc +5, ważny wybór +10, jawne niedotrzymanie −10. Konflikt może dać drugiej stronie −5 wyłącznie po zapowiedzi w decyzji. Jedno źródło raz na edycję, maksymalnie +10 za powtarzalną pomoc na organizację w tygodniu. Przy −40 ogranicz prywatne propozycje, przy −80 zostaw też bezpłatną sprawę pojednawczą +15 raz na cykl dostaw. Publiczne usługi i ratunkowa karta pozostają dostępne. Po utracie progu zawieś nowe przywileje. Przykład 98 + 5 = 100, drugi odczyt raportu daje 0.

## 12. Dynamiczne wydarzenia miasta

**LL-007, 009, 036, 054.** Co świt utwórz plan edycji z ID, dzielnicą, początkiem, końcem, miejscami, wymaganiami, zastępstwem i skutkiem. Stałe wydarzenia z [kalendarza](Lockpick-Lords-czas-solo.md) mają pierwszeństwo. Na dzielnicę maksymalnie jedno opcjonalne zdarzenie dziennie. Proponowana szansa 25%, bez powtórki tego samego typu przez dwa dni. Zachowaj wylosowany wariant.

| Zdarzenie | Okno | Zmiana i droga zastępcza |
|---|---|---|
| Przyjazd iluminatora | 08–17 | Oferta księgi i spotkanie. Przy deszczu rozmowa w bibliotece. |
| Naprawa mostu | 08–12 | Inne dojście do targu. Gdy usuwa jedyną drogę do celu, pomiń zdarzenie. |
| Kiermasz rzemiosła | 12–17 | Popyt na tkaniny +5 punktów indeksu, warsztat zachowuje podstawowy cennik usług. |
| Wieczór darczyńców | 17–21 | Jedno zadanie pomocy i wpis mieszkańców. Bez opłaty za dostęp. |

Zapowiedź w gazecie, przypięcie w kalendarzu, aktywacja na mapie, archiwum po końcu. Przeniesienie celu objętego umową wymaga osiągalnej alternatywy i aktualizacji wiedzy. W razie braku alternatywy anuluj opcjonalną zmianę świata. Wizyta 08:00 jest w oknie mostu, o 12:00 już poza nim. Zapis przy przeskoku przez kilka dni obsłuży każdą edycję raz.

## 13. Pory roku

**LL-007, 034, 036.** Cztery pory po 28 dni. Numer pory = floor((D−1)/28) modulo 4. Rok trwa 112 dni świata. Wiosna D1–28, lato 29–56, jesień 57–84, zima 85–112. Nowa pora od 05:00. Świat offline nie śledzi daty telefonu. To cykl przyrody bez resetowania postępów.

- Wiosna • mokry bruk, kiermasz nasion, większy udział dni z opadami niż latem.
- Lato • suche płótna i jasne dziedzińce, częstsze przejaśnienia, spotkania na placu.
- Jesień • liście w rynsztokach, jarmark zbiorów i częstsze mgły.
- Zima • szron i osłonięte stragany, spotkania w gospodach, wyższy udział chłodu.

Przed zmianą pokaż siedmiodniową prognozę i upływające oferty. Wpływ na produkcję przechodzi przez pogodę i znaki ogrodu, bez drugiego mnożnika plonu. Każdy gatunek wymagany do podstawowej receptury pozostaje dostępny przez cały rok. Przy D28 04:59 nadal wiosna, kolejny świt D29 to lato. D113 wraca wiosna z innym ID roku.

## 14. Dynamiczna pogoda

**LL-007, 009, 034, 041.** Jeden rekord na dzień i miasto. Wyprowadź osobny strumień z wersji, ziarna profilu i bezwzględnego D. Los całkowity 0–99 wybiera pierwszy skumulowany próg przekraczający los. Kolejność jak w tabeli.

| Pora | Deszcz | Przejaśnienia | Mgła | Chłód |
|---|---:|---:|---:|---:|
| Wiosna | 35 | 40 | 20 | 5 |
| Lato | 20 | 60 | 15 | 5 |
| Jesień | 35 | 20 | 35 | 10 |
| Zima | 15 | 15 | 20 | 50 |

Deszcz przesuwa rozmowy pod dach. Przejaśnienia przywracają wariant plenerowy. Mgła może zmienić dostępność obserwacji w oznaczonym szablonie. Chłód przenosi opcjonalny dyżur do sieni. Wyłącznie zweryfikowany modyfikator zmienia mechanikę wizyty. Na K1–5 klimat pozostaje wizualny dla kontraktu poza pomocą. Prognoza nie ujawnia nieznanych harmonogramów.

[Ogród](Lockpick-Lords-ogrod.md) używa pogody z chwili dojrzenia. Deszcz pasuje do ziół łąkowych i Srebrnolistu, przejaśnienia do ziół i orchidei, mgła do Nocnicy i Księżycowego kwiatu, chłód do Srebrnolistu i Kwiatu pięciu esencji. Pogoda, pielęgnacja, odmiana lub faza razem dają maksymalnie dwa znaki. Odbiór po zmianie pogody nie losuje ponownie. Nieznany wpis jest neutralny i trafia do raportu walidacji.

## 15. Popyt i podaż

**LL-035, 036, 068.** Pilotaż dla zwykłych materiałów i wyrobów użytkowych. Wyłącz łup z wizyt, usługi publiczne, ceny ratunkowe, kaucje, misje, przedmioty unikatowe i zamówienia o ustalonej cenie. Jedna tabela na kategorię w mieście. Przed zakupem pokazuj bazę, indeks, relację, H i wynik.

Po rotacji co 3 rozegrane umowy policz braki i nadwyżki z zakończonych dostaw świata oraz zdarzeń dzielnic. Każde źródło raz, każda suma 0–3. Zwykłe kupowanie i sprzedaż przez gracza nie sterują wskaźnikiem. Dla kategorii indeks = ogranicz(100 + 5 × (braki − nadwyżki) + wydarzenie, 85, 115). Wydarzenie daje −5, 0 lub +5. Przy kolizji stosuj wyłącznie wcześniej zapowiedziany efekt. Po zakończeniu wydarzenia wróć do indeksu dostawy. Utrwal wycenę opłaconej rezerwacji i koszt pozostały do zapłaty.

- Kupno sztuki = sufit(baza × indeks/100 × (1 − rabat) × narzut H). Łączny rabat ≤20%, narzut zwykłego sklepu 1/1,1/1,2/1,3. Dla 100, indeksu 110, rabatu 25% przed limitem i H55 wynik 106.
- Skup towaru = podłoga(baza × indeks/100 × stawka × pozostała trwałość × (1 + premie)). Materiał 40%, użytkowy 25%, premia względna do 25%. Zakupiony materiał zachowuje pochodzenie po podziale. Nie wolno przeklasyfikować go na odzyskany łup.
- Najtańszy zakup za 68% bazy jest droższy od maksymalnego skupu za 57,5%. Dla baz 1–10 000 sprawdza to model. Kontrola dotyczy bezpośredniej odsprzedaży. Osobno w CI sprawdź zamknięte cykle receptur, demontażu i wymiany, uwzględniając odpad i koszt. Przy zmianie indeksu ponownie wyceń niepotwierdzony koszyk.

## 16. Targowanie się

**LL-033, 035, 036.** Zgodnie z [rynkiem](Lockpick-Lords-czarny-rynek.md) najpierw pokaż cenę bez próby, możliwą oszczędność i ryzyko. Inteligencja II udostępnia porównanie, III wymianę. Charyzma I–II daje do 5% rabatu, III+ 10% za sukces i 15% za krytyczny. Przebiegłość III otwiera pakiet 2–3 różnych towarów. Ceny stałe są wyłączone.

Typowa szansa = 50 + 5 × stopień Charyzmy + relacja − kara wrażliwej rozmowy (0/5/10/20 na progach H). Ogranicz do 5–95%. Charyzma IV i przyjaźń +10 dają 80% przy H0. Los 0–49 krytyczny sukces, 50–799 sukces, 800–949 porażka, 950–999 krytyczna porażka. Przy innej szansie przesuń środkową granicę na 10 × procent.

Zwykły sukces +1 T, krytyczny +3 T i dostępna pogłoska, porażka zachowuje ofertę, krytyczna −3 T i koniec prób u tej osoby do świtu. Po zmianie progu przelicz cenę i poproś o zgodę. Skup łupu przy III+ dodaje odpowiednio 2 lub 4 p.p., razem do 80% wyceny. Szafir 450 przy 74% daje 333, 342 albo 351, maksymalnie 360.

**Odbiór.** Zapisz próbę przed pokazaniem wyniku pod kluczem NPC, dzień i pierwotna partia lub pozycja dostawy. Dla stałych towarów użyj rodzaju. Podział stosu i zmiana techniki nie dają nowego rzutu. Jeden pakiet zużywa próbę na wszystkich pozycjach. Rezygnacja z zakupu nie cofa reakcji. Dodatnia relacja i pogłoska raz na życie oferty.

## 17. Indywidualne zamówienia NPC

**LL-034, 035, 038, 055.** Rozszerzenie jednej dodatkowej pozycji kupieckiej na cykl dostaw. Wybierz istniejącą prośbę o łup albo zamówienie produkcyjne. Przyjęcie nie zajmuje głównego kontraktu. Po odrzuceniu wracaj do tej samej oferty do rotacji. Przed publikacją sprawdź poznany schemat, stanowisko, ilość składników, opłatę, minimum jakości i dostępne miejsce. W ostatnim kroku dostawy oferuj tylko gotowe rzeczy.

1. NPC podaje produkt, liczbę, minimalną jakość, pochodzenie, termin i cenę. Przykład testowy to dwie własne sztuki jakości co najmniej II, koszt katalogowy 40 każda, wynagrodzenie 80 + 25% = 100. Marża 20 przed innymi wydatkami. Oceniaj wg wersji receptury, bez podbijania zapłaty własnym kosztem.
2. Przyjmij bez zaliczki. Przypnij recepturę w [warsztacie](Lockpick-Lords-warsztat.md) albo [laboratorium](Lockpick-Lords-laboratorium.md). Opcjonalna rezerwacja materiału uniemożliwia sprzedaż. Nie pobieraj go ponownie przy dostawie.
3. Po produkcji wskaż egzemplarze. Różne ID, właściwa jakość, wolne sztuki i własna partia. Niezgodność wskazuje brak i nie zabiera pozostałych. Jednym zatwierdzeniem przenieś komplet i wynagrodzenie, odnotuj pomoc frakcji raz.
4. Dostarcz przed rotacją. Przed rozpoczęciem kończącej cykl wizyty pokaż ostrzeżenie. Wycofanie lub wygaśnięcie zwalnia rezerwacje bez zwrotu kosztów już wyprodukowanego towaru. Propozycja za niedotrzymane przyjęte zamówienie to −2 T raz. Bez dodatkowej kary frakcji za ten sam błąd.

## 18. Kolekcjonerstwo

**LL-033, 034, 035, 055.** Karta kolekcji pokazuje typy, posiadane sztuki, przekazane pozycje, znane źródła i nagrodę. Ukryte źródło ma wskazówkę. Każda definicja ustala tryb „przekaż” albo „udokumentuj”. Przekazanie przenosi własność. Udokumentowanie zapisuje odkrycie i nie blokuje używania oryginału. Nie mieszaj trybów w jednym zestawie.

| Zestaw | Warunek | Nagroda raz |
|---|---|---|
| Monety pięciu królestw | 5 różnych, przekaż | 500 złota |
| Klejnoty królowej / Srebra rodowe | 6 / 8 różnych, przekaż | 1200 / 1800 |
| Skarby dawnych królów | 10 reliktów, przekaż | 3500 i dekoracja |
| Galeria Ravengradu | 4 różne obrazy, udokumentuj u Sofii | Ozdobna rama |
| Kartografowie | 3 różne tomy, sporządź dozwolone notatki | Wzór pulpitu |
| Pamiątki mistrzów | 9 odrębnych prób, udokumentuj | Istniejący wpis Sali Legend i list, bez drugiej wypłaty |

U Ottona podświetl tylko wolne, rozpoznane przedmioty. Zablokuj przekazanie ostatniego egzemplarza niezbędnego do przyjętej sprawy. Duplikat typu nie wypełnia kolejnego pola. Przekazanie kompletu zapisuje jego skład i prawo do odbioru w tej samej operacji. Po migracji rozpoznaj już wypłacone nagrody po trwałym ID zestawu, niezależnie od nowej nazwy. Test 4 monety i powtórka pierwszej pozostawia 4/5.

## 19. Dekorowanie kryjówki

**LL-014, 034, 035.** Każde pomieszczenie ma wersję układu, siatkę kotwic, warstwy podłogi, ścian i światła, obszary obowiązkowego przejścia i pozycje robocze. Element podaje ID instancji, styl, dozwolone miejsca, rozmiar, obroty i źródło własności. Proponowane style to surowa piwnica, warsztat cechowy i komnata kolekcjonera. Dekoracje nie zmieniają wyniku skoku, pojemności ani przychodów.

Włącz edycję, wybierz przedmiot, pokaż obrys i koszt, przesuń gestem lub wyborem pola z listy. Sprawdź wszystkie zajęte pola po obrocie. Nie pozwól zakryć przejścia, stanowiska, drzwi ani innej instancji tej samej warstwy. Wyjaśnij kolizję tekstem. Cofnij ostatni ruch w szkicu. Dopiero „Zastosuj” jednocześnie zwalnia stare kotwice i zajmuje nowe. Anulowanie wraca do zapisanego układu.

Po rozbudowie dopasuj stabilne kotwice, pozostałe dekoracje przenieś do bezpłatnego schowka wystroju. Jedna pamiątka ma jedno fizyczne miejsce. Kronika może wyświetlać jej ilustrację. Złoty Kufel Borysa przyznaje jeden identyfikator przez list lub zadanie. Próba ustawienia w drugim pokoju proponuje przeniesienie. Przy słabszej grafice zachowaj czytelność obiektów bez cząstek i migotania.

## 20. Rozwój dzielnic

**LL-036, 038, 054.** Osobne wartości 0–10 dla biedoty, handlu, rzemiosła, dzielnicy szlacheckiej i podziemi. Start 0. Zmianę wykonuje rozliczenie oznaczonego celu, po zapisaniu stanu wizyty. Jedna sprawa wskazuje jedną dzielnicę, zwykły sukces +1, ważny +2, świadomie wybrany skutek negatywny −1. Nie karz za samo unikanie dzielnicy. Raz na ID sprawy, do +2 z powtarzalnej aktywności dziennie.

| Dzielnica | 3 • ślad zmiany | 6 • nowa możliwość | 10 • stała pamiątka |
|---|---|---|---|
| Biedota | Naprawione ławy | Dyżur przytułku | Szyld dobroczyńcy |
| Handel | Odnowione kramy | Zapowiedź karawany | Chorągiew kupiecka |
| Rzemiosło | Rozpalone paleniska | Kiermasz wzorów | Herb cechu |
| Szlachecka | Rozświetlona galeria | Spotkanie z rodem | Gobelin |
| Podziemia | Nowe latarnie | Wieczór wymiany | Krucza pieczęć |

Podsumowanie pokazuje wynik przed i po oraz przyczynę. Nowe usługi od kolejnego świtu. Spadek zawiesza dodatkowe terminy po zakończeniu bieżącej edycji. Nie usuwa pamiątek, podstawowych sklepów ani zaakceptowanych spotkań. Nie podmieniaj mapy aktywnego zlecenia. Przy 9 + 2 osiągasz 10. Zejście na 9 i powrót nie wydaje kolejnej dekoracji.

## 21. Specjalne modyfikatory zleceń

**LL-038, 040, 041, 055.** Kandydat ma ID efektu, grupę wykluczeń, wymagania miejsca, koszt trudności, tekst dla gracza oraz osobne skutki. Do K5 bez nowych modyfikatorów poza pomocą. Od K6 najwyżej dwa różne efekty, razem z pogodą i wydarzeniem, jeżeli zmieniają mechanikę. Wygląd mapy nie zajmuje miejsca.

| Efekt | Warunek i wpływ | Zmiana trudności | Złoto |
|---|---|---:|---:|
| Pilne | Od Rabusia, H<75, prosta oferta 1–2 doby, poza gwarantowanymi | +4 | +15% |
| Pośpiech | Skróć dostępne lokalne okno o 15 minut, ponownie sprawdź wyjście | +5 | +20% |
| Burzowa noc | Pomoc z 07, brak presji terminu pilnego | Ułatwienie oceniane osobno | −10% |
| Zmiana sali | Dostępne drugie miejsce rozmowy, jawny komunikat o zmianie | +3 | +5% |
| Jarmark | Inny rozkład dostępności NPC, znane ogłoszenie o godzinach | +2 | +5% |
| Odpis od klienta | Darmowy arkusz zadaniowy z obowiązkiem zwrotu niewykorzystanego | −2 | 0 |

Zakaz łączenia pilności z Pośpiechem i pomocy z utrudnieniami. Zmiana sali i Jarmark wykluczają się dla tego samego spotkania. Odrzuć efekt pozorny lub dublujący płatny cel dodatkowy. Zsumuj procenty w obrębie modyfikatorów, proponowany limit +25% tej grupy. Zastosuj raz do bazy typu przed końcowym limitem wypłaty LL-040. Nie zmieniaj XP ani R bez osobnej reguły. Zamroź zaakceptowane warunki. K10 z bazowym wynikiem 70 i Pośpiechem daje 75 w paśmie 63–77. Sprawdź jeszcze okno i powtarzalność. Gdy za krótkie, usuń efekt wraz z premią i zweryfikuj ponownie.

## 22. Wyzwania po poziomie 30

**LL-033, 038, 054, 068.** Poziom 30 wystarcza do otwarcia tablicy wyzwań. Ranga i posiadane umiejętności decydują o poszczególnych propozycjach. Nadal można awansować w gildii i zdobyć brakujące PU za pierwsze rangi. Nadwyżka XP pozostaje statystyką, bez poziomu 31. Limit 40 PU. Brak resetu rozwoju.

| Próba | Reguła postępu | Nagroda |
|---|---|---|
| Trzy metody | Wykonaj trzy niezależne umowy różnymi oznaczonymi metodami. Liczy się wykonana droga. | Rama kroniki |
| Atlas miasta | Ukończ kontrakt w każdej z pięciu dostępnych docelowo dzielnic. Pokaż brakujące warunki wejścia. | Mapa ścienna |
| Bez nadmiaru | Dwa sukcesy z pakunkiem o masie do połowy udźwigu na wejściu. Odrzuć wymagający większego ładunku wariant. | Tytuł Oszczędny |
| Dziewięć podpisów | Ukończ dziewięć różnych prób mistrzowskich także po zmianach specjalizacji. | Dotychczasowy list „Dziesiąty mistrz” i wpis kolekcji |

Wybierz jedno śledzone wyzwanie bez zajmowania miejsca na umowę. Zmiana śledzenia zachowuje postęp. Trzy pierwsze liczą kwalifikowane zamknięcia od L30, ostatnie odczytuje całą historię. Próba, raport i powtórka nie dopisują postępu. Oferuj wariant osiągalny przy aktualnej randze, bez wymogu trzech mistrzostw na starcie. Tajne zadanie finałowe jest dobrowolne i nie kończy gry. Nagrody są kosmetyczne, brak powtarzalnego źródła złota.

# Kontrola integracji

**Uruchomienie.** W katalogu repozytorium wykonaj `python3 docs/solo/Lockpick-Lords-systemy.py` bez opcji optymalizacji. Model korzysta z całkowitych obliczeń i stałych scenariuszy, nie czyta profili ani sieci. Wynik zawiera 8640 kombinacji struktury tablicy (30 poziomów × 6 rang × 4 stany H × 6 długości serii × 2 stany gabinetu), 10 000 cen oraz sześć przebiegów z 08. Dodatkowe asercje dotyczą przykładów liczbowych i wybranych warunków. Nie zastępują testów integracji, danych wejściowych i losowych map.

| Scenariusz odbioru w grze | Warunek końcowy |
|---|---|
| A • szkolenie → wznowienie → pierwsza umowa → awaria przed licznikiem | Jedna postać, pakiet, rozliczenie szkolenia i wizyta. Bez drugiej symulacji po utrwaleniu wyniku. |
| B • pięć porażek → odpoczynek → tablica przy H100 → powrót | Po bezpłatnym przygotowaniu dwie odrębne osiągalne drogi z 06. Saldo nieujemne. |
| C • odwilż na granicy pory → harmonogram → ogród → odbiór później | Wspólny dzień, pojedyncza zmiana harmonogramu, do dwóch znaków, bez postępu od samego czekania. |
| D • zamówienie → zmiana ceny → próba sprzedaży zarezerwowanego produktu → dostawa | Odrzucona sprzedaż, zachowana wycena, pojedyncza płatność oraz wpis organizacji. |
| E • piąta moneta → odbiór → zmiana wystroju → rozbudowa → odczyt | Jeden komplet i nagroda. Przeniesienie lub schowek, brak utraty i kopii. |
| F • L30 przy niskiej randze → zwykłe zlecenia → ponowny awans → dziewiąta próba | Jedna nagroda za pierwszą rangę, jedno prawo do listu, niezależny dostęp do zwykłych zleceń. |

**Kolejność wdrażania.** Najpierw wspólne ID, zapis i zegary. Następnie stan postaci, transakcje, generator i solver z rezerwą. Po sprawdzeniu szkolenia i powrotu do płynności porównaj przebiegi balansu. Dodawaj osobno organizacje, klimat, handel, kolekcje i wyzwania. Po każdym rozszerzeniu powtórz scenariusze A–F z nową regułą oraz przy jej wyłączeniu. Kryterium publikacji to brak utraconego postępu, podwójnych wypłat i wymuszonych wydatków w drodze ratunkowej.
