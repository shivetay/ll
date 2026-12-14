# Warsztat złodzieja • projekt widoku i mechanik • solo offline v1

Po powrocie ze skoku gracz chce naprawić sprzęt potrzebny w następnym planie, ocenić opłacalność własnej produkcji i zdecydować, co zrobić z łupem. Przykład przewodni to uszycie miękkich trzewików. Gracz widzi skórę, wełnę i sznur na stole, odkłada 43 sztuki złota i dostaje nową parę do magazynu. Jeżeli nie ma surowców, najpierw porównuje koszt ich zdobycia z zakupem gotowych butów. Warsztat działa po samouczku, bez kampanii, PvP, zegarów czasu rzeczywistego i płatnego przyspieszania.

**Podstawa.** [Ekwipunek](https://github.com/shivetay/ll/issues/34#issuecomment-7692356131), [ekonomia](https://github.com/shivetay/ll/issues/34#issuecomment-7692920805), [pomieszczenia](https://github.com/shivetay/ll/issues/34#issuecomment-7693220624), [miasto](https://github.com/shivetay/ll/issues/34#issuecomment-7693935823), [magazyn](https://github.com/shivetay/ll/issues/35), [rynek](https://github.com/shivetay/ll/issues/36#issuecomment-7711947641). Nowsze tabele ekonomii i powrotu mają pierwszeństwo przed propozycją §2.2.3 dokumentacji 2.4. Naprawa kosztuje złoto według stawki 20% za pełne zużycie. Nie pobieramy dodatkowo materiałów. Starsze przykłady produkcji bez powiązania z katalogiem 250 pozycji nie są dodatkowymi recepturami.

**Propozycje v1 do testów** obejmują podział receptur między poziomy stołów, limit partii, konkretne sposoby zdobycia planów, zaokrąglenia, reguły i wydajność demontażu. Ceny bazowe, identyfikatory, 30 receptur i 24 materiały są przeniesione z ekonomii. Wartości są wyrażone w złocie.

## 1. Układ i zachowanie

- **Wejście.** Stół w kryjówce otwiera ostatnią zakładkę. Powrót ze skoku ustawia Naprawy z filtrem „Potrzebne w planie”. Z magazynu przekaż ID egzemplarza lub partii. Z planera przekaż potrzebny produkt i brakującą ilość. Z biblioteki otwórz wybrany schemat. Powrót zachowuje filtry, przewinięcie i wskazaną kartę. Brakujący przedmiot nie zostaje zastąpiony automatycznie.
- **Telefon poziomo 1280 × 720.** U góry powrót, poziom stołu i laboratorium, dzień, złoto. Niżej sześć zakładek. Po lewej 30% szerokości na listę, pośrodku 39% na oświetlony świecą blat i kartę, po prawej 31% na wycenę i przycisk z kosztem. Dolny pasek pokazuje skutek lub przyczynę blokady. Lista przewija się osobno. Na wąskim ekranie lista → karta → potwierdzenie. Zawsze dostępne „Wróć”.
- **Oprawa.** Ceglana ściana, wytarte deski, ścinki skóry, szpule, zgaszona miedź i brudne szkło. Na wyższych poziomach dochodzą imadło, szuflady z okuciami, księga wykrojów i mosiężne przyrządy. Przedmiot zachowuje tę samą sylwetkę co w magazynie. Pixel art z filtrem nearest. Po zapisie krótki ruch nici, rozbłysk pieczęci planu, powrót paska trwałości lub przesypanie surowców. Dźwięki szycia, kartki, stuknięcia i szelestu z niezależnym wyciszeniem. Przy ograniczonym ruchu wystarcza statyczny wynik.
- **Obsługa.** Cele dotykowe min. 48 dp, przerwy 8 dp, nazwa i liczba obok ikony. Czytnik odczytuje „Skóra, masz 12, potrzeba 5, zostanie 7”. Nie sygnalizuj braku wyłącznie kolorem. W PL/EN oraz przy dużej czcionce przewijaj treść karty, zachowując kwotę i potwierdzenie. Po anulowaniu przywróć fokus. Filtry „Możliwe teraz”, „Do planu”, „Nieznane”, „Brak jednego składnika”, poziom i typ. Wyszukiwanie po jawnej nazwie produktu i materiału. Sortowanie po potrzebie w planie, koszcie, oszczędności lub nazwie z remisem po ID.
- **Przepływ.** Podgląd nie pobiera środków. Przycisk otwiera podsumowanie przed i po. Zatwierdzenie zapisuje całą operację. Przy brakach pokaż pierwszą przeszkodę, listę wszystkich niedoborów i odnośnik do źródła. Nie kupuj nic bez osobnej zgody. Nowy przedmiot trafia do magazynu. „Pokaż w magazynie” oraz „Wróć do planu” są osobnymi działaniami. Zmiana warsztatu nie rozpoczyna skoku. Operacje warsztatowe zajmują 0 minut i 0 zmęczenia. Brak kolejki, opłaty za ponowienie ekranu i losowej porażki.

## 2. Rozwój stanowisk

Siedziba ogranicza maksymalny poziom pomieszczenia. Dalsze stopnie kupuje się po kolei. Pierwszy warsztat jest gotowy od początku. Zablokowana usługa pokazuje cenę i przejście do rozbudowy.

| Warsztat | Koszt kroku / suma | Naprawy | Limit | Nowa funkcja |
|---|---:|---:|---:|---|
| I Stół rzemieślniczy | 0 / 0 | 0% | +2 | Naprawa pojedyncza i ulepszanie |
| II Czeladnik | 300 / 300 | −10% | +3 | Szycie i składanie według poznanych schematów |
| III Specjalista | 900 / 1200 | −20% | +5 | Demontaż i podgląd odzysku |
| IV Mistrz | 2200 / 3400 | −30% | +7 | Naprawa zbiorcza i schematy zaawansowane |
| V Legendarna pracownia | 5000 / 8400 | −40% | +10 | −15% wyłącznie od opłaty za ulepszenie |

Laboratorium od siedziby II ma osobne stopnie za 250/500/1100/2500/5500. Zakładka Wytwarzanie pokazuje oba stanowiska i sprawdza właściwe dla produktu. Laboratorium I pozwala wykonać jedną podstawową porcję. II odblokowuje serie. III wprowadza zaawansowane receptury. Rabat od opłaty wynosi 0/10/20/30/40%. IV i V dodają odpowiednio 5 i 10 pp szansy na dodatkową porcję. V ma oddzielną transmutację raz na dzień świata, wyłącznie dla zdefiniowanych wymian. Nie twórz dowolnego materiału z pustej receptury. Bonusy warsztatu i laboratorium nie przechodzą między nimi.

Pracownia mechanika to odrębne pomieszczenie. III daje +5 pp odzysku, V +10 pp łącznie. Premia trwałości narzędzi II/IV/V wynosi 10/20/30%. Serwis czyta aktualne maksimum z egzemplarza. Prototyp mechanika nie staje się stałym ulepszeniem.

## 3. Materiały i ich pochodzenie

| ID | Materiał | Baza | Skup bazowy | Zastosowanie lub przeznaczenie |
|---|---|---:|---:|---|
| 177 | Len | 6 | 2 | Tkaniny, +1 |
| 178 | Wełna | 8 | 3 | Obuwie |
| 179 | Skóra | 12 | 4 | Wyposażenie, +2 |
| 180 | Sznur | 4 | 1 | Torby i obuwie |
| 181 | Drewno | 5 | 2 | Rozbudowa |
| 182 | Wosk | 5 | 2 | Zapasy rzemieślnicze |
| 183 | Zioła łąkowe | 6 | 2 | Laboratorium |
| 184 | Szkło | 4 | 1 | Laboratorium |
| 185 | Miedź | 8 | 3 | Pasek tragarza |
| 186 | Mosiądz | 10 | 4 | Wyposażenie, +3 |
| 187 | Stal | 14 | 5 | Torba ślusarza, pas, +4 |
| 188 | Atrament | 9 | 3 | Zapasy pisarskie |
| 189 | Pergamin | 6 | 2 | Zapasy pisarskie |
| 190 | Jedwab | 22 | 8 | Torby, +5 |
| 191 | Aksamit | 25 | 10 | Zapasy krawieckie |
| 192 | Srebro | 30 | 12 | Ulepszenie +6 |
| 193 | Kryształ | 35 | 14 | Rezerwa specjalistyczna |
| 194 | Barwnik indygo | 12 | 4 | Barwienie |
| 195 | Nić cieni | 40 | 16 | Torby i plecak, +7 |
| 196 | Pył księżycowy | 20 | 8 | Laboratorium |
| 197 | Złota nić | 45 | 18 | Ulepszenie +8 |
| 198 | Bursztyn | 28 | 11 | Rezerwa jubilerska |
| 199 | Gwiezdne szkło | 60 | 24 | Ulepszenie +9 |
| 200 | Odłamek esencji | 50 | 20 | Ulepszenie +10 |

Podstawy znajdziesz u kupców, w nagrodach i zwolnionym łupie. Ogród i alchemik zapewniają składniki preparatów. Specjalistyczne surowce pochodzą z trudniejszych zleceń, rotacji rynku oraz dopuszczonych nagród mistrzowskich. Dla każdego materiału pokaż dokładnie te źródła, które ma w aktywnym katalogu. Zapas opisany jako rezerwa nie otrzymuje fikcyjnej receptury. Dla +8…+10 wymagane przynajmniej jedno odnawialne źródło solo każdego składnika, niezależne od kupowania za prawdziwe pieniądze.

Rozwiń materiał, aby zobaczyć liczbę wolną, chronioną i wymaganą, cenę bazową, bieżącą ofertę sklepu oraz listę zastosowań. Pobieraj tylko zwolnione ilości z magazynu, od najstarszej partii z remisem po ID. Torbę można opróżnić osobno. Pokaż ostrzeżenie o naruszeniu zapasu przypiętej receptury. Przypięcie jest listą potrzeb. Twarde blokady kontraktu, wypożyczenia i aktywnej wizyty mają pierwszeństwo.

## 4. Księga receptur i schematów

A oznacza laboratorium, W warsztat. ID planu i produktu są różne. Przyjęty podział daje 8 podstawowych i 12 zaawansowanych receptur alchemicznych oraz 6 standardowych i 4 zaawansowane schematy wyposażenia. Każdy wiersz daje jedną sztukę przed bonusami. Koszt pokazuje wartość składników plus opłatę przed zniżkami. Ostatnia kolumna to oszczędność na sztuce względem sklepu i liczba sztuk do zwrotu ceny planu. Kreska oznacza brak ceny handlowej.

| Plan → produkt | Nazwa | Stół | Składniki | Koszt | Plan | Zysk względem sklepu / zwrot |
|---|---|---|---|---:|---:|---:|
| 201 → 142 | Napar Cichego Kroku | A I | 1 × Szkło, 3 × Zioła łąkowe, 2 × Pył księżycowy | 62 + 24 = 86 | 156 | 34 / 5 |
| 202 → 143 | Wywar Bezwonny | A I | 1 × Szkło, 2 × Zioła łąkowe, 2 × Pył księżycowy | 56 + 20 = 76 | 137 | 29 / 5 |
| 203 → 144 | Kocie Oko | A I | 1 × Szkło, 2 × Zioła łąkowe, 2 × Pył księżycowy | 56 + 12 = 68 | 124 | 27 / 5 |
| 204 → 145 | Tonik Pewnej Ręki | A I | 1 × Szkło, 3 × Zioła łąkowe, 2 × Pył księżycowy | 62 + 17 = 79 | 143 | 31 / 5 |
| 205 → 146 | Koci krok | A I | 1 × Szkło, 2 × Zioła łąkowe, 1 × Pył księżycowy | 36 + 7 = 43 | 78 | 17 / 5 |
| 206 → 147 | Oko sowy | A I | 1 × Szkło, 2 × Zioła łąkowe, 1 × Pył księżycowy | 36 + 11 = 47 | 85 | 18 / 5 |
| 207 → 148 | Skóra niedźwiedzia | A I | 1 × Szkło, 3 × Zioła łąkowe, 1 × Pył księżycowy | 42 + 23 = 65 | 117 | 25 / 5 |
| 208 → 149 | Małpie dłonie | A I | 1 × Szkło, 2 × Zioła łąkowe, 2 × Pył księżycowy | 56 + 5 = 61 | 111 | 24 / 5 |
| 209 → 150 | Mikstura Cienia | A III | 1 × Szkło, 4 × Zioła łąkowe, 3 × Pył księżycowy | 88 + 13 = 101 | 182 | 39 / 5 |
| 210 → 151 | Krople Snu | A III | 1 × Szkło, 3 × Zioła łąkowe, 3 × Pył księżycowy | 82 + 12 = 94 | 169 | 36 / 5 |
| 211 → 152 | Srebrny język | A III | 1 × Szkło, 3 × Zioła łąkowe, 2 × Pył księżycowy | 62 + 10 = 72 | 130 | 28 / 5 |
| 212 → 153 | Bystrość umysłu | A III | 1 × Szkło, 3 × Zioła łąkowe, 2 × Pył księżycowy | 62 + 17 = 79 | 143 | 31 / 5 |
| 213 → 154 | Płynne złoto | A III | 1 × Szkło, 2 × Zioła łąkowe, 2 × Pył księżycowy | 56 + 5 = 61 | 104 | 19 / 6 |
| 214 → 155 | Eliksir Pajęczy | A III | 1 × Szkło, 4 × Zioła łąkowe, 3 × Pył księżycowy | 88 + 31 = 119 | 215 | 46 / 5 |
| 215 → 156 | Esencja cienia | A III | 1 × Szkło, 4 × Zioła łąkowe, 3 × Pył księżycowy | 88 + 20 = 108 | 195 | 42 / 5 |
| 216 → 157 | Oddech smoka | A III | 1 × Szkło, 3 × Zioła łąkowe, 3 × Pył księżycowy | 82 + 22 = 104 | 189 | 41 / 5 |
| 217 → 158 | Szczęście błazna | A III | 1 × Szkło, 4 × Zioła łąkowe, 4 × Pył księżycowy | 108 + 36 = 144 | 260 | 56 / 5 |
| 218 → 159 | Wywar Zapomnienia | A III | 1 × Szkło, 4 × Zioła łąkowe, 4 × Pył księżycowy | 108 + 25 = 133 | 241 | 52 / 5 |
| 219 → 160 | Rosa pełni | A III | 1 × Szkło, 3 × Zioła łąkowe, 2 × Pył księżycowy | 62 + 68 = 130 | — | — / — |
| 220 → 161 | Piąta Esencja | A III | 1 × Szkło, 5 × Zioła łąkowe, 5 × Pył księżycowy | 134 + 82 = 216 | — | — / — |
| 221 → 19 | Miękkie trzewiki | W II | 5 × Skóra, 4 × Wełna, 4 × Sznur | 108 + 43 = 151 | 90 | 59 / 2 |
| 222 → 24 | Skórzana torba | W II | 8 × Skóra, 6 × Sznur, 3 × Mosiądz | 150 + 52 = 202 | 120 | 78 / 2 |
| 223 → 17 | Rękawice ucznia | W II | 5 × Skóra, 6 × Len, 3 × Sznur | 108 + 36 = 144 | 90 | 56 / 2 |
| 224 → 36 | Torba podróżnika | W II | 16 × Skóra, 8 × Jedwab, 6 × Mosiądz | 428 + 184 = 612 | 320 | 238 / 2 |
| 225 → 8 | Pasek tragarza | W II | 1 × Skóra, 2 × Sznur, 1 × Miedź | 28 + 8 = 36 | 20 | 14 / 2 |
| 226 → 58 | Pas rzemieślnika | W II | 14 × Skóra, 8 × Stal, 7 × Mosiądz | 350 + 269 = 619 | 300 | 241 / 2 |
| 227 → 53 | Plecak karawaniarza | W IV | 28 × Skóra, 16 × Jedwab, 9 × Nić cieni | 1048 + 392 = 1440 | 650 | 560 / 2 |
| 228 → 83 | Torba ślusarza | W IV | 22 × Skóra, 18 × Stal, 9 × Nić cieni | 876 + 708 = 1584 | 700 | 616 / 2 |
| 229 → 59 | Torba konstruktora | W IV | 25 × Skóra, 18 × Mosiądz, 9 × Nić cieni | 840 + 528 = 1368 | 700 | 532 / 2 |
| 230 → 99 | Torba alchemika | W IV | 20 × Skóra, 12 × Jedwab, 9 × Nić cieni | 864 + 360 = 1224 | 750 | 476 / 2 |

### Nauka

1. **Nieznany.** Karta pokazuje uprawnione źródło, cenę lub warunek. Sekretne receptury mają do odkrycia wyłącznie ogólną wskazówkę. Nie indeksuj tajnego wyniku w wyszukiwarce.
2. **Odnaleziony.** Schematy 221–226 oferuje kuźnia, a 227–230 specjalistyczna oferta kuźni i uprawniona rotacja rynku. Receptury 201–218 sprzedaje alchemik. Biblioteka, zadania osobiste i nagrody mogą dać ten sam plan. Propozycja dla 219 to pierwsze pozyskanie Rosy pełni w ogrodzie, dla 220 ukończenie próby Alchemii. Sprawdź starą historię osiągnięć przy migracji. Żaden z dwóch planów nagrodowych nie ma ceny kupna ani sprzedaży.
3. **Poznany.** W sklepie „Kup i poznaj” jednocześnie pobiera cenę i zapisuje wiedzę. Ze znalezionego zwoju „Przestudiuj” zużywa jeden zwój za 0 złota. Nauka jest trwała, możliwa przed budową stanowiska. Pokaż „Znasz schemat • wymagany warsztat IV”. Zmiana wyposażenia, relacji czy rangi nie usuwa wiedzy.
4. **Dostępny.** Przycisk „Wytwórz” wymaga aktywnego stanowiska, zasobów, miejsca i znanego ID. Nieznany plan nie wykonuje produktu nawet z kompletem składników. Duplikat wyłącz z zakupów i rotacji. Nagroda losowa pomija znane plany, a po wyczerpaniu puli stosuje przypisany zamiennik materiałowy. Stały duplikat dodaj do historii bez powtórnego odblokowania. Nie twórz złota ani kolejnego zwoju.

## 5. Wytwarzanie i rentowność

Wybierz 1–10 sztuk lub „Maks.”. Limit jest najmniejszą z wartości wynikających z poziomu stanowiska, wolnych składników, opłaty, pojemności po zużyciu i pułapu 10. Dla preparatów z szansą bonusu zarezerwuj miejsce na maksymalny wynik. Przed decyzją pokaż wynik gwarantowany i możliwe dodatkowe porcje osobno. Przy pełnym magazynie sprawdź, czy zużycie ostatniej sztuki składnika zwolni miejsce. Brak miejsca blokuje całą partię. Nic nie upuszczaj.

- Wartość składników licz według bazy. Pole „Z sakiewki” obejmuje tylko opłatę za przetworzenie już posiadanych składników. Pokaż osobno koszt zakupu braków. W trybie porównania uwzględnij aktualne rabaty i rozgłos u sprzedawcy. Jeśli gotowy produkt kosztuje mniej, napisz „Zakup tańszy o …”. Zwrot = cena planu podzielona przez dodatnią oszczędność, w górę. Bez dodatniej różnicy pokaż „Brak zwrotu”.
- Dla każdej sztuki licz opłatę po rabacie w górę, potem mnóż przez serię. Ulgę składników, np. 5% torby alchemika, licz osobno dla każdego materiału w całej partii, zaokrąglając wymagane sztuki w górę. Nie usuwaj obowiązkowego składnika. Sprzęt ocenia się przed pobraniem. Jeden rzut na podstawową porcję, maksymalnie jedna dodatkowa, bez kaskady. Użyj osobnego strumienia LL-007 oraz zapisz wynik operacji. Sam podgląd nie losuje.
- Sprzedaż produkcji własnej jest ograniczona do mniejszej z normalnej ceny skupu i 40% rzeczywistego kosztu partii podzielonego przez faktyczny uzysk, w dół na sztukę. Wartość nabycia partii przechodzi przez podział i scalanie stosów. Proponujemy liczyć zapłaconą kwotę za składniki i usługę, bez kosztu planu, bez fikcyjnego zakupu znalezionych zasobów. Bonusowa porcja powiększa mianownik. Przy zerowej cenie nie oferuj sprzedaży za zero.
- **Trzewiki.** Skóra 5 × 12, wełna 4 × 8, sznur 4 × 4 dają 108. Opłata 43, razem 151 zamiast 210. Dwie pary z zakupionym planem kosztują 392 zamiast 420. Z zapasów 12/10/16 i salda 2410 po dwóch parach pozostają 2/2/8 i 2324 złota.
- **Napar Cichego Kroku.** Składniki 62, opłata 24 na I, 20 na III i 15 na V. Bez innych premii łączny koszt wynosi 86, 82 i 77. Rabat nie obniża ceny szkła ani ziół.

## 6. Ulepszanie

Karta pokazuje aktualny i docelowy stopień, ograniczenie jakości oraz stanowiska, efekt przed i po limitach postaci, koszt i saldo. Dostępny jest niższy limit. Jakość P/N/R/E/L/M pozwala odpowiednio na +2/+3/+5/+7/+10/+10. Podgląd dowolnego wyższego celu sumuje pośrednie kroki. W v1 zatwierdza się jeden stopień naraz. Nie ma utraty przedmiotu ani zmiany jakości.

| Cel | Opłata | Opłata V | Składniki | Zwykły koszt kroku ze składnikami | Suma od +0 |
|---|---:|---:|---|---:|---:|
| +1 | 40 | 34 | 1 × Len | 46 | 46 |
| +2 | 80 | 68 | 2 × Skóra | 104 | 150 |
| +3 | 150 | 128 | 3 × Mosiądz | 180 | 330 |
| +4 | 250 | 213 | 4 × Stal | 306 | 636 |
| +5 | 400 | 340 | 4 × Jedwab | 488 | 1124 |
| +6 | 600 | 510 | 5 × Srebro | 750 | 1874 |
| +7 | 900 | 765 | 6 × Nić cieni | 1140 | 3014 |
| +8 | 1300 | 1105 | 8 × Złota nić | 1660 | 4674 |
| +9 | 1800 | 1530 | 8 × Gwiezdne szkło | 2280 | 6954 |
| +10 | 2500 | 2125 | 12 × Odłamek esencji | 3100 | 10 054 |

Na V opłaty po zaokrągleniu każdego kroku w górę to 6818, materiały 2034, razem **8852**. Wcześniejsze 8851 było przybliżeniem przed zaokrągleniem kroków. W kuźni miejskiej opłata to 125% zwykłej opłaty w górę plus te same materiały. Nie dodawaj rabatu domu. Sprawdź ofertę NPC i limit rzadkości.

Skalowalna cecha = baza × (100 + 5 × stopień) / 100. Trzewiki N na +3 obniżają hałas o 5,75% zamiast 5%, ruch rośnie z +2% do +2,30%. Zachowaj znak i precyzję do końca obliczeń. Osłabienie od trwałości i limity postaci stosuj po skalowaniu. Miejsca, liczba prób, warunki unikalne, reguły i progi kompletów nie rosną. Dla przedmiotu bez żadnej skalowalnej cechy wyłącz ulepszanie z podaniem powodu. Ulepszenie nie naprawia, nie zwiększa ceny skupu i nie zmienia ID. Przy stanie zero najpierw pokaż naprawę. Wyposażenie w trwającym skoku, obce i chronione jest zablokowane.

## 7. Naprawy

Na górze umieść niesprawne rzeczy wymagane w planie, potem te zagrożone zużyciem przed końcem wariantu B, osłabione i pozostałe. Pokaż stan teraz, prognozę po skoku, przywracane efekty, bazę serwisową i rabat. Własny sprzęt można serwisować bez zdejmowania w kryjówce. Wyłącz przedmioty jednorazowe, biżuterię, kosmetykę, odbiór oczekujący, wypożyczenia bez uprawnień i egzemplarze w trakcie wizyty.

Koszt do pełna = sufit z iloczynu podstawy, 20%, ułamka brakującej trwałości i pozostałej części opłaty po rabacie. Podstawa to cena katalogowa, dla L 2400 i M 3200. Dla pełnej trwałości koszt 0 i nieaktywny przycisk. Maksimum musi być dodatnie. Zaokrąglaj w górę raz na przedmiot. Na IV i V zaznaczaj wiersze lub wybierz wszystkie dopuszczone, pokazując pominięte. Sumuj zaokrąglone wyceny. Przy braku środków nie naprawiaj przypadkowego podzbioru. Na IV lina z hakiem 0/100 przy bazie 95 kosztuje 14, znoszone buty 25/100 przy bazie 65 kosztują 7. Razem 21. Przysługa Gunnara przy zaufaniu 100 jest osobną usługą miejską co pięć rozegranych zleceń. Proponowany limit 200 za jeden przedmiot, bez automatycznego użycia w domu.

Stan >50% daje pełne działanie, >25% do 50% ostrzeżenie, >0% do 25% połowę indywidualnych premii liczbowych, zero wyłącza efekty i udział w komplecie. Nie dziel miejsc ani reguł. Przy spadku pojemności zachowaj nadmiar w bezpiecznym odbiorze. Faktycznie użyty sprzęt traci zwykle 2 punkty za wizytę, L/M 1, narzędzie wielorazowe 5 za użycie, chyba że karta określa dokładny koszt zamiast domyślnego. Warsztat odczytuje zaksięgowane zużycie. Próba na sucho i powtórka nie zużywają sprzętu. Po naprawie przelicz komplet oraz warianty planu.

## 8. Demontaż łupu i wyposażenia

Od III poziomu wybierz jedną zwolnioną sztukę. Pokaż jednocześnie aktualną kwotę skupu, aktywne zamówienie, wartość odzysku według bazy i brak, który można uzupełnić. Tekst potwierdzenia wymienia nazwę, stopień, utratę egzemplarza oraz dokładny wynik. „Zachowaj” jest domyślną opcją. Nie ma demontażu zbiorczego ani automatycznego odzysku po skoku.

**Proponowana reguła.** Dla wyposażenia z jednoznacznym schematem podstawą jest lista składników +0. Dla wyrobu gracza stosuj faktycznie zużyte ilości przypadające na sztukę, najwyżej ilości katalogowe. Nie odzyskuj ulepszeń, złota, schematu ani dodatkowej porcji. Dla łupu użyj wyłącznie jawnego wykazu poniżej. Stan zużycia nie zmienia odzysku. Dzięki temu naprawa przed demontażem nie przynosi zysku.

Odzysk wynosi 40% plus najwyższa aktywna premia mechanika 0/5/10 pp oraz działający Pas rzemieślnika, domyślnie +10 pp po uwzględnieniu jego stanu i ulepszeń. Limit 60%. Dla każdego materiału i sztuki osobno zaokrąglaj wynik w dół. Nie używaj premii z rozbieranego przedmiotu. Jeżeli wszystkie ilości wynoszą zero, zablokuj operację. Przy braku miejsca w magazynie po usunięciu wejścia zachowaj przedmiot bez zmian.

| Przedmiot | Umowna baza odzysku | Wynik 40% | Wynik 60% | Zwykły skup łupu przy 70% |
|---|---|---|---|---:|
| 233 Bursztynowa broszka | 4 bursztyny | 1 | 2 | 84 |
| 235 Bela jedwabiu | 10 jedwabiu | 4 | 6 | 126 |
| 236 Sakiewka faworyta | 8 skóry, 5 sznura | 3 i 2 | 4 i 3 | 98 |
| 239 Srebrna szkatuła | 12 srebra | 4 | 7 | 224 |
| 19 Miękkie trzewiki | 5 skóry, 4 wełny, 4 sznura | 2, 1, 1 | 3, 2, 2 | Zależnie od stanu |

Przykład decyzji — do +5 potrzeba 4 jedwabiu. Bela od razu zapewni 4 sztuki warte 88. Jeśli w sklepie jest jedwab po 22 i kupiec oferuje 126, sprzedaż beli i zakup czterech sztuk pozostawią 38 złota. Gdy sklep nie ma zapasu, demontaż pozwala wykonać ulepszenie natychmiast. Przy ofercie cechu na broszkę pokaż 96 i ostrzeż, że po rozebraniu tej sztuki nie można jej dostarczyć.

Zablokuj nieznane przedmioty, założone, ulubione, wypożyczone, zastrzeżone, niezbędne w aktywnym planie, ostatnie narzędzie podstawowe, cele kontraktu, nagrody L/M, kolekcje, receptury, waluty, składniki, preparaty oraz pozycje bez reguły. Szafir ma dostępną sprzedaż, lecz nie ma demontażu. Wskaż nazwę zapisanego zestawu, który straci odwołanie. Po zatwierdzeniu zestaw zachowuje brakujące ID. Wycofaj ofertę powiązaną z konkretną sztuką, pozostaw zamówienie dopuszczające zamiennik. Odzyskane materiały mają źródło „demontaż” i zerową nową płatność. Nie naliczaj XP, reputacji ani rotacji.

## 9. Spójność zapisu

- Definicja planu zawiera ID, wersję, produkt, wejścia z ilościami, opłatę, uzysk, stanowisko, poziom, źródła wiedzy i zasady obrotu. Dane egzemplarza obejmują pochodzenie, ID partii, rzeczywiste koszty, stan, właściciela, blokady, ulepszenie i rewizję. Profil pamięta zbiór znanych ID. Efekty liczymy liczbami całkowitymi ze stałą precyzją.
- Podgląd wiąże rewizje magazynu, portfela, planów, usług, ekwipunku i stołu. Przy potwierdzeniu sprawdź je ponownie, wraz z ilością, własnością, miejscem po operacji i limitem. Przy zmianie pokaż różnicę i nową zgodę. Nie modyfikuj części partii.
- Zapisz raz identyfikator operacji, wejścia, zmianę złota, wynik losowania, produkty, wiedzę, rezerwacje i potwierdzenie. Dopiero potem animacja. Ponowienie tego samego ID zwraca wcześniejszy wynik. Przed zapisem awaria pozostawia stan początkowy, po zapisie pełny wynik. Wznowienie nie wykonuje usługi ponownie. Zduplikowane ID przy migracji scal w zbiorze wiedzy. Nieznane definicje zachowaj do odzyskania, bez usuwania rzeczy.
- Po wykonaniu odśwież magazyn, postać, przeliczenie planu i oferty handlu. Nie modyfikuj historycznego wyniku skoku. Brak zapisu, konflikt, nieczytelny schemat i wyczerpanie zasobów mają odrębne komunikaty z możliwością powrotu.

## 10. Kryteria odbioru gry

| Test | Oczekiwany wynik |
|---|---|
| W01 | 30 unikalnych planów → 30 poprawnych produktów, 24 materiały, dodatnie ilości i spójne sumy cen, bez pętli darmowego odzysku. |
| W02 | Trzewiki ×2 pobierają 86 i 10/8/8 materiałów. Brak jednego sznura lub miejsca blokuje całą partię. |
| W03 | Plan poznany przed rozbudową pozostaje zapisany. Ponowny zakup, duplikat i wznowienie nie pobierają opłaty. |
| W04 | Plan 219 pochodzi z ogrodu, 220 z próby Alchemii. Brak cen i obrotu, nadal wymagane stanowisko i składniki. |
| W05 | Napar kosztuje 86/82/77 na I/III/V. Dodatkowa porcja nie losuje kolejnej. Limit skupu uwzględnia cały uzysk. |
| W06 | Warsztat I blokuje +3. Trzewiki N zatrzymują się na +3 również na V. L/M osiągają +10 za 8852 przy V i bazie materiałów. |
| W07 | Kontrola 0%, 25%, tuż ponad 25%, 50%, pełnej trwałości oraz niestandardowego maksimum. Naprawa IV daje 14 + 7 = 21. |
| W08 | Demontaż beli daje 4/5/6 jedwabiu przy 40/50/60%. Nie można ponownie sprzedać ani rozebrać tej samej sztuki. |
| W09 | Rozbiórka egzemplarza z zamówienia ostrzega o skutkach. Ulubione, cele i wyposażenie w użyciu nie mogą zostać zniszczone. |
| W10 | Zapis przerwany przed i po zatwierdzeniu, podwójne dotknięcie oraz zmiana ceny w tle nie duplikują kosztu, wyniku ani wiedzy. |
| W11 | Powrót do planera odświeża braki i prognozę, nie nadpisuje kart ani raportu. Zegar, zmęczenie i rotacja bez zmian. |
| W12 | PL/EN na telefonie poziomo, duży tekst, czytnik, obsługa bez animacji, przewijanie i odzyskanie fokusu po anulowaniu. |

**Zakres makiety.** Lokalna demonstracja HTML zawiera pełne listy 30 planów i 24 materiałów, przykładowy magazyn, laboratorium III, przełączane poziomy warsztatu, zakup po cenie bazowej i wybrane przypadki serwisu, odzysku i ulepszania. Przykładowe przedmioty w zakładkach serwisowych są niezależnymi egzemplarzami testowymi. Wyroby trafiają do licznika wyników. Odświeżenie resetuje dane. Makieta nie zastępuje Godot, zapisu profilu, pełnego systemu premii, stanowisk NPC, ograniczeń pojemności ani testów telefonu. W01–W12 to warunki odbioru implementacji.
