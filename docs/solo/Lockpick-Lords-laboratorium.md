# Laboratorium alchemiczne • widok i zasady solo offline v1

Gracz wybiera efekt potrzebny w konkretnym fragmencie planu, sprawdza jego siłę i czas, porównuje gotową fiolkę z warzeniem i podejmuje decyzję o wykorzystaniu zapasów. Ogród ma dawać alternatywę dla zakupów. Podstawowe mikstury muszą być osiągalne przed jego budową. Wszystkie preparaty, doświadczenia i przemiany są mechanikami gry. Brak kampanii, PvP i upływu czasu rzeczywistego.

**Powiązania** • [warsztat](https://github.com/shivetay/ll/issues/35#issuecomment-7712302192), [ekonomia](https://github.com/shivetay/ll/issues/34#issuecomment-7692920805), [pomieszczenia](https://github.com/shivetay/ll/issues/34#issuecomment-7693220624), [Alchemia](https://github.com/shivetay/ll/issues/33#issuecomment-7691604819), [wyposażenie](https://github.com/shivetay/ll/issues/34#issuecomment-7692356131), [relacje](https://github.com/shivetay/ll/issues/34#issuecomment-7694288128), LL-007, LL-011, LL-017 A20, LL-023, LL-036, LL-037, LL-055.

**Zakres decyzji.** Zachowujemy istniejące 20 receptur, składniki podstawowe, cennik, progi stołów, umiejętności i wzrost sześciu upraw. Propozycje v1 do balansu obejmują badania, warianty jakości, dodatkowe zastosowania ogrodowych składników, nieustalone czasy, ceny nasion, księgowanie premii i sześć wymian. Nowe identyfikatory roślin są symbolicznymi kluczami rozszerzenia katalogu. Nie zmieniamy numeracji 1–250.

## 1. Ekran

- Wejście przez pracownię w kryjówce, kartę receptury warsztatu, materiał w magazynie, ogród, bibliotekę lub brakującą dawkę A20. Zachowaj źródło, ID receptury, ilość, wskazane okno efektu i pozycję listy. Z powrotem do planu przekaż wyprodukowane dawki jako dostępne. Nie zmieniaj przypisanej fiolki bez zgody.
- Poziomo 1280 × 720. Nagłówek z poziomem laboratorium, Alchemią, dniem i saldem. Zakładki Warzenie, Eksperymenty, Transmutacja, Ogród i Zapasy. Po lewej 30% szerokości na listę, w środku 39% na blat, działanie i proporcje, po prawej 31% na wybór jakości, ilość, koszt i zatwierdzenie. Komunikat pod spodem opisuje skutek. W wersji wąskiej lista otwiera kartę z przyciskiem powrotu do konkretnego wiersza.
- Poczerniała cegła, osad na butelkach, suszone rośliny, miedziane okucia, zielonkawe światło księżyca i łojówka. Poziomy dodają półkę, drugie palenisko, chłodnicę i krąg przemian. Po zapisie fiolka wypełnia się, na wystawionym korku pojawia się znak jakości, słychać cichy brzęk. Dodatkowa porcja pojawia się obok. Przy ograniczonym ruchu pokazuj statyczny wynik. Czytnik odczytuje nazwę, stan zapasów, wymagania, szansę, cenę i saldo. Ikony oraz tekst obok koloru. Cele min. 48 dp, odstępy 8 dp, duży tekst PL/EN nie zasłania przycisku.
- Filtry „Do planu”, „Mogę uwarzyć”, „Do odkrycia”, „Brak jednego składnika”, efekt i poziom. Sortowanie po potrzebie, koszcie lub czasie działania, remisy po ID. Karty sekretne nie ujawniają nazwy przed wskazówką. Przy braku składnika „Pokaż źródła” prowadzi do odpowiedniej grządki, oferty lub przemiany. Zakup, zbiór i warzenie wymagają osobnych zgód.

## 2. Rozwój pracowni i postaci

Laboratorium można zbudować od siedziby II, do bieżącego poziomu siedziby. Warzenie, eksperymenty, badanie planu, zbiór i transmutacja są natychmiastowe, 0 minut i 0 zmęczenia. Animacja nie jest zegarem produkcyjnym.

| Poziom | Koszt kroku / suma | Rabat od opłaty | Możliwości |
|---|---:|---:|---|
| I Stół zielarza | 250 / 250 | 0% | Jedna porcja podstawowa |
| II Mała pracownia | 500 / 750 | 10% | Serie 1–10 |
| III Laboratorium | 1100 / 1850 | 20% | Receptury zaawansowane |
| IV Laboratorium mistrza | 2500 / 4350 | 30% | +5 pp szansy na porcję |
| V Pracownia transmutacji | 5500 / 9850 | 40% | +10 pp łącznie, jedna przemiana dziennie |

Alchemia I Zielarz pozwala korzystać z planów 201–208 przy stole I. II Destylacja daje +25% czasu. III Oszczędny warzelnik daje 25% szansy dodatkowej porcji. IV Eksperymentator pozwala korzystać z 209–220 przy stole III. V Synergia pozwala utrzymać dwa różne aktywne efekty. VI Kamień filozoficzny daje jedno mistrzowskie przygotowanie przed skokiem. Każdy próg zachowuje wcześniejsze premie. Wiedza, poziom stanowiska i umiejętność są sprawdzane oddzielnie. Plan można poznać przed spełnieniem warunków produkcji. Zmiana umiejętności nie odbiera wiedzy ani gotowych fiolek. Zakup i użycie gotowej dawki nie wymagają umiejętności warzenia.

## 3. Katalog i składniki

Każda zwykła porcja wymaga **1 × Szkło** (184, wartość 4). Kolumna Z/P to liczby **Ziół łąkowych** (183, 6 za sztukę) i **Pyłu księżycowego** (196, 20 za sztukę). Składniki są widoczne na tej samej karcie w warsztacie i laboratorium. Opłata to cena pracy przed rabatem. Koszt bazowy uwzględnia wszystkie trzy surowce. Kolumna V pokazuje wynik z rabatem pracowni V bez innych bonusów. Kreska oznacza brak sprzedaży.

| Plan → wyrób | Preparat | Z/P | Opłata | Koszt bazowy / V | Plan / gotowy | Działanie bazowe |
|---|---|---:|---:|---:|---:|---|
| 201 → 142 | Napar Cichego Kroku | 3/2 | 24 | 86 / 77 | 156 / 120 | Hałas ruchu −35%, 20 min |
| 202 → 143 | Wywar Bezwonny | 2/2 | 20 | 76 / 68 | 137 / 105 | Bez śladu zapachowego, 30 min |
| 203 → 144 | Kocie Oko | 2/2 | 12 | 68 / 64 | 124 / 95 | Zwiad nocą i spostrzegawczość, 30 min |
| 204 → 145 | Tonik Pewnej Ręki | 3/2 | 17 | 79 / 73 | 143 / 110 | Ślusarstwo i kieszonkostwo +15 pp, 15 min |
| 205 → 146 | Koci krok | 2/1 | 7 | 43 / 41 | 78 / 60 | Hałas lądowania −20%, 15 min |
| 206 → 147 | Oko sowy | 2/1 | 11 | 47 / 43 | 85 / 65 | Orientacja w ciemności, 20 min |
| 207 → 148 | Skóra niedźwiedzia | 3/1 | 23 | 65 / 56 | 117 / 90 | Udźwig +1, 15 min |
| 208 → 149 | Małpie dłonie | 2/2 | 5 | 61 / 59 | 111 / 85 | Czas wspinaczki −15%, 15 min |
| 209 → 150 | Mikstura Cienia | 4/3 | 13 | 101 / 96 | 182 / 140 | Widoczność poza pełnym światłem −30%, 20 min |
| 210 → 151 | Krople Snu | 3/3 | 12 | 94 / 90 | 169 / 130 | Znacznik opcjonalnej karty zdarzenia |
| 211 → 152 | Srebrny język | 3/2 | 10 | 72 / 68 | 130 / 100 | Perswazja +8 pp, 15 min |
| 212 → 153 | Bystrość umysłu | 3/2 | 17 | 79 / 73 | 143 / 110 | Analiza +10%, 20 min |
| 213 → 154 | Płynne złoto | 2/2 | 5 | 61 / 59 | 104 / 80 | Skup u pasera +5% |
| 214 → 155 | Eliksir Pajęczy | 4/3 | 31 | 119 / 107 | 215 / 165 | Czas wspinaczki przy ciężarze ≤8 −40%, 20 min |
| 215 → 156 | Esencja cienia | 4/3 | 20 | 108 / 100 | 195 / 150 | Skradanie +12%, 20 min |
| 216 → 157 | Oddech smoka | 3/3 | 22 | 104 / 96 | 189 / 145 | Pominięcie kar zmęczenia, 10 min |
| 217 → 158 | Szczęście błazna | 4/4 | 36 | 144 / 130 | 260 / 200 | Jedno ponowienie testu |
| 218 → 159 | Wywar Zapomnienia | 4/4 | 25 | 133 / 123 | 241 / 185 | Opcjonalne zdarzenie wspomnienia |
| 219 → 160 | Rosa pełni | 3/2 | 68 | 130 / 103 | — / — | Stabilizacja esencji |
| 220 → 161 | Piąta Esencja | 5/5 | 82 | 216 / 184 | — / — | Wybór ulepszonego efektu |

Czasy dla 205–208, 211–212 i 215–216 są propozycją. „Krople Snu” i „Wywar Zapomnienia” to wyłącznie znaczniki opcjonalnych wydarzeń solo z jawnym warunkiem karty. Nie dają dowolnego wyłączenia NPC ani usunięcia historii miasta. „Płynne złoto” obejmuje jeden potwierdzony koszyk u pasera, +5% względnie z zachowaniem limitów skupu. Anulowanie nie pobiera fiolki. „Szczęście błazna” daje jedno ponowienie kwalifikowanego testu wskazanego w planerze, bez ponawiania wyniku całego skoku. Nie działa na produkcję ani nagrody. Rosa i Piąta Esencja to odczynniki przygotowania, poza zwykłym obrotem.

## 4. Warzenie, koszt i jakość

1. Wskaż plan, wariant i wielkość partii. Pokaż efekt bazowy, rzeczywisty z premiami, przedział działania dla wybranego A20 oraz stan „masz / potrzeba / zostanie”. Wyłącz niedostępne warianty z powodem. „Maks.” sprawdza ilość, złoto, limity partii i miejsce po pobraniu składników.
2. Pobieraj wolne zasoby magazynu od najstarszej partii z remisem po ID. Nie naruszaj aktywnej torby, rezerwacji i chronionych przedmiotów. Dla każdego podstawowego składnika pomnóż ilość przez rozmiar serii, zastosuj zniżkę składników maks. 30% i zaokrąglij w górę osobno. Obowiązkowe wejście nie może zniknąć. Dodatki jakości są płacone po jednym za każdą podstawową porcję, bez zniżki. Produkcja seryjna nie obniża ich kosztu.
3. Opłatę jednej porcji zaokrąglij w górę po rabacie, następnie pomnóż przez liczbę porcji. Pokazuj osobno wartość zasobów, koszt pracy, wydatek z portfela, cenę sklepową i koszt braków. Z sakiewki pobieraj tylko opłatę za wykorzystanie posiadanych składników. Porównanie zakupowe uwzględnia aktualny rozgłos i relację z Elizą. Napar na V przy zapasie kosztuje 15 z sakiewki i wymaga składników wartych 62, razem 77 przy cenie sklepowej 120.
4. Szansa dodatkowej porcji = suma Alchemii III, najlepszego poziomu pracowni i aktywnego wyposażenia, do 40%. Z Alchemią IV i pracownią V wynosi 35%, z Kryształem pełni 39%. Rzut 0–999 poniżej 350 daje bonus przy 35%. Osobny rzut na każdą podstawową sztukę, maksymalnie jedna dodatkowa tej samej jakości. Nie losuj w podglądzie. Zapewnij miejsce na maksymalny uzysk. Bez wolnego miejsca zaoferuj mniejszą serię albo magazyn.
5. Zatwierdzenie blokuje podwójny dotyk i księguje wynik raz. Dwie zwykłe porcje Naparu na V kosztują 30 z sakiewki, 2 szkła, 6 ziół i 4 pyły. Dają 2–4 dawki. Po wyniku gracz wybiera „Pokaż w magazynie”, „Przypisz do planu” lub „Uwarz ponownie” z nową wyceną. Własny wyrób sprzedaje się po niższej z kwot skupu mikstur LL-035 i 40% faktycznie poniesionego kosztu partii podzielonego przez faktyczny uzysk, w dół na sztukę. Nie doliczaj wartości znalezionych surowców ani ceny planu. Wariant nie podnosi ceny bazowej.

### Warianty jakości

| Wariant | Wymaganie i koszt dodatkowy | Efekt |
|---|---|---|
| Zwykła | Znany plan | Bazowa jakość bez losowego niepowodzenia |
| Klarowna | 1 Srebrnolist na porcję | +10% czasu bazowego, wyłącznie działanie czasowe |
| Skoncentrowana | 1 Nocnica na porcję | +10% względnie do siły skalowalnej cechy czasowej |
| Mistrzowskie przygotowanie | Przed skokiem, Alchemia VI lub sześć aktywnych części Alchemika | Do jednej przypisanej dawki dodaj brakującą cechę czasu albo siły w wysokości 10%, bez utrwalania w magazynie |

Zwykły Napar z Destylacją działa 25 min i obniża hałas ruchu o 35%. Klarowny działa 27 min przy tej samej sile. Skoncentrowany działa 25 min i obniża hałas ruchu o 38,5%. Dodawaj premie do wspólnej bazy, maks. +60% czasu i +30% siły, później stosuj limity docelowej statystyki. Nie powiększaj liczby prób, pojemności, progów ciężaru ani efektów binarnych. Niedziałająca poprawa nie może zużyć dodatku. Przy częściowym przekroczeniu limitu pokaż faktyczny przyrost. Nie sumuj dwóch identycznych wzmocnień tej samej dawki.

Kamień filozoficzny i Doskonała destylacja z zestawu dają wspólny wybór pojedynczej dawki na skok. Proponujemy alternatywę dla postaci bez przywileju — na etapie przygotowania zarezerwuj jedną Piątą Esencję i jedną Rosę pełni. Rosa stabilizuje wybrane wzmocnienie Piątej Esencji. Pobierz oba odczynniki dopiero przy rzeczywistym użyciu przypisanej dawki. Przerwane przygotowanie, zmiana planu i próba na sucho niczego nie zużywają. Nie pobieraj odczynników, jeśli jest dostępny bezpłatny przywilej.

## 5. Eksperymenty i poznawanie receptur

Każdy plan ma jeden stan wiedzy w laboratorium, warsztacie i bibliotece. Wejście w księgę nie inicjuje płatnej próby. Wariant podstawowy wymaga stołu I i Zielarza. Zaawansowany wymaga stołu III i Eksperymentatora. Badania obejmują 201–218, bez obchodzenia warunków planów specjalnych.

- **0/2 • obserwacja.** Wybierz poszukiwany efekt. Pokaż koszt obu etapów i alternatywę kupna. Za 1 szkło, 1 zioła i 40% bazowej ceny planu w górę otrzymujesz trwały wpis o proporcjach oraz wskazówkę. Nie powstaje produkt. Materiały badawcze nie podlegają zniżkom, próba nie losuje porcji.
- **1/2 • interpretacja.** Gracz dopasowuje jeden z trzech znaków do notatki. Nocne niebo oznacza półksiężyc, poranna rosa kroplę, korona drzewa liść. Sygnaturę przypisz do ID planu i wersji danych. Błędne wskazanie podkreśla sprzeczność i pozwala poprawić wybór bez opłat. Dostępny tekst wskazówki i nazwy znaków. Prawidłowy wybór odblokowuje potwierdzenie drugiej opłaty i próbki tej samej wielkości.
- **2/2 • odkrycie.** Zapisz znany plan raz, usuń z puli doświadczeń i ofert kupna. Dalsza produkcja jest oddzielną usługą. Przykład Wywaru Bezwonnego — dwa razy 55 złota oraz dwie próbki po 10 wartości, razem 130 wobec 137 za gotowy plan. Przy tanim Kocim kroku dwa razy 32 oraz próbki za 20 dają 84 wobec 78. Interfejs powinien wprost pokazać korzystniejszą drogę.
- **Inne źródła.** Kupno albo zdobycie zwoju w połowie badań od razu domyka wiedzę. Poinformuj przed zakupem o pełnej cenie i poniesionym koszcie doświadczenia. Nie zwracaj zużytej próbki ani nie powielaj nagrody. Pierwszy własny zbiór Księżycowego kwiatu daje 219, zwycięstwo w próbie Alchemii daje 220. Sprawdź wcześniejsze osiągnięcia przy migracji. Zakup lub przemiana kwiatu nie zalicza zbioru.
- **Kontakty.** „Zielona Fiolka” od 100 reputacji sprzedaje legalnie dostępne gotowe preparaty, składniki i plany. Eliza przy zaufaniu 20 rozszerza składniki, 40 obniża ceny mikstur, 60 udostępnia dodatkowe receptury, 80 zapewnia bezpłatną identyfikację, 100 unikalną recepturę. Jej Eliksir Wspomnień pozostaje odrębną nagrodą dotyczącą reliktów. Nie zajmuje żadnego z 20 ID. Tymon rozpoznaje składniki i sprzedaje nasiona. Flora oferuje nasiona na rynku. Matka Piołun obsługuje mistrzostwo. Biblioteka przechowuje zapiski. „Zapomniane receptury” za 2000 otwierają osobną pulę specjalną po dostarczeniu jej definicji, bez blokowania podstawowych 20.
- **Propozycja badań dodatkowych.** W pełnej grze można zamiast zwykłej próbki zużyć jedną Kryształową orchideę przy badaniu zaawansowanym. Otrzymujesz wskazanie prawidłowego znaku i zwolnienie z jednej opłaty za obserwację. Kwiat pięciu esencji zastępuje jedną Rosę w mistrzowskim przygotowaniu, bez omijania wymogu użycia Piątej Esencji. Oba wybory wymagają jawnego potwierdzenia wartości utraconego surowca.

## 6. Ogród i zapasy

Ogród od siedziby IV. Kolejne stopnie kosztują 300/700/1500/3500/7000, razem 13 000. Poziomy I–V zapewniają 2/3/4/5/6 grządek. Wyższy poziom nie resetuje posadzonych roślin. Proponowane ceny nasion i wartości porównawcze plonu służą ocenie ekonomii. Wartość porównawcza nie jest gwarantowaną ceną skupu.

| Klucz | Roślina | Ogród | Wzrost w zleceniach | Plon | Nasiono / wartość szt. | Zastosowanie |
|---|---|---|---:|---:|---:|---|
| 183 | Zioła łąkowe | I | 1 | 2–3 | 6 / 6 | Baza mikstur i przemian |
| herb.silver | Srebrnolist | II | 2 | 2 | 10 / 10 | Dłuższe działanie |
| herb.night | Nocnica | II | 2 | 1–2 | 12 / 12 | Większa siła |
| herb.moon | Księżycowy kwiat | III | 3 | 1 | 16 / 24 | Odkrycie Rosy przy pierwszym zbiorze |
| herb.orchid | Kryształowa orchidea | IV | 4 | 1 | 25 / 40 | Zaawansowane badanie |
| herb.five | Kwiat pięciu esencji | V | 5 | 1 | 40 / 60 | Zamiennik stabilizatora |

1. Na wolnej grządce wybierz uprawę, sprawdź próg, źródło, czas, plon i zapotrzebowanie z przypiętych planów. Zużyj jedno nasiono przy potwierdzonym siewie. Dostępne odnawialnie u Flory lub Tymona po wymaganym progu. Rzadkie nasiona prezentowe z cennika relacji są inną pozycją od pojedynczego nasiona do uprawy.
2. Każde faktycznie rozegrane i zamknięte zlecenie daje +1 do wzrostu każdej obsianej grządki. Sukces oraz porażka liczą się raz, kontrakt wieloetapowy dopiero na końcu. Czekanie, upływ terminu bez próby, anulowanie, trening, powtórka i zmiana czasu telefonu nic nie dają. Gotowy plon czeka i nie kumuluje kolejnych cykli. Brak usychania podczas nieobecności.
3. Dla przedziału 2–3 lub 1–2 proponujemy równy rozkład na dwóch wynikach. Wylosuj raz przy dojrzeniu z osobnego strumienia dla grządki i ID siewu. Zapisz podstawę, pokaż dokładny wynik i premie. „Podstawy botaniki” za 400 proponujemy rozliczać jako +1 co trzeci własny zbiór danego gatunku od badania. Ogród V daje +1 co piąty odbiór tego gatunku od osiągnięcia V. Liczniki są wspólne dla grządek danego gatunku. Obie premie mogą przypaść przy piętnastym zbiorze. Na jednej grządce nie odbieraj powtórnie tego samego plonu.
4. Najpierw sprawdź pojemność magazynu. Przy braku miejsca zachowaj cały plon i oba liczniki. „Zbierz wszystko” przelicza odbiory według ID grządki i przedstawia pełną listę. Bez miejsca na całość zaproponuj pojedyncze odbiory. Po udanym zapisie przenieś zasoby i zwolnij grządkę. „Posiej ponownie” to osobna decyzja. Nie pobieraj nasion automatycznie.
5. Zapasy pokazują wolne, chronione i brakujące ilości, cenę bazową lub orientacyjną, źródła i najbliższy zbiór w zleceniach. Szkło, zioła i pył są osiągalne odblokowanymi usługami miasta bez ogrodu. Dla przypiętej partii 3 Naparów potrzeba 3 szkła, 9 ziół i 6 pyłów. Na stanie 7 ziół i przy gotowej grządce 2–3 sztuk wystarczy jeden odbiór. Nie doliczaj przyszłych zbiorów do wolnych zasobów.

## 7. Transmutacja

Od laboratorium V jedna przemiana na dzień świata dla całego profilu. Odnowienie o 05.00, bez odkładania niewykorzystanych dni. Wybierz wynik, zobacz koszt alternatywny oraz stan przed i po. Operacja nie wymaga dodatkowego złota. Nie stosuj zniżek składników, dodatkowej porcji, jakości, doświadczenia ani postępu ogrodu. Wymiana nie jest odwracalna. Zamknięcie okna, brak miejsca i błąd zapisu nie zużywają prawa do przemiany.

| Wynik ×1 | Wymagane składniki | Wartość wejścia → wyniku |
|---|---|---:|
| Pył księżycowy | 4 × Zioła łąkowe | 24 → 20 |
| Srebrnolist | 2 × Zioła łąkowe, 3 × Szkło | 24 → 10 |
| Nocnica | 3 × Zioła łąkowe, 2 × Szkło | 26 → 12 |
| Księżycowy kwiat | 5 × Zioła łąkowe, 2 × Szkło | 38 → 24 |
| Kryształ | 6 × Zioła łąkowe, 2 × Szkło | 44 → 35 |
| Gwiezdne szkło | 8 × Zioła łąkowe, 4 × Szkło | 64 → 60 |

Przemiana pozwala uzupełnić brak od ręki kosztem wyższej wartości wkładu. Pokazuj ofertę tańszego zakupu, jeśli dostępna. Kryształ i Gwiezdne szkło wykorzystują ID 193 i 199. Nie omijaj ograniczeń obrotu. Wynik ma pochodzenie „transmutacja”. Nie można go uznać za zdobyty łup, plon ani osobną nagrodę. W v1 nie przetwarzaj odczynników mistrzowskich i nie odtwarzaj z gotowej dawki składników.

## 8. Planer i aktywacja

- Do karty A20 przypisz konkretną dawkę, jej jakość i ewentualne wzmocnienie. W planerze pokaż zajęte miejsce, koszt jednej dawki, bazowe 6 sekund i hałas 0,05. Brak testu i kary zmęczenia. Oddziel czas aktywacji od czasu działania. Skrócenie przygotowania maksymalnie o 50% dotyczy tylko oznaczonego czasu przygotowania akcji, nie czasu warzenia.
- Efekt biegnie od końca kroku do wyłącznego końca okna. A20 od 02:00 do 02:06 z Naparem na 25 min obejmuje akcje rozpoczynające się od 02:06 do 27:05 włącznie przy sekundowym kroku. Start o 27:06 już nie korzysta. Przy wyświetlaniu używaj czasu planu. Próba na sucho i powtórka czytają wynik bez zużycia.
- Domyślnie jeden aktywny efekt, przy Alchemii V dwa różne. Ten sam efekt może być jawnie odświeżony bez dodawania siły ani niewykorzystanego czasu. Przygotuj podgląd utraconej części. Konflikt blokuje pobranie przed startem. Przerwanie po wydaniu dawki zużywa ją bez premii. Zmiana torby przed skokiem wymusza walidację, nie podmienia jakości.
- Zestaw Alchemika przy 2/4 częściach daje +5% czasu i +10% siły. Fiolka Pierwszego Alchemika daje dodatkowe +20% czasu pierwszej wypitej dawce w ramach limitu. „Oddech smoka” pomija kary zmęczenia dla akcji zaczętych w jego oknie, nie zmienia poziomu zmęczenia. Po wygaśnięciu premii udźwigu przelicz obciążenie i zachowaj zawartość torby. Raport odróżnia „dawka wydana”, „efekt rozpoczęty”, „efekt wygasł” i „akcja poza oknem”.

## 9. Dane, spójność i odbiór

Definicje receptur są wspólne dla LL-035 i LL-055. Wersjonuj ID produktu, źródła planu, wymagania, bazę efektu, jednostkę, skalowalne osie i zakazane kombinacje. Rozróżnij jakość zapisaną w partii oraz premie aktualnej postaci odczytane na potrzeby planu. Nie łącz stosów różnych wariantów. Dla zgodnych stosów zachowaj podział kosztów według partii. Zapisuj postęp badań, ID siewu, gotowy plon, liczniki gatunków, użyty dzień przemiany i wykorzystane ID zamkniętych kontraktów.

Wycena wiąże rewizje magazynu, poziomu stołu, zasobów, wiedzy i dnia. Po zmianie pokaż różnicę i wymagaj ponownej akceptacji. Zapis wszystkich wejść i wyjść, losowania, uprawnień, dziennika oraz ID operacji jest atomowy. Ponowienie tego samego ID zwraca paragon. Awaria przed zatwierdzeniem pozostawia poprzedni stan. Po zatwierdzeniu pokaż wynik bez ponownego rzutu lub księgowania.

| Test odbioru | Oczekiwany wynik |
|---|---|
| ALC01 | Każdy z 20 planów odwołuje się do właściwego produktu, cen i ilości w warsztacie i laboratorium. 219/220 poza handlem. |
| ALC02 | Poziom I jedna dawka, II seria, III zaawansowane z Alchemią IV. Zmiana umiejętności zachowuje wiedzę. |
| ALC03 | Napar kosztuje 86/82/77 na I/III/V. Przy 35% wartości 349/350 dają odpowiednio bonus i brak bonusu. Bez kaskady. |
| ALC04 | Napar zwykły 25 min, klarowny 27 min, skoncentrowany −38,5% z Destylacją. Brak poprawy efektów binarnych i przekroczeń limitu. |
| ALC05 | Zły znak bez opłaty, poprawny drugi krok daje jedną recepturę. Zakup w połowie badania nie tworzy duplikatu. |
| ALC06 | Jedna z sześciu wymian blokuje pięć pozostałych. Północ nie odnawia, 05.00 odnawia. Przemieniony kwiat nie daje 219. |
| ALC07 | Porażka daje jeden krok wzrostu. Odczyt wyniku, upływ dnia i anulowanie nie zmieniają wzrostu. Piąty zbiór gatunku daje premię. |
| ALC08 | Pełny magazyn pozostawia dojrzały plon, ten sam wynik i stany liczników. Pierwszy odbiór właściwego kwiatu uczy 219 raz. |
| ALC09 | Dwa efekty wyłącznie od V. Konflikt, odświeżenie, przerwanie i koniec co do sekundy zgodne z A20. |
| ALC10 | Awaria i podwójny dotyk przy produkcji, zbiorze, nauce i przemianie nie tworzą drugiej operacji. |
| ALC11 | Bezpłatna dawka i skup nie tworzą pętli zysku. Porównać koszty zakupu, warzenia i utrzymania grządek przy różnych rangach. |
| ALC12 | PL/EN na telefonie, duży tekst, wyciszenie, ograniczenie ruchu oraz powrót do właściwej karty zlecenia. |

**Makieta przeglądarkowa.** Profil testowy ma Alchemię IV, ogród V z przykładową grządką każdego gatunku i przełączany poziom pracowni. Przełącznik izoluje wpływ stołu. „Dzień +1” i „Rozlicz zlecenie” to osobne przyciski demonstracyjne. Wyniki porcji i zbiorów są przykładowe, stałe dla scenariusza. Przeładowanie resetuje dane. Makieta skupia się na pięciu zakładkach. Pomija pełny zapis, pojemność magazynu, wyposażenie, mistrzowskie przygotowanie, badania dodatkowe, rzeczywiste oferty NPC, zmianę gatunku na grządce i symulację A20. Tabela ALC01–12 to kryteria przyszłej implementacji w Godot.
