## Magazyn złodzieja i zarządzanie ekwipunkiem • projekt solo offline v1

### 1. Cel i granice

Magazyn służy do znalezienia rzeczy, oceny zamiany, przygotowania konfiguracji i decyzji o sprzedaży. Otwórz go ze skrzyni w kryjówce, z panelu powrotu, z brakującego zasobu w planerze, warsztatu i karty oferty kupca. Po powrocie zachowaj miejsce wejścia, zaznaczoną rzecz, przewinięcie i filtr. Jeżeli rzecz zniknęła, zaznacz najbliższą dostępną pozycję i podaj przyczynę. Otwarcie nie zmienia czasu, nie rozlicza ponownie skoku i nie odnawia oferty.

Źródła — [katalog i ścieżki](https://github.com/shivetay/ll/issues/34#issuecomment-7692356131), [ekonomia](https://github.com/shivetay/ll/issues/34#issuecomment-7692920805), [pomieszczenia](https://github.com/shivetay/ll/issues/34#issuecomment-7693220624), LL-007, LL-010, LL-011, LL-017, LL-023, LL-025, LL-033, LL-034, LL-036, LL-038 i LL-040. Zachowujemy grę solo po samouczku bez kampanii i PvP. Propozycjami v1 do sprawdzenia są układ, zachowanie filtra i koszyka, sposób liczenia czynnych części, usługa identyfikacji i zasady przywracania konfiguracji.

### 2. Kompozycja widoku

Telefon poziomo 1280 × 720, skala uwzględnia bezpieczny obszar. Nagłówek 72 px — „Wróć”, poziom magazynu, zajęte miejsca, kwota dostępna i skrót odbioru. Filtry 64 px. Środek 496 px — po lewej ok. 760 px na siatkę i wyszukiwarkę, po prawej 520 px na kartę, porównanie lub koszyk. Dolne 88 px — przyciski postaci, konfiguracji i działania związane z aktywnym trybem. W grze przewijaj listę wewnątrz panelu. Na węższych ekranach otwórz szczegóły na całej szerokości z widoczną drogą powrotu do pozycji. Makieta przeglądarkowa rozwija sekcje poniżej siatki, żeby można było zobaczyć cały układ.

- Przyciemnione drewno, przetarte przegródki, skóra, okucia i matowy mosiądz. Ikony pixel art z twardą krawędzią, bez efektów świetlnych zasłaniających liczby. Pole ikony 48 lub 64 px. Wybrany przedmiot ma podwójny obrys oraz widoczny stan zaznaczenia. Przedmiot w koszyku ma haczyk z liczbą, ulubiony gwiazdkę, chroniony romb z powodem w karcie. Wskaźniki mogą współistnieć.
- Siatka domyślnie 6 kolumn, 4 pełne rzędy na ekranie odniesienia, przewijanie pionowe. Pole zwęża się tylko do granicy 48 dp, przerwy min. 8 dp. Nie rozciągaj wielkiego przedmiotu na kilka komórek. Jeden zajęty slot przedstawia jeden egzemplarz lub jeden zgodny stos. Przy 250 miejscach wyświetlaj widoczne wiersze z małym zapasem. Widok listy oferuje pełną nazwę i kolumny liczbowe.
- Lewy górny róg to litera rzadkości, prawy ilość, przy dolnej krawędzi pasek trwałości i krótka nazwa. Brak trwałości oznacz brakiem paska. Wartość 0/100 pokaż jako „Niesprawny”. Krótkie naciśnięcie wybiera rzecz, drugie otwiera szczegóły. Założenie, podział i sprzedaż wymagają nazwanych działań. Przytrzymanie oferuje skróty z alternatywą przyciskową.
- Przejście do magazynu ze szkicu filtruje zgodne rzeczy i pokazuje „Dla kroku …”. Wyczyszczenie usuwa filtr, zachowuje szkic. Wariant sprzedaży zastępuje zwykły wybór zaznaczeniem. Wyraźny nagłówek „Sprzedaż zbiorcza” i „Wróć do kart” chronią przed pomyleniem trybów.
- Przeniesienie ikony trwa do 160 ms, porównanie podświetla zmienione wiersze, nowa tożsamość łupu pojawia się po zapisaniu wyniku. Sygnał monet dopiero po potwierdzonym wpływie. Tryb ograniczonego ruchu pokazuje wynik natychmiast. Czytnik odczytuje pozycję, pełną nazwę, ilość, klasę, stan, wybranie, ochronę i dostępne czynności. Nie komunikuj każdego przesunięcia siatki. PL/EN i duży tekst obsługiwane także w potwierdzeniach.

### 3. Pojemność i własność

| Poziom | Nazwa | Miejsca | Konfiguracje | Cena poziomu |
|---|---|---:|---:|---:|
| I | Drewniana skrzynia | 40 | 5 | 0 |
| II | Regały | 70 | 6 | 150 |
| III | Magazyn | 110 | 7 | 450 |
| IV | Wielki magazyn | 160 | 8 | 1200 |
| V | Arsenał złodzieja | 250 | 10 | 2500 |

Obowiązują warunki siedziby LL-034. Budowa nie odbiera dotychczasowych funkcji. Przedmioty umowy, kolekcje, receptury i nagrody mistrzowskie korzystają z odrębnych sekcji bez kosztu miejsca. Odbiór jest bezpieczną kolejką dla nadmiaru nagród. Nie pozwalaj dobrowolnie przenosić zwykłych zapasów do odbioru jako dodatkowej skrzyni. Dla sprzętu z odbioru wymagaj przyjęcia przed użyciem. Dopuszczona sprzedaż odebranego w sensie własności łupu bezpośrednio u kupca pozostaje możliwa według LL-034.

Każdy egzemplarz ma jedno aktualne miejsce — magazyn, postać, torba, odbiór, depozyt, album lub zamknięta historia. Zakładki są filtrami. Wskaźnik „30/70” liczy miejsca, a „12 z 30” wyniki filtra. Zaznaczenie ulubionego, rezerwacja szkicu i wycena nie kopiują rzeczy. Zmiana sortowania nie przestawia fizycznych ID.

**Stosy i przenoszenie.** Wytrychy do 5, ten sam eliksir, wosk użytkowy i zwykłe jednorazowe do 3, narzędzia indywidualne po 1. Dla magazynu użyj limitu definicji, w razie braku przyjmij limit torby. Zgodność obejmuje definicję, wariant, jakość, właściciela, możliwość obrotu i termin. Oddziel materiał „Wosk” od „Porcji wosku”. Przy własnej produkcji zachowaj koszt i pochodzenie każdej partii. Nie mieszaj w jednym wierszu sprzedaży sztuk o różnych zasadach skupu. Podział zachowuje łączną ilość i wymaga miejsca na dodatkowy stos. Przelicz stan końcowy całej operacji przed zmianą. Pełny magazyn dopuszcza zamianę jeden za jeden. Zdjęcie bez zamiennika wymaga miejsca. Przy zmianie torby gracz wskazuje, co odłożyć. Konflikt pojemności zatrzymuje całą zamianę z listą nadmiaru.

### 4. Wyszukiwanie i sortowanie

Podstawowe zakładki — wszystkie, sprzęt, zapasy, łup, nieznane, ulubione. Pełny widok dodaje nowe po wizycie, na postaci, do odbioru, zadaniowe, kolekcje i do naprawy. Filtry szczegółowe — miejsce, slot, rodzina przedmiotu, ścieżka, komplet, rzadkość, premia, uszkodzenie, związek z planem i dopuszczenie do sprzedaży. W obrębie jednej grupy wybory łącz alternatywnie, pomiędzy grupami wymagaj zgodności ze wszystkimi. Aktywne kryteria mają indywidualne usuwanie i „Wyczyść filtry”.

- Szukaj po widocznej nazwie, nazwie slotu, kompletu i znanych efektach. W docelowej grze ignoruj wielkość liter, dodatkowe odstępy i brak polskich znaków. Dla „łup” i „lup” zwracaj te same jawne wpisy. Nie wyszukuj po ukrytej definicji, zagranicznej nazwie sekretu ani identyfikatorze katalogu.
- „Ostatnio dodane” sortuje po zdarzeniu uzyskania, dalej po stabilnym ID. Powrót z torby nie odświeża daty. Pozostałe porządki to nazwa lokalna A–Z, rzadkość M→P, skup jednostkowy, łączny skup stosu, ilość, procent trwałości rosnąco i wartość użytecznej premii dla wybranej ścieżki. Przy remisie stosuj wcześniejszy porządek i jawne ID.
- Nieznana cena trafia do grupy „Bez wyceny” po liczbach, także przy kierunku rosnącym. Nie przypisuj jej wartości 0. Podobnie rzeczy bez trwałości nie wyprzedzają uszkodzonego sprzętu. Sortowanie po skupie nie traktuje przedmiotu chronionego jako dostępnego dochodu.
- Po operacji zachowaj zaznaczenie po ID także przy zmianie kolejności. Jeżeli przedmiot wypadł z filtra, pokaż krótkie wyjaśnienie i możliwość przejścia do nowej grupy. Pusta lista ma komunikat i przycisk wyczyszczenia filtrów. Pusty magazyn nie sugeruje zakupu, jeśli dostępne są dostawy w odbiorze.

### 5. Karty przedmiotów

| Rodzaj | Dane główne | Działania kontekstowe |
|---|---|---|
| Sprzęt | Slot, rzadkość, stopień, trwałość, bazowe i efektywne premie, komplet | Porównaj, załóż lub zdejmij, ulubione, warsztat |
| Narzędzie | Liczba użyć albo trwałość, zgodne karty, wymagania szkicu | Spakuj, sprawdź braki, napraw, odłóż |
| Materiał | Ilość wolna i zarezerwowana, źródło, zgodne receptury | Podziel, połącz, pokaż w warsztacie |
| Eliksir i użytkowe | Ładunki, czas działania, konflikty i limit aktywacji | Dodaj do torby lub szkicu, bez zużycia w magazynie |
| Rozpoznany łup | Wycena, aktualny skup, specjalna oferta, zwolnienie przez umowę | Porównaj kupców, oznacz, dodaj do koszyka |
| Nierozpoznany łup | Tylko jawny opis, pochodzenie, dozwolone metody, koszt i termin | Rozpoznaj, zleć wycenę albo zachowaj |
| Kwit lub depozyt | Umowa, etap, właściciel, odbiorca, obowiązek zwrotu | Przejdź do umowy, bez sprzedaży i rozkładu |
| Kolekcja i receptura | Źródło, status poznania, brakujące jawne elementy | Album albo warsztat |

Karta pełna dodaje historię egzemplarza z linkiem do LL-025, ograniczenia i ich przyczyny. Dla rzeczy zablokowanej pokaż sposób usunięcia blokady, o ile istnieje. Nie usuwaj informacji o zużyciu przy zmianie zakładki. Dla rzeczy niewystawianej w skupie nie pokazuj sztucznej ceny.

| Kod | Nazwa | Akcent | Maksymalne ulepszenie |
|---|---|---|---:|
| P | Pospolity | Szary #A6A6A6 | +2 |
| N | Niepospolity | Zielony #65C466 | +3 |
| R | Rzadki | Niebieski #4B9DFF | +5 |
| E | Epicki | Fioletowy #B36BFF | +7 |
| L | Legendarny | Złoty #FFB52E | +10 |
| M | Mityczny | Karmazynowy #F04455 | +10 |

Rzadkość pokazuj tylko rzeczom z określonym kodem. Nie zgaduj klasy z wyceny. Użyj także kształtu narożników i litery. Obowiązuje niższy limit rzadkości i warsztatu.

### 6. Porównanie całej postaci

Pokaż 12 miejsc — głowa, twarz, tułów, plecy, dłonie, nogi, stopy, pas, szyja, palec I, palec II i torba. Przebranie zlecenia, miejsca wyprawy 4–7, sakiewka, udźwig i sekcja rzeczy powierzonych pozostają osobne. Kliknięcie zajętego miejsca zawęża siatkę do zgodnych kandydatów. Przy pustym miejscu pokaż porównanie z zerem premii tego slotu. Dla pierścienia pokaż obie zamiany i wymagaj wyboru, gdy oba miejsca są zajęte. Nie zdejmuj automatycznie cenniejszego pierścienia.

**Obliczenie.** Na wspólnej wersji profilu utwórz A, stan bieżący, i B, kopię z proponowaną zamianą. Oblicz od początku cały profil dla obu. Zachowaj identyczny kontekst wybranej karty, aktywne efekty i obciążenie. Dla każdego skalowalnego bonusu uwzględnij +5% jego wartości bazowej za stopień ulepszenia. Trwałość 0 wyłącza efekt, powyżej 0 do 25% włącznie daje połowę premii liczbowej, powyżej 25% pełną. Do 50% włącznie wyświetl ostrzeżenie. Nie zwiększaj ani nie dziel na pół liczby miejsc, prób, reguł i efektów unikalnych.

Zbierz premie z jednoznacznych źródeł, uwzględnij komplet i ograniczenia LL-033. Limity obejmują test 5–95%, maks. 4 reguły, 7 miejsc, udźwig 10, rabat zakupowy 20%, premię skupu wyposażenia 25%, skup łupu 80%, 2 aktywne eliksiry i redukcję przyrostu F 50%. Dalsze limity per statystyka według katalogu. Zmiana = wartość B po limitach minus wartość A po limitach. Użyj precyzji gry. Zaokrąglaj w prezentacji. Jednostki procentowe względne, punkty procentowe testu, liczby sztuk i sekundy mają osobne wiersze.

- Na początku pokaż wyłącznie zmiany. „Rozwiń” pokazuje bazę, efekt kondycji sprzętu, komplet, limit i niewykorzystaną część. Każdy wiersz ma ocenę „lepiej”, „gorzej” lub „bez zmiany”. Zmniejszenie hałasu jest korzystne. Dla efektu sytuacyjnego wymień warunek. Przy braku danych pokaż „Zależy od celu”, bez odczytu ukrytego świata.
- Zmiana funkcji ma pierwszeństwo przed liczbami. Wskaż utracony efekt unikalny, przekroczenie udźwigu, brakujące miejsce, zużytą premię, utracony slot B albo niedostępną kartę w szkicu. Zachowaj szkic z błędem. Nie kasuj kroku. Plan zamrożony na czas wizyty jest niedostępny do edycji.
- Przykład — lniany kaptur nr 1 daje −3% widoczności w cieniu. Kaptur północy nr 37 daje −8%. Już założona maska nr 38 tworzy z nowym kapturem dwie części Cienia. Hałas ruchu z płaszcza i butów zmienia się z −6% na −11%. Po zdjęciu kaptura wracają poprzednie wartości. Przy aktualnym teście 93% i premii +5 pp końcowa wartość to 95%, zysk +2 pp, pozostałe 3 pp ponad limitem.

### 7. Komplety i zapisane konfiguracje

Komplet oznacza rodzinę przedmiotów. Licz różne identyfikatory części założonych i działających. Proponujemy, aby 0% trwałości nie liczyło się do progu, a dodatnia trwałość liczyła się jako jedna część. Przy 1–25% redukuj osobistą premię liczbową przedmiotu, bez ponownego mnożenia premii całego kompletu. Druga kopia tej samej części nie podnosi licznika. Progi 2, 4 i 6 kumulują się, każdy raz. Można mieszać rodziny.

| Komplet i ścieżka | 2 części | 4 części | 6 części |
|---|---|---|---|
| Cienia · Ukrywanie | Hałas −5% | Skradanie +10% | Dodatkowa reakcja ukrycia raz na skok |
| Lisa · Przebiegłość | Wymówki +5 pp | Czas tożsamości +20% | Powtórzenie pierwszej nieudanej wymówki |
| Tytana · Siła | Przyrost F −10% | Udźwig +1 | Czasowe zniesienie kary przeciążenia na końcu powrotu |
| Zegarmistrza · Mechanizmy i pułapki | Trwałość narzędzi +10% | Testy techniczne +5 pp | Pierwsza interakcja techniczna bez kosztu trwałości |
| Alchemika · Alchemia | Czas mikstur +5% | Siła mikstur +10% | Ulepszony wariant jednej przygotowanej mikstury |
| Archiwisty · Inteligencja | Dokładność pogłosek +5 pp | Ważność informacji +1 dzień | Dodatkowy wariant do porównania w próbie |
| Arystokraty · Charyzma | Ceny zakupu −5% | Perswazja +10 pp | Dodatkowa opcja dialogowa na wydarzeniach |
| Klucznika · Ślusarstwo | Zużycie wytrychów −10% | Czas otwierania −10% | Pierwsza nieudana próba bez kosztu wytrycha |
| Rysia · Zręczność | Równowaga +10% | Interakcje +10% | Dodatkowa próba akrobatyczna raz na skok |

Panel kompletu pokazuje osobno „Założone”, „Posiadane” oraz „Brakuje”. Wymienia najbliższy próg, części uszkodzone i znane źródła pozyskania. Nie zdradza niepoznanej nagrody. Zmiana stroju po próbie nie przywraca zużytej zdolności w zapisie wizyty. Akcji nie wolno rozliczyć dwa razy, gdy identyczne zwolnienie z kosztu nadaje drugi efekt.

**Konfiguracja gracza** przechowuje nazwę, ikonę, 12 odwołań do egzemplarzy, opcjonalne przebranie, oczekiwane stosy z ilościami, preferencje sakiewki i identyfikator wariantu planu. Nie rezerwuje rzeczy sama z siebie. Zachowuje intencje, bez zapisywania trwających efektów, aktualnej ceny, stanu zużycia jako gwarancji czy wyniku testu. Jeden egzemplarz może należeć do wielu szablonów, ale być założony tylko w jednym miejscu.

- „Zapisz jako”, „Zmień nazwę”, „Zaktualizuj”, „Porównaj”, „Duplikuj” i „Usuń konfigurację”. Nadpisanie wymaga pokazania różnic. Usunięcie nie usuwa przedmiotów. Przy pełnym limicie zaproponuj wybór rekordu do zastąpienia. Nie zastępuj ostatniej konfiguracji automatycznie.
- Na poziomach I–IV wyświetl listę potrzeb i prowadź po zamianach ręcznie. V umożliwia „Skompletuj” z własnych zasobów. Najpierw dokładny egzemplarz, potem jawna sugestia zgodnego zamiennika. Gracz potwierdza każdą zmianę specyfikacji. Nie kupuj, nie naprawiaj i nie opróżniaj stosów innych umów w tle.
- Dla brakujących i zablokowanych rzeczy podaj powód oraz miejsce rozwiązania. „Zastosuj dostępne” wymaga jawnego podglądu niepełnego zestawu i pozostawionych slotów. Wykonaj zatwierdzoną partię atomowo. Plan musi przejść ponowną walidację po zmianie. Sprzedaż powiązanej rzeczy zostawia odnośnik z etykietą „Brakuje”.

### 8. Identyfikacja łupu

Oddziel tożsamość rzeczy, informację o wartości i prawo do sprzedaży. Przedmiot rozpoznany może pozostawać powierzony. Znana nazwa nie gwarantuje wyceny. Każda zmiana stanu ma źródło, czas, wersję i zakres.

| Stan | Widok | Następna czynność |
|---|---|---|
| Nieznany | Neutralna sylwetka, nazwa opisowa, jawne miejsce pozyskania | Sprawdź dostępne metody. Bez klasy, ceny, prawdziwego obrazu i koszyka. |
| Rozpoznany | Znana nazwa i potwierdzone cechy | Poproś o wycenę, jeśli brak kwoty |
| Oszacowany | Jawny przedział ze źródłem i terminem | Porównaj z potwierdzeniem. Nie używaj środka zakresu jako ceny sprzedaży. |
| Potwierdzony | Wycena w chwili potwierdzenia, źródło i ważność | Przy zwolnieniu przez umowę pobierz aktualną ofertę kupca |
| Wycena wygasła | Nazwa pozostaje, kwota historyczna z datą | Odśwież cenę przed sprzedażą. Nie płać ponownie za samą nazwę. |

**Propozycja usług v1.** Oględziny w skrzyni kosztują 0 minut i 0 złota, pokazują wyłącznie cechy dostępne w zapisie. Własny test A40 w uprawnionym punkcie I31 zajmuje 15 minut w ramach odpowiedniej wizyty, baza Inteligencji 55%. Sukces daje przedział, porażka zachowuje wcześniejszy szacunek. Nie można ponawiać go bezkosztowo przez zamykanie panelu. Obecny ekspert I35 potwierdza wartość w 15 minut bez rzutu zgodnie z A40. Dla usługi miejskiej poza wizytą proponujemy bezpłatną standardową wycenę dopuszczonego łupu u dostępnego pasera przy przygotowaniu skupu, w 0 minut zgodnie z handlem LL-007. Przed sprzedażą gracz widzi ofertę i może odmówić. Nie pobieraj opłaty za samo sprawdzenie ceny.

Skarbiec III daje prywatną wycenę przed sprzedażą. Proponowana obsługa zwykłego nierozpoznanego łupu — wybierz egzemplarz, pokaż koszt 0/0, potwierdź i ujawnij nazwę oraz wycenę w kryjówce. Dla materiału wymagającego specjalisty wskaż jego usługę i rzeczywiste warunki. Nie omijaj zgody kontraktu ani odblokowania kolekcji. Potwierdzenie nie przenosi własności, nie sprzedaje rzeczy, nie przyznaje XP i nie odsłania nowych miejsc. Wycenę zbiorczą ogranicz do uprawnionych pozycji z tą samą metodą i wyraźnym podsumowaniem kosztów.

Przy każdej metodzie wynik dotyczy istniejącego egzemplarza. Dwa identyczne jawne opisy mogą wskazywać różne ukryte rzeczy, lecz muszą identycznie wyglądać w wyszukiwarce, filtrach, sortowaniu i opisach dla czytnika. Nie dawaj dostępu do tajnych danych w nazwach plików UI, polach podpowiedzi ani przez sumę koszyka. Przy ponownym otwarciu nie losuj zawartości. Demonstrator zawiera dwa przygotowane przykłady, nie jest mechanizmem ochrony plików gry.

### 9. Sprzedaż zbiorcza

1. **Wybór.** Uruchom tryb sprzedaży. Pokaż aktywnego kupca, dostępny portfel i stan zasobów. Wybierz dowolne sztuki lub „Zaznacz dostępne”. Polecenie obejmuje wyłącznie widoczne pozycje dopuszczone do skupu. Zmiana filtra zachowuje koszyk i pokazuje liczbę pozycji poza filtrem. Przycisk „Pokaż zaznaczone” wyświetla wszystkie. Zmiana sortowania nie rozszerza wyboru.
2. **Ochrona.** Wyklucz rzeczy noszone, zamrożone na wizytę, powierzone, niewycenione, ulubione, zastrzeżone przez aktywny plan, ostatnie niezbędne podstawowe narzędzie, wypożyczenia, receptury, kolekcje, relikty, nagrody mistrzowskie i mityczne. Zostaw co najmniej jedną chronioną sztukę także przy wielu stosach. Pokaż osobne powody i liczbę pominiętych sztuk. Chronionego przedmiotu nie odblokowuj w samym potwierdzeniu.
3. **Ilość.** Ręczne zaznaczenie dodaje jedną sztukę. Zaznaczenie zbiorcze dodaje wolną liczbę. Przyciski minus, plus, „Maks.” i pole liczby, zero usuwa wiersz. Zablokuj ilości ujemne, ułamkowe i większe od dostępnych. Jeżeli rezerwacja obejmuje część stosu, sprzedaj wyłącznie nadwyżkę. Oddziel grupy z inną ceną lub kosztem pochodzenia.
4. **Oferta.** Pokaż cenę jednostkową, liczbę, wynik wiersza, źródło premii, ważność specjalnej oferty, kupca, ilość zwalnianych miejsc, kompletne saldo przed i po oraz nazwy konfiguracji tracących części. Ostrzegaj przed zbyciem ostatniej posiadanej części kompletu. Nie łącz ofert dwóch sprzedawców bez osobnego potwierdzenia u każdego. Jeżeli usługa wymaga wizyty, zachowaj wybór w drodze do miasta.
5. **Potwierdzenie.** „Przejrzyj sprzedaż” prezentuje wszystkie wiersze, także spoza filtra. Domyślne „Wróć” nic nie zmienia. „Sprzedaj N sztuk za X złota” sprawdza jeszcze raz obecność, dostęp, własność, liczbę, stan, uprawnienie do premii i ważność. Po zmianie pokaż różnicę i poproś o nową akceptację. Przy braku jednej rzeczy nie sprzedawaj reszty bez zgody.
6. **Księgowanie.** W jednej operacji przenieś lub odejmij sztuki, zaksięguj wpływ, zamknij wykorzystaną okazję, odśwież wolne miejsca, odwołania w zestawach i zapis historii. Nie usuwaj pozostałych sztuk. Podwójne dotknięcie zwraca istniejące potwierdzenie. Po zatwierdzeniu brak anulowania ekonomicznego. Archiwalny raport nadal pokazuje stan w chwili poprzedniego powrotu. Handel trwa 0 minut i nie zmienia F.

### 10. Ceny i przykłady

Podstawa skupu za sztukę według LL-035 wynosi 35% dla sprzętu, 30% dla narzędzi i przebrań, 40% dla materiałów, 25% dla użytkowych i 20% dla mikstur. Użyj ceny bazowej katalogu. Zastosuj jeden mnożnik uprawnionych premii względnych, maks. +25%, i rzeczywisty udział pozostałej trwałości. Dla rzeczy bez zużycia udział wynosi 1. Zaokrąglaj w dół na końcu ceny jednej sztuki. Dopiero potem pomnóż przez ilość. Ulepszenia nie podwyższają ceny skupu. Nie dodawaj zwyżki H. Własna produkcja ma dodatkowy limit na sztukę równy zaokrąglonym w dół 40% rzeczywistego kosztu partii podzielonym przez faktyczny uzysk. Brak wyceny nie uprawnia do sprzedaży za zero.

Skarbiec II–III daje +3%, IV +6%, V +10% do ceny sprzedaży wyposażenia. Stosuj najwyższy osiągnięty poziom, bez sumowania. Chodzi o premię względną. Kaptur północy o bazie 740 i pełnej trwałości przy Skarbcu III daje floor(740 × 0,35 × 1,03) = 266 złota. Miękkie trzewiki 80/100 przy bazie 210 dają floor(210 × 0,35 × 1,03 × 0,8) = 60. Nie stosuj połowy premii użytkowej jako drugiego potrącenia ceny.

Łup liczy się z potwierdzonej wyceny, zwykle 70%, najwyżej 80%. Specjalna oferta kolekcjonera ze Skarbca V występuje raz na trzy zakończone zlecenia dla kwalifikującej się kategorii. Z ofertą O01 LL-036 porównaj ceny, wybierz wyższą dopuszczalną, nie sumuj obu. Specjalne uprawnienie do jednej rzeczy nie obejmuje automatycznie pełnego stosu.

**Koszyk kontrolny.** Broszka 120 × 70% daje 84, denary 60 × 70% dają 42, sakiewka 140 × 70% daje 98. Razem 224. Ulubiony puchar oraz dwa nieznane łupy pominięte. Z trzech sztuk miedzi sprzedaj dwie po floor(8 × 0,40) = 3. Suma 230, saldo 200 → 430. Pozostaje jedna miedź i zwalniają się trzy miejsca, 30/70 → 27/70. Przy anulowaniu nadal 200 i 30/70.

### 11. Zapis i testy odbioru

Definicja katalogu zawiera stabilny klucz, rodzinę, sloty, rzadkość, efekty, część kompletu, stos i reguły obrotu. Egzemplarz przechowuje własne ID, miejsce, właściciela, ilość, stan wiedzy, trwałość, ulepszenia, pochodzenie, ograniczenia i rewizję. Konfiguracja wskazuje ID egzemplarzy i ilości. Koszyk jest podglądem z rewizją inwentarza, ceny i usługi. Zapis sprzedaży ma transaction_id, wiersze, stan przed i po oraz powiązane oferty. Odczyt po restarcie nie ponawia wypłaty. Przy konflikcie rewizji pokaż co się zmieniło. Migracja nie przelicza historycznych cen. Przedmiot bez odczytywalnej definicji zachowaj w bezpiecznym odbiorze z diagnostyką, bez umożliwienia sprzedaży.

| Test | Oczekiwany wynik |
|---|---|
| M01 | Każdy próg magazynu 40/70/110/160/250 i 5/6/7/8/10 konfiguracji. Przepełnienie bez utraty sztuk. |
| M02 | Zamiana przy pełnej skrzyni, podział i scalanie, oddzielne partie. Suma sztuk bez zmian. |
| M03 | Zmiana torby, miejsca specjalistyczne i wybranie obu palców. Jedno ID nie może jednocześnie obsadzić dwóch slotów. |
| M04 | Kaptur i maska, progi 2/4/6, utrata progu po zamianie, uszkodzenie, duplikat części, dwa różne komplety. |
| M05 | Test 93+5 daje 95. Sprawdź stan 0/1/25/26/50/51/100, wartości ujemne oraz rozróżnienie % i pp. |
| M06 | Konfiguracja brakująca, sprzedana, zarezerwowana, pełen limit zapisów i konflikt dwóch wersji. Brak automatycznego zakupu. |
| M07 | Identyczna jawna wiedza o dwóch tajnych rzeczach daje identyczne zachowanie indeksu i czytnika. Szukanie „Szafir” nie wskazuje nierozpoznanego egzemplarza. |
| M08 | Rozpoznanie, anulowanie, wygaśnięcie wyceny, ponowienie i obowiązek zwrotu. Jeden stan przedmiotu, brak automatycznego skupu. |
| M09 | Filtry i sześć sortowań z remisem, wyszukiwanie bez znaków diakrytycznych. Podstawowe porządki nie zmieniają zaznaczeń. |
| M10 | Sprzedaż kontrolna 230 daje 430 w portfelu i 27 miejsc zajętych. Ostatnie narzędzie pozostaje także przy rozbiciu stosów. |
| M11 | Wybór ukryty po zmianie filtra, zmiana ulubionego i sprzedaż części konfiguracji dają widoczny pełny przegląd. |
| M12 | Wygaśnięcie O01 i zmiana kupca wymagają nowego zatwierdzenia. Rozgłos nie modyfikuje skupu. |
| M13 | Wyroby własne, trwałość, zaokrąglenie na sztukę, limit premii i jedna sztuka specjalnego skupu. |
| M14 | Dwuklik, przerwanie zapisu, ponowne otwarcie i próba sprzedaży w trakcie wizyty. Brak utraty rzeczy i duplikacji pieniędzy. |
| M15 | PL/EN, duża czcionka, sterowanie bez gestów, czytnik, wyciszenie i tryb statyczny. |
| M16 | Przy 250 zajętych miejscach sprawdź płynność przewijania i p95 filtrowania na telefonie. Proponowany cel do kalibracji to 100 ms od zmiany filtra. |

**Zakres makiety.** Lokalny HTML zawiera 30 pozycji magazynu oraz 12 miejsc postaci, Regały II i Skarbiec III. Obejmuje przykład pełnego kompletu Cienia, wybór palca, porównanie dostępnych statystyk, zapisywanie i podgląd konfiguracji, sześć sortowań, rozpoznanie dwóch łupów, koszyk i potwierdzenie. Korzysta z przykładowych pojedynczych ID, bez pełnego zapisu gry. Pozostałe komplety, pełne wyszukiwanie, wszystkie źródła premii, warsztat, stosy różnych partii, automat V, usługi miejskie i integracja z Godot pozostają do implementacji. M01–M16 są warunkami odbioru gry.
