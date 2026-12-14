# Biblioteka złodzieja • projekt widoku i systemu wiedzy • solo offline v1

Gracz przynosi z miasta atlas, rozpoznaje na marginesie wcześniejszy obrys tawerny i porównuje go z aktualnym planem. Sam decyduje, czy zapłacić za nowy dokument, wykonać zwiad, czy najpierw ukończyć Kartografię. Z każdej karty można wrócić do planera ze wskazaniem źródła i okresu jego ważności.

**Ustalone podstawy** • [kryjówka](https://github.com/shivetay/ll/issues/34#issuecomment-7693220624), [miasto](https://github.com/shivetay/ll/issues/34#issuecomment-7693935823), [Helena i relacje](https://github.com/shivetay/ll/issues/34#issuecomment-7694288128), [dialogi](https://github.com/shivetay/ll/issues/34#issuecomment-7694729911), [rozpoznanie](https://github.com/shivetay/ll/issues/16), [warsztat](https://github.com/shivetay/ll/issues/35#issuecomment-7712302192), [laboratorium](https://github.com/shivetay/ll/issues/35#issuecomment-7712878414), [ogród](https://github.com/shivetay/ll/issues/34#issuecomment-7713268321).

**Decyzje projektu v1 do balansu.** Zachowujemy pięć poziomów pomieszczenia, osiem badań i ich opłaty. Proponujemy tytuły i ceny tomów, drzewko, poziomy węzłów, łamigłówki, wypożyczenia, dwie receptury dodatkowe i sposób rozliczania zbieżnych premii. Zgodnie z aktualnym LL-037 po samouczku gracz działa samodzielnie. Źródła przypisane dawniej do kampanii przechodzą do handlu, osiągnięć i opcjonalnych kontraktów solo. Historia bractwa rozszerza pulę zleceń bez obowiązkowej fabuły. Brak PvP, płatnego przyspieszania i zależności od serwera.

## 1. Dwie biblioteki i wejścia

**Biblioteka miejska** w Ravengradzie działa od początku, próg reputacji 0. Helena prowadzi katalog i wypożyczalnię, Samuel oferuje mapy, Archiwista tłumaczenia i opcjonalne próby Inteligencji. Podstawowe usługi zachowuje zastępca, bez prywatnych przywilejów. Zwykła kronika miasta jest darmowa. Historia lokacji 15–50 złota, kronika rodu 100–300, księga badawcza 200–1000, tłumaczenie manuskryptu 150–500. Specjalne archiwum miejskie proponujemy otworzyć przy zaufaniu Heleny 60 lub po opcjonalnym zleceniu archiwalnym dostępnym bez prywatnej biblioteki. Nie sprawdzaj jednocześnie obu ścieżek.

**Biblioteka w kryjówce** od siedziby II przechowuje kolekcję, porządkuje źródła, pozwala prowadzić badania i pracować z manuskryptami. Przed jej budową nabyte książki i plany są bezpieczne w profilu. Notatnik rozpoznania, podstawowy planer, zakup map i znane receptury działają samodzielnie. Do zwykłego zlecenia nie wymagaj wysokiej rangi, konkretnego pochodzenia ani znajomości Heleny.

Wejścia z przekroju kryjówki, karty przedmiotu w magazynie, przypiętej mapy w planerze, notatnika, księgi receptur lub dialogu z NPC przekazują typ, ID źródła, zaznaczoną warstwę, ID zlecenia i pozycję przewinięcia. Powrót odświeża koszt i wiedzę, zachowuje szkic, nie zmienia kolejności kart. Przy wygaśnięciu umowy otwórz archiwalny zapis z datą i wyjaśnieniem, bez możliwości dopięcia do innej instancji.

## 2. Interfejs

- Poziomo 1280 × 720, nagłówek z powrotem, siedzibą, poziomem biblioteki, datą i portfelem. Zakładki Badania, Księgi, Manuskrypty, Mapy, Receptury, Rozbudowa. Około 67% szerokości zajmuje pulpit z drzewkiem, siatką lub mapą. Prawa karta pokazuje źródło, koszt, wymagania, zmianę przed i po oraz przycisk z ceną. Dolny pasek służy do podsumowania i powrotu do źródła.
- Otwarte księgi na dębowym pulpicie, przygaszona czerwień skórzanych opraw, wytarte grzbiety, pieczęcie z wosku i mosiężne okucia. Smugi atramentu na pergaminie, zimne światło wysokich okien, ciepłe świece. Wyższe poziomy dodają regały, stół kartografa i zamykany skarbczyk na rękopisy. Po zapisie krótki szelest strony lub odcisk pieczęci. Przy ograniczonym ruchu użyj statycznego znaku.
- Stany węzłów to „Brak księgi”, „Do przeczytania”, „Wymaga badania”, „Wymaga poziomu”, „Brak złota”, „Dostępne” i „Ukończono”. Wszystkie brakujące wymagania są jawne na karcie. Przycisk prowadzi do najbliższego warunku. Widok listy podaje rodzica tekstem zamiast polegać na linii w drzewku.
- Wąski ekran korzysta z osobnej karty szczegółów. Dotyk min. 48 dp, przerwy 8 dp, duży tekst PL/EN, brak krytycznej informacji przekazywanej samym kolorem lub dźwiękiem. Czytnik odczytuje nazwę, wymagany poziom, znane źródło, koszt i saldo. Przy anulowaniu wraca fokus. Przykład komunikatu — „Kartografia. Wymaga biblioteki II. Atlas przeczytany. Koszt 900. Plan szczegółowy potanieje z 90 do 80”.
- Przeglądanie, zapisywanie notatek, analiza już zdobytego materiału, porównanie, badanie i rozwiązanie łamigłówki zajmują 0 minut i 0 zmęczenia. Nie zastępują spotkania ani zdobycia dowodu. Odczyt planu I14 i porównanie dokumentów I19/I24/I33 podczas zwiadu zachowują swój koszt 30 minut wewnątrz wizyty.

## 3. Zbiory i pozyskiwanie ksiąg

Tom to wielokrotnie używane źródło. Rozdział daje notatkę potrzebną do badania. Manuskrypt zawiera zagadkę, mapa opisuje konkretną wersję lokacji, a receptura zapisuje trwałe uprawnienie. Oryginał dokumentu pozostaje osobną rzeczą z własnością i ograniczeniami. Notatka nie zastępuje dostarczenia oryginału, nie zdejmuje ochrony celu i nie zwiększa liczby niezależnych świadectw.

| ID | Tom badawczy | Cena | Alternatywne źródło solo | Co zauważa czytelnik |
|---|---|---:|---|---|
| K01 | Rejestr opłat mostowych | 200 | Rozliczenie karawany | Każda pieczęć oznacza inną opłatę. W podsumowaniu skryba odliczył tę samą dwa razy. |
| K02 | Zielnik spod murów | 250 | Nagroda od Flory | Na marginesie co trzeci zbiór oznaczono złotą kreską. |
| K03 | Księga cechu igły | 350 | Zamówienie cechowe | Cech zachowywał stare wykroje. W księdze wyceniano tylko brakujące części. |
| K04 | Atlas Ravengradu | 400 | Odpis u Samuela | Plan podwórza ma dwie daty. Nowszą wpisano tuż obok znaku kamieniarza. |
| K05 | Mowa kupców | 300 | Przysługa kupca | Kupcy zostawiali ostatnią rubrykę pustą, czekając na propozycję drugiej strony. |
| K06 | Palimpsest zielarki | 800 | Zlecenie Elizy | Pod zielonym atramentem widać znaki dwóch starszych receptur. |
| K07 | Dziewięć podpisów | 650 | Nagroda treningowa | Każdy z dziewięciu nauczycieli zapisał na końcu tomu inne ćwiczenie. |
| K08 | Kronika bez herbu | 1000 | Katalog darowizn miejskich | Z listy darczyńców wyskrobano godło. Pozostały numery depozytów. |

Proponowane podstawowe źródło ośmiu tomów to stała sprzedaż u Heleny od reputacji 0, bez uzależnienia od rotacji. Przed wcześniejszym zakupem pokaż wymagania przyszłego badania. K08 musi dać się zdobyć przed odblokowaniem zleceń bractwa. Wszystkie osiem zakupów bez zniżek to **3950 złota**. Wyświetlaj osobno koszt egzemplarza i badania.

1. Pozyskaj egzemplarz, wpłać kaucję albo odczytaj legalnie dostępny rozdział. Wpisz pochodzenie, właściciela, język, stan, datę, tłumaczenie i dostępne rozdziały. Nierozpoznane tytuły nie ujawniają wyniku przez wyszukiwarkę.
2. „Przeczytaj i zapisz notatkę” tworzy jeden trwały wpis dla pary tom–rozdział. Książka pozostaje na półce. Kopia tej samej wersji zwiększa liczbę egzemplarzy, bez kolejnej premii. Nie sprzedawaj, nie rozbieraj i nie podarowuj cudzych ksiąg ani chronionych oryginałów.
3. Na półce filtruj po dziedzinie, źródle, właścicielu, języku, stanie odczytu, wymaganiu badania i terminie zwrotu. Domyślnie pierwsze są bliskie terminy, dalej źródła do przypiętego celu, nieprzeczytane i pozostałe. Remis po nazwie i stabilnym ID.
4. **Proponowane wypożyczenie.** Jeden tom naraz, standardowo 2880 minut świata. Indywidualna umowa Heleny może mieć jawny termin końca trzeciego dnia i negocjowane +1440 minut. Wyświetl datę przed zgodą. Wariant z kaucją blokuje 100 złota. Terminowy zwrot zwalnia 100 raz. Przy przekroczeniu terminu wygasa dostęp i przepada wyłącznie wcześniej uzgodniona kaucja, bez ujemnego salda i dalszego naliczania. Rozlicz termin według czasu świata, nie czasu urządzenia. Notatka sporządzona przed terminem i ukończone badanie pozostają w profilu. Pożyczka bez kaucji nie tworzy długu. Zwróć egzemplarz przed następnym wypożyczeniem.
5. Helena przy zaufaniu 20 daje dodatkowe kroniki, 40 rabat na mapy, 60 dostęp do zamkniętego archiwum, 80 darmową podstawową mapę co pięć rozegranych zleceń, 100 możliwość przedłużenia jednej aktualnej informacji dziennie o dobę. Zadania „Zagubiony tom”, „Wymazane strony” i „Prawdziwa historia” przy 20/60/90 są opcjonalne. Spadek relacji zawiesza przyszłe usługi, zachowuje wpisy i opłacone efekty.

## 4. Drzewko wiedzy

Cztery niezależne gałęzie. Górny węzeł prowadzi do dolnego w tej samej kolumnie. Można mieszać kierunki bez resetu, kosztu PU ani wyboru specjalizacji. Ukończenie badań wymaga własnej notatki z odpowiedniego tomu, poziomu pomieszczenia, poprzednika i pełnej kwoty. Wymagania sprawdzamy przed pobraniem opłaty.

| ID | Gałąź | Badanie | Próg | Tom | Rodzic | Koszt | Trwały efekt |
|---|---|---|---|---|---|---:|---|
| B01 | Handel | Historia handlu | I | K01 | — | 300 | Cena sprzedaży łupu +2% względnie, maksymalnie 80% wyceny. |
| B02 | Natura | Podstawy botaniki | I | K02 | — | 400 | Co trzeci własny zbiór gatunku daje dodatkową sztukę. |
| B03 | Rzemiosło | Dawne rzemiosło | II | K03 | — | 750 | Koszt napraw w kryjówce spada o 5% po rabacie warsztatu. |
| B04 | Miasto | Kartografia | II | K04 | — | 900 | Mapy kosztują o 10% mniej. Łączny rabat nie przekroczy 20%. |
| B05 | Handel | Sztuka negocjacji | III | K05 | B01 | 600 | Perswazja otrzymuje +2 pp w uprawnionych testach dialogu. |
| B06 | Natura | Zapomniane receptury | IV | K06 | B02 | 2000 | Dostęp do dwóch dodatkowych receptur z manuskryptów. |
| B07 | Rzemiosło | Kroniki mistrzów | IV | K07 | B03 | 1500 | Trening daje o 10% więcej doświadczenia. |
| B08 | Miasto | Historia bractwa | V | K08 | B04 | 3000 | Odblokowuje opcjonalne zlecenia archiwalne na tablicy. |

**Rozliczenia i granice premii**

- **B01.** Dla podstawowego skupu łupu 70% stawka po badaniu wynosi 71,4%. Za szafir o wycenie 450 paser zapłaci 321 po zaokrągleniu w dół. Zastosuj premię raz, przed limitem 80%. Nie zwiększa stałej ceny zamówienia, nagrody za kontrakt ani sprzedaży ekwipunku.
- **B02.** Od chwili badania licz odbiory według gatunku. Ogród nie daje premii wstecz. Osobny licznik ogrodu V może nałożyć się na piętnastym odbiorze. Brak ogrodu nie blokuje badania. Pokaż, że zastosowanie odblokuje się od siedziby IV.
- **B03.** Pomnóż koszt po rabacie pracowni przez 0,95 przed jedynym zaokrągleniem w górę na przedmiot. Lina przy podstawie 95 i stanie 0/100 w warsztacie IV kosztuje 13 zamiast 14. Nie obniżaj ilości materiałów, ulepszeń i usług miejskich.
- **B04.** Rabat −10% dotyczy zakupu map. Uwzględnij go we wspólnym limicie, bez ponownego mnożenia ceny. Nie podnosi wiarygodności i nie ujawnia pomieszczeń samodzielnie.
- **B05.** +2 pp do testu oznaczonego jako perswazja przed limitem 5–95%. Wynik 94% staje się 95%. Nie wpływa na ustaloną cenę, deterministyczną odpowiedź i wszystkie rozmowy niezależnie od typu.
- **B06.** Otwiera dwie osobne karty receptur, które wymagają jeszcze odczytania rękopisu. Nie zmieniaj dostępności istniejących 30 planów.
- **B07.** Pomnóż XP kwalifikowanego treningu przez 1,10, zaokrąglij w dół raz przy wypłacie, np. 80 → 88. Bez wpływu na XP skoku, zadania osobiste i nagrody archiwum.
- **B08.** Do puli generatora dochodzi opcjonalny typ „Depozyt z kroniki”. Przykład — znajdź wskazany odpis, potwierdź zgodność z wpisem i zwróć go zleceniodawcy. Wymagany dowód ma pewną dostępną drogę pozyskania. Zwykłe zasady terminu, nagród i niepowodzenia z LL-054. Brak automatycznego przyjęcia, gwarantowanego łupu i dodatkowego miejsca na tablicy. Żaden wynik nie blokuje dalszej gry.

**Dwa badania dodatkowe poza 8/8.** Propozycja dla nagrody Heleny „Księga Założycieli” to bezpłatne „Indeks fundatorów” od biblioteki IV, pozwalające zestawić już poznane wpisy według rodu i dzielnicy. „Księga bez autora” Archiwisty otwiera od IV bezpłatne „Porównanie charakterów pisma”, wyróżniające jawnie wspólne pochodzenie kopii. W obu przypadkach wykonaj osobny odczyt nagrody i świadome zatwierdzenie. Bez nowych faktów z nieznanych dokumentów, bez premii procentowej i bez wpływu na cenę pełnego drzewka.

## 5. Manuskrypty i rozszyfrowywanie dokumentów

Karta ma widoczną miniaturę, sygnaturę, źródło, rodzaj pisma, stan fragmentów, uprawnienie do odczytu, notatkę na marginesie oraz cenę tłumaczenia. Proponowane stany to odnaleziony, niekompletny, gotowy do badania, częściowo odczytany, odczytany i archiwalny. Brakująca karta ma konkretne osiągalne źródło. Nie wymagaj odtwarzania pełnego rękopisu do podstawowego kontraktu. Poniższe sygnatury stanowią autorskie łamigłówki w świecie gry.

| ID i rękopis | Dostęp i źródło | Wskazówka → znak | Odczyt | Tłumaczenie |
|---|---|---|---|---:|
| M01 Karta błękitnego szkła | I, kopia u Elizy po otwarciu Zielonej Fiolki lub odpis z czytelni miejskiej | Znak, który budzi miasto → Słońce | Szkliwo świtu | 150 |
| M02 Notatki z oranżerii | I, Flora lub kartoteka Heleny | Narzędzie skryby → Pióro | Atrament zielarki | 200 |
| M03 Rejestr opactwa | I, załącznik do zlecenia lub odpis u kronikarza | Znak wybijający godziny → Dzwon | Numer i data dostawy w granicach wersji wykazu | 300 |
| M04 Zwój bez daty | V, bezpłatny odpis w Archiwum tajemnic po jego otwarciu | Strażnik nocnego nieba → Księżyc | Wpis kolekcjonerski „Znak pierwszej czytelni” | 500 |

1. „Zbadaj” pokazuje tylko posiadane fragmenty. Dla uszkodzonej wersji proponujemy ułożyć trzy ponumerowane marginesy w kolejności wynikającej z widocznych odnośników. Jako alternatywę dla przeciągania udostępnij „Przesuń wyżej/niżej”. Każdy prawidłowy fragment zachowuje postęp.
2. Przy komplecie gracz dopasowuje jeden z czterech znaków do glosy. Błąd daje objaśnienie i kolejne podejście za 0, bez utraty oryginału, reputacji czy zaufania. Inteligencja może wskazać powiązaną notatkę, Przebiegłość porównać wcześniejszą pieczęć. Podpowiedź używa poznanych przesłanek. Każdy gracz ma drogę bez testu umiejętności.
3. Zamiast łamigłówki można wybrać tłumaczenie Archiwisty za dokładną cenę z tabeli. Nie zastępuje ono wymaganego oryginału, brakujących fragmentów ani poziomu dostępu. Rozwiązanie własne i płatne aktywują ten sam wynik. Po jednym zamknij drugą możliwość. Ponowny odczyt jest darmowy. Rekonstrukcja manuskryptu za 1000 w sanktuarium jest inną usługą.
4. Pokaż transkrypcję, wynik, ograniczenia i możliwe użycia. Odczyt nie poświadcza autentyczności ani aktualności. M03 potwierdza wpis dostawy, nie rozkład pomieszczeń i nie obecność osoby. Wersja po terminie zasila wyłącznie archiwum. Tłumaczenie kopii nie resetuje wieku źródła.

## 6. Studiowanie map

**Widok.** Obok planu przełączniki geometrii, połączeń, osób, obiektów, terminów i źródeł. Dostępne powiększenie, przesunięcie, wyrównanie dwóch arkuszy oraz tekstowy spis poznanych miejsc. Potwierdzenia oznacz ciągłym obrysem, pogłoski kreską, sprzeczności dwiema sygnaturami, brak danych znakiem zapytania. Nie pokazuj konturów ukrytych stref w pustych polach. Dotknięcie ujawnia źródło, czas, wersję, zakres i możliwość weryfikacji.

**Przykład tawerny.** Gracz zna plac, sień i izbę. Szkic otrzymany od Wandy sugeruje galerię. Dwa egzemplarze tego szkicu nadal mają jednego autora. Po porównaniu ze szczegółowym, aktualnym planem Samuela można potwierdzić galerię i oznaczony dziedziniec. Niepotwierdzone przejście, zawartość pomieszczeń i harmonogramy pozostają nieznane. Gdy plan nie obejmuje galerii, brak wpisu nie jest dowodem, że galeria nie istnieje. Nie rozstrzygaj sporu większością kopii.

**Studium architektury.** Wybierz dwa znane punkty odniesienia, np. sień i izbę, oraz tę samą wersję lokacji. Porównaj skale, daty i jawne połączenia. Pokaż listę zgodności, rozbieżności oraz propozycję „Przypnij pytanie do zwiadu”. Przy różnych wersjach pozwól obejrzeć zmianę historyczną, bez automatycznego przenoszenia geometrii. Zaznaczenie i porównanie dostępnych materiałów jest darmowe. Fakty z terenu nadal wymagają zwiadu lub innego uprawnionego źródła.

**Cena.** B = 10 + 4 × poziom kontraktu. Podstawowy plan kosztuje B, szczegółowy 2B, używany u Wandy 60% właściwej podstawy i pozostaje pogłoską. Cena końcowa = sufit z iloczynu podstawy, pozostałej części po zsumowaniu uprawnionych rabatów do 20% i jednego mnożnika H. Dla zwykłego sprzedawcy progi 0/25/50/75 dają 1/1,10/1,20/1,30. Mnożnik ×2 Informatora nie przechodzi na Samuela. Na II–III pomieszczenie daje 5%, na IV–V 10% łącznie. Do map dolicz B04 i ewentualny rabat Heleny, a potem zastosuj limit. Nie stosuj rabatu informacyjnego do budowy, ksiąg i opłat badawczych.

| Szczegółowa mapa K10, H0 | Kwota |
|---|---:|
| Bez rabatu | 100 |
| Biblioteka II lub III | 95 |
| Biblioteka IV lub V | 90 |
| Biblioteka IV i Kartografia | 80 |
| Jak wyżej przy H50 zamiast H0 | 96 |

Pokazuj cenę tylko za nowy zakres według wag LL-016. Przy braku nowych danych wyłącz zakup. Darmowa mapa Heleny zużywa uprawnienie dopiero po przyjęciu nowego planu podstawowego. Brak dopłaty różnicy za wybranie droższego wariantu bez osobnej oferty. Przypięcie do planera nie pobiera opłaty i nie dodaje karty. Po zmianie ważności zaznacz objęte ryzykiem kroki, zachowaj kolejność planu.

**Aktualność.** Przy nabyciu zapisz czas źródła, ID pochodzenia, wersję lokacji i umowy, naturalny limit, faktyczny koniec zdarzenia i wygaśnięcie kontraktu. Czytelnia III i IV daje +1440 minut, Archiwum V +2880 łącznie. Nie dodawaj obu. Proponujemy przyznać najwyższy poziom przy pierwszym zapisie danej wersji. Awans nie wskrzesza przeterminowanych danych. Helena przy 100 zaufania może wydłużyć jeden nadal aktualny wpis o 1440 minut raz na dzień świata, najwyżej raz na wersję. Kopie współdzielą znacznik. Dobra pamięć II korzysta ze wspólnej reguły LL-033, bez doliczania tej samej premii pod dwiema nazwami.

Koniec = najwcześniejszy z naturalnego końca po premiach, twardego terminu konkretnego źródła, faktycznego końca zdarzenia, zmiany wersji i końca umowy. Dla używanej mapy Wandy przyjmujemy twardy limit 2880 minut od powstania zgodnie z LL-036. Wygaśnięcie nie usuwa dokumentu z historii. Przykład — szkic z dnia 14 godz. 10.00 wygasa najpóźniej dnia 16 o 10.00, niezależnie od późniejszych odczytów. Wpis wykazu z ważnością 1440 min i Czytelnią III może trwać 2880 min, ale zmiana wykazu po godzinie kończy jego użyteczność po godzinie.

Archiwum V daje +5 pp dokładności przy generowaniu nowych pogłosek w limicie 60–95%. Zastosuj raz przy pierwszym losowaniu źródła. Nie poprawiaj starych relacji, nie przeliczaj potwierdzeń, nie wyświetlaj graczowi ukrytego prawdopodobieństwa. Wymagany fakt zwykłego kontraktu ma pewną ścieżkę również bez biblioteki.

## 7. Odkrywanie receptur

Jedna księga wiedzy dla biblioteki, warsztatu i laboratorium. Zwykła receptura przechodzi od wskazówki do zdobytego planu lub własnego odkrycia, potem do znanej wiedzy i wreszcie gotowości do wykonania. Znany plan może nadal wymagać stołu, umiejętności i składników. Wpisy 201–218 zachowują możliwość zakupu lub dwóch etapów badań alchemicznych. 219 pochodzi z pierwszego własnego zbioru Księżycowego kwiatu, 220 z próby Alchemii, 221–230 z warsztatu. Nie sprzedawaj planu już znanego ani nie pobieraj ponownie opłaty po odczytaniu kopii. Nabycie planu w połowie badań zamyka eksperyment bez drugiej nagrody.

**Nowa para opcjonalnych receptur.** Wymagane łącznie B06 oraz właściwy odczyt. Kolejność dowolna. Po spełnieniu obu warunków „Przepisz recepturę” zapisuje ją za 0. Użyj kluczy rozszerzenia poza istniejącą numeracją. Poniższe rezultaty są kosmetyczne i nie zwiększają siły mikstur.

| Wpis | Dokument | Wykonanie w warsztacie II | Wynik |
|---|---|---|---|
| archive.glaze • Szkliwo świtu | M01 | 1 Nocnica, 1 szkło, opłata 5 | Błękitna pieczęć jakości w księdze kolekcji |
| archive.ink • Atrament zielarki | M02 | 1 Srebrnolist, 1 atrament, opłata 5 | Zielona kaligrafia i ozdobna ramka zielnika |

Wytworzenie dekoracji jest jednorazowe i wymaga osobnej zgody w warsztacie. Po wykonaniu zmiana wyglądu jest darmowa. Bez sprzedaży, odzysku, porcji dodatkowej i tworzenia przedmiotu w torbie. Wyłącz wykonanie duplikatu. Nie wliczaj do bazowych 30 planów ani 20 preparatów.

## 8. Rozbudowa i ekonomia

| Poziom | Koszt kroku / suma | Zamknięte zlecenia | Odblokowanie |
|---|---:|---:|---|
| I Półka z księgami | 200 / 200 | 0 | Katalog, czytanie i pierwsze dwa badania |
| II Mała biblioteka | 500 / 700 | 0 | Informacje −5%, rzemiosło i kartografia |
| III Czytelnia | 1200 / 1900 | 1 | Ważność +1 dzień, negocjacje |
| IV Wielka biblioteka | 2800 / 4700 | 2 | Informacje −10%, kolejne badania i stanowiska specjalne |
| V Archiwum tajemnic | 6000 / 10 700 | 3 | Ważność +2 dni, dokładność pogłosek +5 pp, starożytne rękopisy |

Pokój nie może przekroczyć poziomu siedziby. I–II dostępne natychmiast po zapłacie. III–V wymagają wolnego miejsca w kolejce budowy. Każdy następny stopień zatwierdzaj osobno. Podczas rozbudowy zachowaj stare funkcje i archiwum. Zakończenie rozegranego kontraktu daje jeden krok także przy rzeczywistej porażce. Przejście dnia, trening, odtworzenie i porzucenie nie przyspieszają prac. Jeden kontrakt wieloetapowy daje jeden krok. Po aktywacji poziomu przelicz przyszłe ceny bez zmiany historii.

Budowa 10 700 i badania 9450 dają razem **20 150 złota**. Przy zakupie całego kompletu ośmiu tomów za 3950 łączny wydatek wyniesie **24 100**. Nie obejmuje kosztu samej siedziby ani opcjonalnych tłumaczeń. Sprawdź sens ekonomiczny premii. Przy K10 i bibliotece IV Kartografia oszczędza 10 na pełnym planie, więc zwraca się po 90 takich zakupach przy posiadanym atlasie lub po 130 z ceną książki. Przy już osiągniętym limicie rabatu oszczędność wynosi zero. Pokaż to przed badaniem i zweryfikuj opłacalność w LL-068.

## 9. Zapis i kryteria odbioru

Wersjonuj katalog tomów, map, dokumentów, węzłów i planów. Oddziel własność egzemplarza od przeczytanych rozdziałów, znanych receptur, badań i wiedzy o świecie. Zapisuj sygnaturę, wersję i pochodzenie, termin wypożyczenia, kaucję, postęp odczytu, stan budowy oraz uzyskane efekty. Przed zakupem sprawdź rewizje salda, cennika, źródła i wymagań. Przy zmianie przedstaw różnicę i ponowną zgodę. Wydatek, wynik i paragon mają jeden identyfikator operacji. Po wznowieniu zwróć poprzedni paragon zamiast pobierania złota i losowania drugi raz. Przy migracji zachowaj stare badania i trwale poznane plany, nawet przy nowym rodzicu w drzewku. Nieznane ID zachowaj do odzyskania. Nie kasuj wpisów.

| Test | Oczekiwany wynik |
|---|---|
| LIB01 | Biblioteka miejska dostępna od początku. Prywatna od siedziby II. Brak obowiązkowej kampanii. |
| LIB02 | Osiem unikalnych notatek i osiem badań bez cykli. Rodzic, próg, rozdział i środki weryfikowane osobno. |
| LIB03 | Suma 9450, budowa 10 700, ceny tomów 3950. Duplikat nie powiela efektu. |
| LIB04 | Zwrot kaucji tylko raz. Przekroczenie jawnego terminu zamyka dostęp bez utraty wcześniej poznanej wiedzy. |
| LIB05 | Przejście K10 z 90 na 80 po Kartografii. Przy H50 wynik 96. Limit osiągnięty przed badaniem daje 0 dodatkowego rabatu. |
| LIB06 | Powtórzenie kopii nie tworzy nowego źródła. Sprzeczne relacje nie odkrywają prawdy. Aktualizacja geometrii nie ujawnia harmonogramów. |
| LIB07 | +1440 lub +2880, bez sumowania. Nie przedłużaj kontraktu, szkicu Wandy poza jego limit lub zakończonego wydarzenia. |
| LIB08 | Błędny znak niczego nie zużywa. Odczyt samodzielny i płatny dają ten sam wynik raz. M04 wymaga V. |
| LIB09 | B06 przed i po odczycie M01/M02 działa identycznie. 219 i 220 zachowują właściwe źródła. |
| LIB10 | Rozbudowa zachowuje dotychczasowe funkcje. Rozliczenie etapów i ponowny odczyt raportu nie przyspieszają prac. |
| LIB11 | Przerwanie zapisu przy badaniu, zakupie, tłumaczeniu i zwrocie kaucji nie dubluje wydatku ani premii. |
| LIB12 | PL/EN na urządzeniu, powiększony tekst, czytnik, alternatywa dla przeciągania, obsługa bez koloru i przywracanie fokusu. |

**Makieta HTML.** Przykładowy profil otwiera bibliotekę IV. Dostępne są osiem tomów, osiem węzłów, cztery zagadki, plan tawerny, pięć przykładowych pozycji katalogu i scenariusz budowy od II. „Rozlicz zlecenie” izoluje postęp budowy. „Dzień +1” zmienia datę demonstracyjną. Zmiana scenariusza lub odświeżenie resetuje dane. Makieta upraszcza obrazy dokumentów, daty i źródła. Pomija pełne wypożyczenia, relacje, implementację dodatkowych badań, wieloetapowe odtwarzanie fragmentów, zapis profilu oraz rzeczywiste sceny Godot. LIB01–12 to kryteria przyszłego odbioru.
