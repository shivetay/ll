# Paser i czarny rynek • Ciemny zaułek • solo offline v1

Gracz wraca z łupem. Na jednym ekranie sprawdza, ile może dostać od ręki, co warto zachować dla konkretnego kupca i czy po sprzedaży wystarczy mu na sprzęt. Może odejść bez transakcji. Po samouczku wybiera zlecenia samodzielnie. Brak kampanii, handlu między graczami i ofert za prawdziwe pieniądze.

Podstawa projektu — [miasto](https://github.com/shivetay/ll/issues/34#issuecomment-7693935823), [relacje](https://github.com/shivetay/ll/issues/34#issuecomment-7694288128), [dialogi](https://github.com/shivetay/ll/issues/34#issuecomment-7694729911), [ekonomia](https://github.com/shivetay/ll/issues/34#issuecomment-7692920805), [magazyn](https://github.com/shivetay/ll/issues/35). W razie rozbieżności w starszych przykładach paserem jest Miedzianek. Maurycy zostaje w tawernie przy zleceniach i O10.

**Propozycje v1 do balansu** obejmują liczbę miejsc w dostawie, okno rezerwacji i bezzwrotną opłatę, limity zamówień, premię za targowanie przy skupie oraz poniższe zasady wymiany i ochrony przed powtarzaniem nagród.

## 1. Wejście i widok

Wejście z miasta, podsumowania sprzedaży w magazynie, powrotu do kryjówki, karty okazji O01 lub brakującego zasobu w planerze. Przekaż identyfikator przedmiotu, potrzebną ilość, źródło wejścia i filtry. Po powrocie zachowaj przewinięcie i odśwież saldo, stan torby oraz wykonalność planu. Zakup nie zakłada przedmiotu. Gdy wskazana oferta wygasła, pokaż powód i bieżący skup bez automatycznej akceptacji.

- **1280 × 720 poziomo.** Nagłówek 72 px z powrotem, sakiewką, rangą, rozgłosem i czasem. Pasek 64 px z zakładkami Skup łupu, Sprzęt, Informacje, Zamówienia i liczbą zleceń do dostawy. Środek 496 px w proporcjach 26/38/36. Po lewej portret, dyżur i progi relacji, pośrodku przewijane oferty, po prawej kwitek. Dolne 88 px na negocjacje i potwierdzenie. Na telefonie w pionie użyj listy, potem pełnej karty z powrotem do elementu.
- **Wygląd.** Przydymiona wnęka z cegły, wytarty płaszcz, światło łojówki, patyna na wadze. Stonowana ochra wyróżnia złoto i wybór. Ikona i słowo sygnalizują blokadę, pogłoskę, termin i rezerwację. Cel dotykowy min. 48 dp, kolejność fokusu zgodna z czytaniem. Czytnik odczytuje kwotę, kierunek przepływu i saldo. Przy ograniczonym ruchu pomiń przesunięcie monety i drganie wagi. Krótki stuk pieczęci dopiero po zapisie.
- **Lista.** Filtruj po dostępności, typie, rzadkości i potrzebach planu. Sortuj według ceny, końca ważności lub braków w kolekcji, remisy po stabilnym ID. Nie ujawniaj ukrytych cech przez filtry. Kwitek pokazuje ilość, podstawę, kolejne modyfikatory, ograniczenie, inną dostępną ofertę, saldo przed i po, miejsce dostawy oraz powód blokady.
- **Potwierdzenie.** Pierwsze dotknięcie otwiera szczegóły. Przycisk z kwotą otwiera podsumowanie, „Wróć” niczego nie zużywa. Przy pustej liście wyjaśnij filtr lub wskaż następną dostawę. Przy braku środków podaj różnicę. Przy braku miejsca zaoferuj przejście do magazynu i ponowną wycenę po powrocie.

## 2. Kto i kiedy handluje

Podstawowy skup i podstawowe zakupy są dostępne po samouczku przez zastępców. Specjaliści dyżurują od 21.00 włącznie do 02.00 wyłącznie, o ile pozwala ich harmonogram. Zastępca nie udziela osobistych rabatów, przysług i zamówień. Pokazuje następny dyżur oraz zachowuje termin odłożonego towaru. Oglądanie i handel kosztują 0 minut i 0 zmęczenia. Czekanie wymaga osobnego potwierdzenia z listą wygasających okazji. Północ nie odnawia prób. Dzień rozliczeniowy zmienia się o 05.00 czasu świata.

| Osoba | Działanie | Relacja i nagroda |
|---|---|---|
| Miedzianek | Wycena, skup, zlecenia kupców, poręczenie | 20 dodatkowy opis wartości, 40/60/80 podstawa skupu 72/74/76%, 100 Towar spod lady |
| Szczur | Podstawy, sprzęt z dostawy i rezerwacja | Po osobistym zadaniu „Towar bez właściciela” jedno dodatkowe miejsce w następnych dostawach |
| Stara Wanda | Używane mapy i pogłoski | „Mapa dzieciństwa” daje jedną bezpłatną nową pogłoskę. Przy braku treści zachowaj uprawnienie |

Miedzianek lubi stare monety, antyki i egzotyczne kosztowności. Osobne akcje „Podaruj” i „Sprzedaj” wymagają potwierdzenia. Dar nie wypłaca pieniędzy. Zadania opcjonalne przy 20/60/90 zaufania to „Fałszywa moneta”, „Dawny wspólnik” i „Cena nazwiska”. Pierścień Miedzianka umożliwia częściową wycenę wybranych kosztowności. Nie identyfikuje wszystkich sekretów. Każdy NPC ma odrębne zaufanie i historię. Zwykłe zakupy nie dają punktów za obrót.

## 3. Skup i zakup

1. Zweryfikuj własność i zwolnienie rzeczy przez kontrakt. Odrzuć aktywny ekwipunek, blokady, ulubione, ostatnie podstawowe narzędzie, chronione cele, nieznane przedmioty i klasy L/M. Wskaż nazwę zestawu, który straci część. W koszyku zbiorczym stosuj walidację LL-035 i pokaż pominięcia przed potwierdzeniem.
2. Zwykła wycena w skupie albo Skarbcu III jest bezpłatna. Identyfikacja tajemniczego przedmiotu za 30–150 wymaga osobnej zgody na konkretną kwotę. Relikt skieruj do Baltazara za 100. Ponowny odczyt wyceny nic nie kosztuje.
3. Dla łupu wybierz najwyższą dozwoloną kwotę z podstawy 70% podniesionej przez zaufanie i targi, O01 oraz kolekcjonera Skarbca V. Limit 80% wyceny. Zamówienie jest odrębnym, świadomym wyborem. Nie dodawaj ofert do siebie. Jednorazową ofertę zastosuj do jednej sztuki. Przy remisie preferuj zwykły skup, potem najwcześniej wygasający bonus. Specjalne uprawnienie zużyj po zapisie. Kolekcjoner odnawia się po trzech zakończonych zleceniach.
4. Sprzęt 35%, narzędzia i przebrania 30%, materiały 40%, użytkowe 25%, mikstury 20%. Pomnóż bazę przez stawkę, pozostałą część trwałości i względne premie do +25%. Skarbiec II–III/IV/V daje odpowiednio +3/6/10% do sprzedaży wyposażenia. Wyrób własny ogranicz do 40% rzeczywistego kosztu partii podzielonego przez uzysk. Zaokrąglaj w dół na sztukę. Rozgłos nie podnosi skupu. Cena zerowa blokuje sprzedaż.
5. Przy zakupie zaokrąglaj w górę na sztukę po wszystkich przeliczeniach. Cena = baza × (1 − min(20%, suma uprawnionych rabatów)) × mnożnik rozgłosu. Przy zaufaniu 40/60/80/100 rabat osobisty wynosi 5/8/10/15%. Przy rozgłosie 0/25/50/75 mnożnik wynosi 1/1,10/1,20/1,30. Podwojenie ceny usług Wiktora nie dotyczy Wandy.

| Przykład | Wynik w złocie |
|---|---|
| Szafir 450, zaufanie 65 | 333 od ręki, 342 po sukcesie, 351 po krytyku, limit 360 |
| Zapinka 36 przy podstawie 70% | 25 zwykle albo 28 z O01 |
| Brosza 120 przy 74% | 88 teraz albo 96 po dostarczeniu na zamówienie |
| Kaftan 2000, relacja 8%, sprzęt 5% | 1740. Z targami 10% rabat ograniczony do 20%, cena 1600. Przy H50 po targach 1920 |
| Kaptur 740, pełna trwałość, Skarbiec III | 266 w skupie |

## 4. Rozmowa przy ladzie

Przed próbą pokaż szansę, przewidywaną zmianę ceny po limitach i ryzyko. Inteligencja II ujawnia jawną wartość porównawczą bez rzutu. Charyzma I pozwala poprosić o maks. 5% rabatu. Od III pełne targi dają 10% przy sukcesie i 15% przy krytyku. Przy skupie łupu proponujemy od III +2 lub +4 punkty procentowe. Przy stałej cenie zamówienia test niedostępny.

Dla typowego testu 50% dodaj po 5 pp za poziom oraz premię relacji według dialogu, np. +10 pp za przyjaźń. W rozmowie wrażliwej odejmij 0/5/10/20 pp na progach rozgłosu. Ogranicz do 5–95%. Charyzma IV i przyjaźń dają 80% przy H0. W grze losuj 0–999 zgodnie z LL-007. Przy 80% wartości 0–49 dają krytyczny sukces, 50–799 sukces, 800–949 porażkę, 950–999 krytyczną porażkę. Makieta prezentuje skrót 1–100.

- Sukces zmienia ofertę i daje +1 zaufania. Krytyczny daje +3 zamiast +1 oraz nową pogłoskę, jeśli istnieje. Zwykła porażka pozostawia zwykłą transakcję. Krytyczna odbiera 3 zaufania i kończy targi u tej osoby do świtu. Po zmianie progu przelicz cenę i poproś ponownie o zgodę.
- Zapamiętaj wynik od razu po próbie. Klucz to osoba, dzień świata i pozycja dostawy lub pierwotna partia łupu. Podział stosu, zmiana ilości, odczyt zapisu, ponowne wejście i zmiana sposobu rozmowy nie dają kolejnego rzutu. Powtarzalny towar podstawowy ma jeden klucz na rodzaj dziennie. Dodatnią zmianę zaufania i pogłoskę za tę samą ofertę przyznaj najwyżej raz w jej życiu.
- Inteligencja III dopuszcza wymianę. Przykład zamiany kaptura za 740 przy braku rabatów i H0 z rozliczeniem szafiru za 333 wymaga dopłaty 407. Przy nadwyżce kredytu skieruj do zwykłego skupu. Przebiegłość III pozwala negocjować pakiet 2–3 różnych pozycji jednego sprzedawcy. Jeden test, limity na każdą sztukę, oznacz wykorzystanie próby na każdej pozycji. Rozbicie koszyka usuwa rabat pakietowy, zachowuje zużyte próby. Bez wymiany map, zamówień i ofert imiennych.

## 5. Dostawy, prestiż i rezerwacje

Dostawa zmienia się po trzech różnych rozegranych i zamkniętych kontraktach, także po porażce. Trening, próba na sucho, samo wygaśnięcie, odrzucenie i porzucenie bez rozegrania nie liczą się. Rozliczenie etapów tego samego kontraktu daje jeden wpis. Dzień targowy po pięciu rozegranych zleceniach ma własny licznik. Na wspólnej granicy rozlicz skok, zaktualizuj rangę, wygaś stare oferty i dopiero wygeneruj dostawę z uwzględnieniem aktywnego wydarzenia.

| Ranga | Wejście / utrzymanie R | Nowa pula |
|---|---|---|
| Pętak | 0 / 0 | Podstawowe narzędzia i materiały zawsze dostępne |
| Kieszonkowiec | 100 / 85 | Nietypowe przebrania i mikstury |
| Włamywacz | 300 / 255 | Sprzęt rzadki |
| Rabuś | 700 / 595 | Epicki |
| Mistrz cienia | 1500 / 1275 | Rzadkie schematy i materiały |
| Legenda | 3000 / 2550 | Warianty kolekcjonerskie z dozwolonej puli, bez sprzedaży L/M |

- Szczur ma dwie pozycje zmienne po jednej sztuce. Pierwszą losuj z najwyższej dostępnej puli, drugą ze wszystkich uprawnionych. Pomiń duplikaty, egzemplarze odłożone, rozpoznane już schematy i poprzednią dostawę, jeśli pozostają alternatywy. Gdy brakuje kandydatów, dopuść wcześniejszą dostawę, potem niższą pulę. Przy braku legalnych ofert zostaw miejsce puste z objaśnieniem.
- Stabilnie posortuj kandydatów po ID. Użyj osobnego strumienia z ziarna profilu, wersji katalogu, NPC, numeru dostawy i miejsca. Zapisz wylosowane ID oraz sprzedane sztuki. Zmiana rangi nie losuje ponownie. Przed zakupem sprawdź nadal obowiązujące wymagania. Wzrost rangi zapowiada nową pulę przy następnej dostawie.
- Przy 100 zaufania Miedzianek oferuje od następnej dostawy jeden rzadki egzemplarz, którego brak w kolekcji. Sprawdź rangę i kolekcję ponownie przy zakupie. Gdy kolekcja pełna, pokaż „Masz już wszystkie dostępne rzadkości”. Spadek zaufania zawiesza ofertę, powrót w tym samym cyklu przywraca ten sam niesprzedany egzemplarz.
- Jedna rezerwacja sprzętu Szczura na profil. Opłata bezzwrotna wynosi 10% bieżącej ceny w górę, widoczna oddzielnie i nieodliczana od zakupu. Przy 60 zaufania Miedzianek może poręczyć bez opłaty raz na trzy rozegrane kontrakty, bez kumulacji. Rezerwacja w cyklu C zachowuje sztukę do początku C+2 poza zwykłymi miejscami. Cena zakupu zależy od bieżących warunków. Przed zgodą pokaż, ile zleceń pozostało i że utrata rangi może zablokować zakup. Zakup, rezygnacja i wygaśnięcie zwalniają miejsce. Gdy migracja usuwa przedmiot z katalogu, oddaj opłatę lub przywróć przysługę raz.

## 6. Zamówienia specjalne i wiadomości

Jedno dobrowolne zamówienie kupieckie na cykl, poza miejscem na główny kontrakt. Generator wybiera rzecz ze zwolnionych łupów gracza lub z osiągalnego źródła w dostępnych kontraktach. Bez gwarantowania ukrytego położenia. W ostatnim kroku przed rotacją wybierz wyłącznie już posiadany łup. Brak kandydata oznacza pustą tablicę. Po przyjęciu nie zmieniaj wymagań. Przed rozliczeniem ostatniego skoku ostrzegaj o końcu terminu. W v1 dostawa musi być potwierdzona przed rotacją.

| Zlecenie kupca | Wymaganie | Wypłata |
|---|---|---|
| Bursztyn dla cechu | Jedna rozpoznana bursztynowa brosza z łupu | 96 przy wycenie 120 |
| Stół starszyzny | Jeden srebrny kielich bez blokad | 544 przy wycenie 680 |
| Kamień dla szlifierza | Jeden szafir z rozliczonego skoku | 360 przy wycenie 450 |

Przyjęcie oznacza rzecz na liście, bez jej przeniesienia. Można wskazać inny zgodny egzemplarz. Przy zwykłej sprzedaży ostrzeż, że gracz traci możliwość dostawy tej sztuki. Przy przekazaniu sprawdź pochodzenie, ilość i termin. Wyłącz zakupy, przedmioty wytworzone, chronione i wcześniej oddane. Wypłać raz 80% wyceny w dół zamiast skupu, bez dodatkowych monet, XP, reputacji i postępu rotacji. Odmowa i upływ terminu nie odbierają przedmiotu ani zaufania. Anulowanie nie losuje nowego kupca.

U Wandy zwykła podstawa mapy B = 10 + 4 × poziom kontraktu, szczegółowa 2B. Używana kosztuje 60% odpowiedniej podstawy, pojedyncza pogłoska 0,5B przed rabatami i H. Przy K10 to 30/60/25. Przed zgodą widać temat, obszar, wiek i wiarygodność, bez tajnych faktów. Po zakupie dodaj wyłącznie pogłoskę z identyfikatorem źródła, wersją lokacji i czasem pozyskania. Nie odnawiaj wieku informacji przez zakup. Najpóźniej po 2880 minutach od powstania, zmianie wersji lub zamknięciu kontraktu oznacz ją jako nieaktualną. Usuń z kalkulacji planera. Nie sprzedawaj powtórki bez nowej wiedzy ani dwóch kopii jednego źródła jako niezależnych potwierdzeń.

## 7. Zapis i odbiór

Stan profilu zawiera wersję katalogu, licznik zamknięć, zapisane dostawy i ich pozostałe ilości, rezerwację, termin przysługi, zamówienie, klucze rozmów i księgę transakcji. Kwitek wiąże ID oferty, NPC, dzień, rewizje salda, wiedzy, ekwipunku, relacji i cen. Po wznowieniu sprawdź aktualność. Przy różnicy wyświetl starą i nową wartość oraz wymagaj ponownej zgody. W jednym lokalnym zapisie utrwal identyfikator operacji, zmianę złota, towar lub wiedzę, wykorzystane uprawnienia i wpis do historii. Powtórzenie zwraca ten sam paragon. Awaria przed zatwierdzeniem pozostawia cały stan wcześniejszy. Historia zawiera osobę, przedmiot, dzień, cenę i sposób wyliczenia. Nie zmieniaj historycznego wyniku skoku przez późniejszą sprzedaż.

| Test odbioru | Oczekiwany rezultat |
|---|---|
| R01 | 20.59 zastępca, 21.00 specjalista, 01.59 specjalista, 02.00 zastępca przy standardowym dyżurze. Północ zachowuje próbę, 05.00 odnawia. |
| R02 | Skup 333 i 342 dla szafiru. Rzut krytyczny na porażkę blokuje wyłącznie targi z tym NPC na ten dzień. |
| R03 | Zapinka 28 przy O01, po wygaśnięciu 25 przy braku premii. Sprzedaż stosu zużywa jedną specjalną cenę. |
| R04 | Zakup za 1600 przy 23% nominalnego rabatu. Sprawdź H24/25, 49/50, 74/75 i brak wpływu H na zwykły skup. |
| R05 | Sprzedana brosza nie daje 96. Oddana na zamówienie nie daje 88. Powtórny dotyk nie podwaja wypłaty. |
| R06 | Odłożenie przy liczniku 2 utrzymuje towar przy 3, wygasa przy 6. Przywrócenie zapisu i zmiana dnia nie generują dostawy. |
| R07 | Zmiana rangi, pełna kolekcja, spadek ze 100 zaufania, brak miejsca i nieaktualna cena nie pobierają złota. |
| R08 | Duplikat źródła Wandy i zamknięty kontrakt blokują zakup. Plotka nie ujawnia stanu symulacji. |
| R09 | Przerwanie zapisu podczas barteru, rezerwacji i oddania zamówienia daje po wznowieniu cały stan przed lub po. |
| R10 | Na małym ekranie i przy powiększeniu tekstu sprawdź dostęp do kwoty, powrotu, blokad i potwierdzenia po polsku i angielsku. |

**Makieta HTML** przedstawia przykładową noc, dwie naprzemienne dostawy, jedną broszę i wybrane rzuty. Dolny pasek steruje scenariuszem testowym. Zmiana dnia symuluje kolejny wieczór. Przeładowanie resetuje dane. Makieta pomija trwały zapis, pełny generator, weryfikację miejsca, dzienny dyżur, barter, osobiste zadania, rzeczywiste odkrywanie mapy i integrację z Godot. Tabela R01–R10 to kryteria odbioru gry.
