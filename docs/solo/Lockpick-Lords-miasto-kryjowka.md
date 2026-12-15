# Od skarbca do kroniki • dziesięć widoków solo

Po szkoleniu gracz wraca do kryjówki i sam ustala kolejny cel. Może przejrzeć bilans, przygotować się do wyprawy lub pojechać do miasta. Zlecenia mistrzowskie i list za dziewięć prób pozostają dobrowolnymi wyzwaniami. Nie ma obowiązkowej kampanii, najazdów ani gry sieciowej.

[Uruchom lokalnie](Lockpick-Lords-miasto-kryjowka.html). Wszystkie zakładki korzystają z jednego profilu w pamięci. GitHub pokazuje kod HTML. Po pobraniu katalogu otwórz plik w przeglądarce. Odnośniki ze strzałką otwierają starsze, niezależne demonstratory.

| Widok | Makieta | Podgląd | Powiązanie |
|---|---|---|---|
| 1. Skarbiec | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#skarbiec) | [PNG](Lockpick-Lords-skarbiec.png) | [LL-035](https://github.com/shivetay/ll/issues/35) |
| 2. Gabinet informatora | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#informator) | [PNG](Lockpick-Lords-informator.png) | [LL-034](https://github.com/shivetay/ll/issues/34) |
| 3. Sypialnia | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#sen) | [PNG](Lockpick-Lords-sen.png) | [LL-034](https://github.com/shivetay/ll/issues/34) |
| 4. Kryjówka | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#kryjowka) | [PNG](Lockpick-Lords-kryjowka.png) | [LL-034](https://github.com/shivetay/ll/issues/34) |
| 5. Mapa miasta | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#miasto) | [PNG](Lockpick-Lords-miasto.png) | [LL-036](https://github.com/shivetay/ll/issues/36) |
| 6. Kupcy i sklepy | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#kupcy) | [PNG](Lockpick-Lords-kupcy.png) | [LL-035](https://github.com/shivetay/ll/issues/35) |
| 7. Tawerna | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#tawerna) | [PNG](Lockpick-Lords-tawerna.png) | [LL-036](https://github.com/shivetay/ll/issues/36) |
| 8. Gildia złodziei | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#gildia) | [PNG](Lockpick-Lords-gildia.png) | [LL-033](https://github.com/shivetay/ll/issues/33) |
| 9. Sala Legend | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#legendy) | [PNG](Lockpick-Lords-legendy.png) | [LL-033](https://github.com/shivetay/ll/issues/33) |
| 10. Kronika kariery | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#kronika) | [PNG](Lockpick-Lords-kronika.png) | [LL-025](https://github.com/shivetay/ll/issues/25) |

## Wspólne reguły

Podstawą są [kryjówka](https://github.com/shivetay/ll/issues/34#issuecomment-7693220624), [miasto](https://github.com/shivetay/ll/issues/36#issuecomment-7693933855), [próby](https://github.com/shivetay/ll/issues/33#issuecomment-7691805749), [czas](Lockpick-Lords-czas-solo.md), [rangi](Lockpick-Lords-reputacja-solo.md) i [generator](Lockpick-Lords-generator-zlecen.md). Nowszy zakres solo ma pierwszeństwo. Podział ekranów, terminy przykładowych umów, prezentacja ofert specjalnych, kolekcje, archiwizacja oraz zamiana dawnych wymagań fabularnych są propozycjami do oceny.

Na ekranie 1280 × 720 czytaj od lewej do prawej. Lista wybiera obiekt, scena pokazuje go w otoczeniu, prawa karta wyjaśnia skutek i udostępnia jedno główne działanie. Pasek u góry pokazuje zegar, zmęczenie F, reputację R i złoto. Rozgłos H oraz zobowiązanie są na dole. W każdej chwili wróć do domu lub dziennika. Na wąskim ekranie lista przechodzi nad kartę. W wersji docelowej utrzymuj wybór, pozycję przewinięcia i fokus przy powrocie. PL/EN, nazwy miejsc obok numerów, cele 48 dp, przerwy 8 dp, duży tekst i obsługa bez przeciągania. Mapa ma równoważną listę. Przy ograniczonym ruchu stosuj nieruchome sceny. Otwieranie karty nic nie kosztuje.

**Transakcja w grze.** Podgląd bazuje na wersji profilu i oferty. Pokaż ilość, koszt, saldo, zmiany czasu i utracone możliwości. Domyślne „Wróć” niczego nie rozlicza. Ponownie sprawdź stan, dostęp, pojemność i termin pod jednym identyfikatorem operacji. Po zmianie warunków pokaż nową wycenę. Zapisz skutki, wykorzystane przywileje i wpis w dzienniku jedną operacją przed animacją. Ponowienie oddaje to samo pokwitowanie. Przy awarii zachowaj pełny stan sprzed lub po operacji. Otwarcie raportu nigdy nie wywołuje rozliczenia.

## 1. Skarbiec

Przy skrzyni widać aktualnie wybraną kosztowność. Po sprzedaży znika z blatu. Karta łupu zestawia wartość rozpoznaną, zwykły skup i najlepszą uprawnioną ofertę. W przykładzie 200 złota daje 140 u pasera lub 160 u kolekcjonera. Jedna sztuka, jeden kupiec. Przy remisie wybierz zwykły skup, następnie najwcześniej wygasający bonus. Zamówienie pozostaje osobną decyzją. Zablokuj przedmioty kontraktowe, zastrzeżone i nieznane. Odsyłaj do identyfikacji w [magazynie](Lockpick-Lords-magazyn.md).

| Od siedziby III | Opłata | Zmiana |
|---|---:|---|
| I Żelazna skrzynia | 400 | Historia wpływów i wydatków |
| II Mały skarbiec | 900 | +3% względnie do skupu wyposażenia |
| III Komnata kupiecka | 2000 | Wycena przed sprzedażą, zachowane +3% |
| IV Wielki skarbiec | 4500 | +6% zamiast +3% |
| V Skarbiec legendy | 9000 | +10% i kolekcjoner co trzy rozegrane kontrakty |

Łącznie 16 800. Limit premii wyposażenia +25%. Łup ma własny limit 80%. Licznik kolekcjonera rośnie po sukcesie albo rzeczywistej porażce, raz za całą umowę. Niewykorzystana oferta nie kumuluje się. W grze kupiec wybiera kategorię, nie dostarcza przedmiotu. W demonstracji kolejny kielich to próbka do testu.

Gablota pokazuje wizerunek reliktu powiązany z wpisem kolekcji. Wystawienie nie kopiuje, nie sprzedaje i nie zdejmuje wyposażenia. Księga rozdziela wpływy, zakupy, serwis, mikstury i budowę. Filtry obejmują kontrakt i okres. Saldo końcowe = otwarcie + wpływy − wydatki. Wartość zapasu pokazuj oddzielnie. Rentowność skoku ujmuje rozliczenie, zrealizowany skup i przypisane koszty, bez ponownego odejmowania ceny tych samych materiałów. Inwestycje to porównanie dostępnych ulepszeń i pozostałego budżetu. Brak odsetek i limitu salda.

## 2. Gabinet informatora

Na tablicy kontakty, tematy i daty ostatniej aktualizacji. Najpierw ujawnij źródło, rodzaj wpisu, cenę i zakres. Po odbiorze zapisz wiadomość, miejsce, pochodzenie, czas uzyskania oraz wygaśnięcia. Nie zdradzaj ukrytej odpowiedzi w nazwie, sortowaniu lub etykiecie. Dwie kopie tego samego źródła liczą się raz. Sprzeczne relacje zachowaj obok siebie z opcją „Sprawdź w terenie”. Wygasła relacja pozostaje w historii bez aktualnej premii. [Rozpoznanie](Lockpick-Lords-rozpoznanie.md) odpowiada za szczegóły wiedzy.

| Od siedziby IV | Opłata | Przywilej |
|---|---:|---|
| I Stolik | 500 | Pogłoska co 3 rozegrane zlecenia |
| II Gabinet | 1000 | Dodatkowe miejsce na tablicy |
| III Biuro | 2200 | Jeden darmowy fakt co 3 zlecenia |
| IV Sieć | 4500 | +5 pp dokładności pogłosek |
| V Kancelaria | 9000 | Darmowy fakt co 2 zlecenia i Złoty cynk co 5 sukcesów |

Łącznie 17 200. Jedno wolne uprawnienie każdego typu. Nie wydawaj darmowego faktu na duplikat. Cena bazowa B = 10 + 4K. Pogłoska kosztuje 0,5 B, wpis B, pakiet 1,5 B, komplet 2 B. Po rabacie do 20% jeden mnożnik informatora przy H 0/25/50/75 wynosi 1/1,10/2/2. Zaokrąglij w górę na końcu. Dla K10 bez rabatu przy H0 wpis kosztuje 50, przy H50 kosztuje 100. Złoty cynk ma dodatkowy cel i +20% do bazy złota przed limitami, bez mnożenia XP i R. Pokaż kopertę dopiero przy dostępności, unikaj powielenia jej przez odświeżenie.

## 3. Sypialnia

Lewy panel wybiera długość odpoczynku. Karta pokazuje pobudkę, F, wybór premii i ostrzeżenia. Drzemka trwa 240 min i odejmuje 25 F, sen 480 min odejmuje 60 F, pełny odpoczynek 720 min zeruje F. Wszystkie są bezpłatne. Start o 22.00 przy F70 daje odpowiednio 02.00 i F45, 06.00 i F10 albo 10.00 i F0. Doba zmienia się o 05.00. Czas na urządzeniu nie wpływa na świat.

Od siedziby I. Stopnie I–V kosztują 0/150/500/1300/3000, razem 4950. Stała redukcja przyrostu F wynosi 0/5/10/15/20%. Po śnie lub pełnym odpoczynku od III wybierz jedną premię, na V dwie różne. Raz na dobę zakończenia. Pominięcie wyboru zachowuje poprzedni zestaw. Zastąpienie wymaga potwierdzenia. Wypoczęty zmniejsza przyrost F o 10%, Skoncentrowany daje +3 pp do wybranej kategorii, Lekki krok −5% hałasu ruchu, Pełen energii +1 udźwigu, Jasny umysł +5% analizy, Pewny siebie +5 pp perswazji. Łączna redukcja F najwyżej 50%. Próba nie zużywa premii, rzeczywista wizyta zużywa je również przy porażce.

Przed snem porównaj termin z pobudką oraz najkrótszym możliwym ukończeniem pozostałych etapów. Powrót dokładnie na czas jest poprawny. Przy nieznanych danych pokaż niepewność. Gracz może świadomie odpocząć mimo ryzyka. Przyjęta umowa nie przesuwa terminu.

## 4. Główny widok kryjówki

Przekrój pięter ma 13 punktów. Numery odpowiadają liście. 1–4 to planowanie, magazyn, warsztat i sypialnia, dostępne po szkoleniu. 5–7 oznaczają trening, laboratorium i bibliotekę od siedziby II. 8–10 obejmują garderobę, mechanika i skarbiec od III. 11–12 to gabinet i ogród od IV. Sala Legend jest oddzielna. Poczta, raporty, księga umiejętności, podstawowy notatnik i wyjście do miasta są darmowe. Przy pierwszym wejściu pokaż brak umowy i dostęp do tablicy bez wymuszania następnego zadania.

| Stopień | Poziom / R | Opłata | Materiały | Koszt przy zakupie całości |
|---|---|---:|---|---:|
| I Piwnica | 1 / 0 | 0 | Gotowa | 0 |
| II Kryjówka | 5 / 100 | 500 | 20 drewna, 10 kamienia budowlanego, 5 okuć | 750 |
| III Siedziba | 10 / 300 | 1800 | 30 cegieł, 15 desek dębowych, 10 stali | 2405 |
| IV Rezydencja | 18 / 700 | 5000 | 40 desek dębowych, 20 marmuru, 20 okuć | 6760 |
| V Sanktuarium legendy | 25 / 1500 | 12 000 | 50 marmuru, 30 drewna egzotycznego, 15 zdobień królewskich | 17 150 |

Pokój nie przekracza stopnia siedziby. Odblokowanie udostępnia zakup. Przy rozbudowie wyświetl koszt kroku, niedobory, zajętą kolejkę oraz poprzednią działającą funkcję. Proponowane czasy dla skarbca, gabinetu i sypialni to 0/0/1/2/3 zamknięte rozegrane kontrakty. Sam etap, sen i porzucenie bez gry nie przesuwają prac. Po powrocie wyróżnij po kolei wynik do odczytu, łup oczekujący, termin, ukończone prace i pocztę. Gracz może pominąć skróty. Nie odbieraj nagród automatycznie.

## 5. Mapa miasta

Na południu znajdziesz tawernę i zejście do podziemi. W centrum leżą rynek i instytucje publiczne, na zachodzie pracownie, na wschodzie kantor i plac karawan. Na północ prowadzi droga do dworu. Dotknij numeru albo nazwy na liście. Obie drogi otwierają tę samą kartę z NPC, dostępem, usługą i odnośnikiem lub opcją przypięcia celu. Zaciemniony znacznik pozostaje czytelny. Nie pobieraj opłat za obejrzenie zamkniętego miejsca.

| Nr | Miejsce | Od R | Kontakt | Funkcja |
|---|---|---:|---|---|
| 1 | Pod Krzywym Groszem | 0 | Borys | Odpoczynek, informacje i tablica |
| 2 | Ciemny zaułek | 0 | Miedzianek | Wycena i sprzedaż łupu |
| 3 | Pod Czerwoną Latarnią | 100 | Madame Rosa | Łaźnia i spotkania |
| 4 | Trzy Kości | 100 | Edgar | Turnieje i gry stołowe |
| 5 | Wielki rynek | 0 | Greta i Joachim | Materiały do produkcji |
| 6 | Tablica informacyjna | 0 | Witold | Ogłoszenia i terminy |
| 7 | Złoty Gryf | 300 | Otto | Historia obrotów |
| 8 | Plac karawan | 100 | Henryk | Rozkład przyjazdów |
| 9 | Żelazny Kruk | 0 | Gunnar | Narzędzia i serwis |
| 10 | Zielona Fiolka | 100 | Eliza | Składniki i eliksiry |
| 11 | Srebrna Igła | 0 | Edmund | Usługi krawieckie |
| 12 | Aleja Mistrzów | 0 | Dziewięciu nauczycieli | Trening i mistrzostwa |
| 13 | Biblioteka miejska | 0 | Helena | Studia i mapy |
| 14 | Ratusz | 0 | Bernard | Sprawy miejskie i rozgłos |
| 15 | Teatr królewski | 300 | Lucjan | Bilet na przedstawienie za 20 złota |
| 16 | Dwór szlachecki | 700 | Eleonora | Spotkanie z rodami |
| 17 | Kościół św. Idziego | 100 | Mateusz | Kroniki i pomoc |
| 18 | Zakurzona Korona | 700 | Baltazar | Identyfikacja reliktu za 100 złota |
| 19 | Krucza Giełda | 1500 | Szept | Oferty specjalne |
| 20 | Sanktuarium Bractwa | 3000 | Strażnik Dziedzictwa | Kroniki mistrzów |

Progi podstawowe korzystają z utrzymanej rangi. Dzielnica biedoty, handel i rzemiosło są publiczne, szlachecka od 300, podziemia od 1500. Ratusz i biblioteka leżą przy granicy, kościół na placu od 100. Nie nakładaj na nie bramki dzielnicy szlacheckiej. Dwór wymaga dodatkowo Pierwszego zaproszenia, giełda Zaproszenia do podziemi. Propozycja solo zastępuje wymóg ukończenia kampanii w sanktuarium rangą Legendy, trzema różnymi mistrzostwami i odkryciem wejścia w niezależnym wyzwaniu. Miejsce nie warunkuje listu po dziewiątej próbie.

Dla LL-036 wystarcza podstawowa szóstka usług. LL-037 dodaje bibliotekę i łaźnię. Pełna mapa pokazuje docelowe 20 lokalizacji. Nie wszystkie usługi mają indywidualny ekran transakcji.

## 6. Kupcy i sklepy

Przykładowy koszyk zawiera drewno Joachima za 5, len i mosiądz Grety za 6 i 10, szkło Elizy za 4 oraz lupę i wagę Gunnara za 65 i 80. Karta pokazuje zastosowanie, cenę sztuki, rabat, narzut, ilość w magazynie i saldo po zakupie. Przyciski −/+ pozwalają wybierać od 1 do 5 w demonstracji. Docelowy limit wyznaczają stan sklepu, miejsce, dopuszczalne stosy i dostępne złoto. Wyrób wymaga właściwej rangi niezależnie od dostępu do stoiska.

Dla zwykłego towaru użyj jednej wyceny z [kalkulatora](Lockpick-Lords-ekonomia-solo.html). Łączny rabat do 20%, następnie właściwy mnożnik H i zaokrąglenie ceny sztuki. Zablokuj zmianę ceny po otwarciu potwierdzenia aż do ponownej akceptacji. Przykład bez rabatu przy H0 daje 2 drewna za 10. Po zakupie utwórz partię z kosztem pochodzenia i wpis księgi, odśwież braki przypiętej receptury. Powrót do sklepu nie odnawia zapasów. Sprzedaż zwykłych rzeczy idzie przez magazyn, łupu przez [pasera](Lockpick-Lords-czarny-rynek.md). Nigdy nie wystawiaj chronionych rzeczy automatycznie.

## 7. Tawerna „Pod Krzywym Groszem”

Borys serwuje posiłek za 10, redukujący przyrost F o 10% przy następnej wizycie. Drugie zamówienie przed użyciem jest zablokowane. Uwzględnij przywilej pierwszego darmowego posiłku. Pokój kosztuje 25 i zeruje F o następnym świcie. O 04.59 gracz kupuje minutę, o 05.00 pełne 1440 minut. Pokaż to przed potwierdzeniem. Pokój nie daje wyboru premii sypialni.

Milena ma 1–2 darmowe pogłoski raz na dobę. Przykład wygasa po 720 minutach, wcześniej przy zakończeniu wydarzenia. Pytanie „Kto to widział?” pokazuje źródło, „Oznacz do sprawdzenia” przypina hipotezę, „Wróć później” zachowuje stan. W docelowej rozmowie pozwól podjąć test wyłącznie przy zdefiniowanym skutku. Samo otwarcie lub zamknięcie dialogu nie zwiększa zaufania. Pokaż prognozowaną zmianę relacji przy obietnicy, termin oraz powód utraty zaufania po jej złamaniu. Nie obniżaj wszystkich kontaktów za jedno zdarzenie.

Wiktor otwiera tę samą wiedzę co gabinet. Maurycy pokazuje wspólną tablicę. Mistrz na zapleczu kieruje do prób. Nowy profil ma dostęp do podstawowych rozmów również bez gabinetu. Progi relacji 20/40/60/80/100 otwierają dodatkowe rozmowy, wybrane rabaty 5%, oferty osobiste, rabaty 10% i indywidualne przywileje. Uwzględnij tylko uprawnione usługi. Przy braku środków zawsze zostaje bezpłatny odpoczynek w domu.

## 8. Gildia złodziei

| Ranga | Awans | Utrata poniżej | Maks. K |
|---|---:|---:|---:|
| Pętak | 0 | — | 5 |
| Kieszonkowiec | 100 | 85 | 5 |
| Włamywacz | 300 | 255 | 10 |
| Rabuś | 700 | 595 | 15 |
| Mistrz cienia | 1500 | 1275 | 22 |
| Legenda | 3000 | 2550 | 30 |

Przy R255 Włamywacz zachowuje rangę, przy 254 ją traci. Powrót wymaga 300. Każdy pierwszy awans daje 1 PU, maksymalnie 5. Przechowuj najwyższą i bieżącą rangę. Nie anuluj wcześniej przyjętych umów po spadku. Reputacja i rozgłos mają oddzielne skutki.

Tablica ma cztery podstawowe miejsca, piąte od Mistrza cienia i kolejne za gabinet II. Koperta specjalna jest oddzielną propozycją, nie zwiększa liczby aktywnych umów. Przy H≥75 ogranicz całość do trzech zwykłych pozycji. Odrocz cynk bez utraty przywileju. Ręczne odświeżenie kosztuje 20 × poziom postaci, do trzech razy na dzień świata, z uwzględnieniem przysług Maurycego. Powrót z tawerny, zapis i ponowne otwarcie nie zmieniają generacji.

Karta pokazuje zleceniodawcę, miejsce, poziom, cele, etapy, ryzyko, zasoby, nagrodę, kary i termin po przyjęciu. Na przykładzie L25 i R1650 wszystkie zwykłe oferty osiągają limit K22. Podstawa dla dwóch sakiewek to 590 złota, cynk daje 708 przed pozostałymi współczynnikami i limitami LL-040. Na ekranie podaj wyraźnie etap wyceny. Przyjmij jedną losową umowę, zachowaj jej parametry i zatrzymaj odświeżanie tej pozycji. Wykonanie rozlicz przez symulację i raport. Przycisk testowy w makiecie jedynie przesuwa czas o godzinę, zużywa przygotowania, aktualizuje liczniki i archiwum. Przy braku pełnej godziny ilustruje wygaśnięcie bez postępu.

## 9. Sala Legend

Gablota wyświetla nazwę próby, pamiątkę, wynik i pierwszą nagrodę. Przy V stopniu danej ścieżki pokaż drogę do nauczyciela. Porażka pozwala wrócić do planera. Zaliczenie daje prawo kupienia VI za 4 PU. Przebudowa ścieżek nie czyści kolekcji. Dodatkowy cel kosmetyczny jest osobny.

| Ścieżka | Próba | Relikt | Złoto | XP | R |
|---|---|---|---:|---:|---:|
| Ukrywanie | Człowiek, którego nie było | Płaszcz Szarego Kruka | 800 | 500 | 100 |
| Przebiegłość | Bal tysiąca twarzy | Maska Lisa | 900 | 550 | 100 |
| Siła | Ciężar królestwa | Pas Tytana | 1200 | 450 | 80 |
| Mechanizmy i pułapki | Serce zegarmistrza | Monokl Zegarmistrza | 850 | 600 | 110 |
| Alchemia | Piąta esencja | Fiolka Pierwszego Alchemika | 750 | 600 | 100 |
| Inteligencja | Partia z królem | Notatnik Archiwisty | 1000 | 700 | 120 |
| Charyzma | Cena jednego słowa | Sygnet Lady Violetty | 1100 | 500 | 150 |
| Ślusarstwo | Skarbiec siedmiu zamków | Złoty Klucz | 950 | 650 | 120 |
| Zręczność | Dziewięć żyć | Buty Rudej Kotki | 850 | 600 | 110 |

Unikalne ID prób liczą się nawet po zmianie wyposażenia. Pierwsze zaliczenie otwiera salę i tytuł Uczeń mistrza. Trzy dają srebrną ramkę i tytuł Człowiek wielu talentów, pięć wygląd kryjówki i tytuł Wielki złodziej, siedem złotą ramkę i tytuł Bohater półświatka. Dziewięć daje Legendę dziewięciu i list „Dziesiąty mistrz” w kryjówce. Poczta, wpis w kronice i przyznanie nagrody mają jeden klucz próby. Opcjonalne wyzwanie finałowe nie blokuje dalszych losowych zleceń. Makieta testuje wpis 8 → 9 bez wypłaty.

## 10. Kronika kariery

Oś zdarzeń wyświetla najnowsze na górze. Przy tej samej minucie kolejność wyznacza numer operacji. Osiągnięcia czytają unikalne próby. Finanse filtrują wpisy o niezerowym przepływie. Archiwum zbiera zakończone wizyty, z odnośnikiem do [raportu](Lockpick-Lords-raport-i-powtorka.md). Pusta zakładka podpowiada pierwszy krok. Nie twórz zerowego skoku na potrzeby statystyk.

W grze zapisuj ID kontraktu, etapu, wizyty, czasu, lokacji, wyniku, kosztów i powiązanego raportu. Filtry obejmują okres, typ i wynik. Pokaż liczbę zakończonych zleceń, skuteczność, wynik netto, ulubioną metodę i rekord bez alarmu. Skuteczność to sukcesy / rozegrane zamknięcia, przy zerowym mianowniku pokaż kreskę. Próby na sucho i podglądy nie zasilają rekordów. Zmiana planu tworzy kopię szkicu, nie edytuje historii. Po utracie śladu symulacji zachowaj podsumowanie i wyłącz odtwarzanie z wyjaśnieniem. Nie usuwaj tytułów przy porządkowaniu archiwum.

## Kontrola przebiegu

1. **Skarbiec.** Anuluj sprzedaż przy 1240. Sprzedaj za 160. Oczekuj 1400 i blokady drugiej sprzedaży.
2. **Gabinet.** Pierwszy fakt jest darmowy. Otwórz ponownie. Nie naliczaj drugiej opłaty. Kolejny nieznany wpis kosztuje 50.
3. **Sen.** Wybierz 8 godzin i dwie różne premie. Sprawdź F10 i 06.00 dnia drugiego.
4. **Kryjówka.** Sprawdź 13 nazw i zgodność punktów z listą. Numer 10 otwiera skarbiec.
5. **Miasto.** Przejrzyj 20 nazw. Sanktuarium jest zamknięte. Rynek prowadzi do kupców.
6. **Zakup.** Kup dwa drewna. Gdy odebrano wyłącznie darmową informację, stan po sprzedaży kielicha i zakupie to 1390.
7. **Tawerna.** Po posiłku saldo 1380. Ponowienie jest niedostępne.
8. **Gildia.** Przyjmij umowę. Test sukcesu usuwa premie wizyty. Po dwóch zakończeniach sprawdź darmowy wpis, po trzech kolekcjonera. Przy kolejnej umowie odpocznij 12 godzin, rozlicz brak czasu i sprawdź niezmieniony licznik.
9. **Legendy.** Wybierz Zręczność i test zaliczenia. Sprawdź 9/9, pojedynczy list i brak powtórnej nagrody.
10. **Kronika.** Otwórz osiągnięcia i finanse. Porównaj z księgą. Powrót do ekranu nie zmienia salda.

**Granice makiety.** PL, próbny profil siedziby V, R1650, H0, osiem ukończonych prób i stały katalog przykładów. Przeładowanie resetuje dane. Makieta nie prowadzi prawdziwego skoku, nie księguje wypłat testowych, nie wdraża budowy, pełnego dialogu, migracji, dynamicznej ekonomii ani zapisu profilu. Starsze demonstratory mają osobne stany. Małe punkty grafiki mają alternatywę w liście. Odbiór docelowy wymaga jeszcze PL/EN na telefonie, czytnika, sprawdzenia dotyku, przerwania zapisu i podwójnego potwierdzenia w Godot.
