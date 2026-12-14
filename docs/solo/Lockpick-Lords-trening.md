# Sala treningowa złodzieja • widok i zasady solo offline v1

Gracz wybiera ścieżkę pod najbliższy skok, sprawdza realny zysk na kartach planu i uruchamia trening. Może od razu wrócić do planera albo zagrać wyzwanie. Nie trzeba czekać na ćwiczenie, aby wyruszyć na zlecenie. Po samouczku gra pozostaje otwarta, bez kampanii, PvP i płatnego przyspieszania.

Podstawa projektu — [sala i kryjówka](https://github.com/shivetay/ll/issues/34#issuecomment-7693220624), [umiejętności](https://github.com/shivetay/ll/issues/33#issuecomment-7691604819), [próby mistrzowskie](https://github.com/shivetay/ll/issues/33#issuecomment-7691805749), [nauczyciele](https://github.com/shivetay/ll/issues/34#issuecomment-7694288128), [miasto](https://github.com/shivetay/ll/issues/34#issuecomment-7693935823), [biblioteka](https://github.com/shivetay/ll/issues/37#issuecomment-7713530069), [czas i zmęczenie](https://github.com/shivetay/ll/issues/7), LL-011, LL-017, LL-024, LL-033, LL-034, LL-035 i LL-068.

**Decyzje projektowe.** Zachowujemy dziewięć ścieżek, 5 poziomów sali, czas rzeczywisty, trzy sesje dziennie i premię na następny skok. Dla XP przyjmujemy nowszy wariant LL-007 zamiast wcześniejszej wypłaty za każdą sesję. Propozycjami do testów są katalog ćwiczeń, dokładne ceny lekcji, zniżka 10%, specjalne analizy, pieczęcie wyzwań, brak dodatkowego zmęczenia za trening oraz sposób rezerwacji XP i zastępowania formy.

## 1. Ekran i przepływ

- Wejdź z kryjówki, karty ścieżki, niepewnego testu w planerze, podsumowania po skoku albo Alei Mistrzów. Wskaż właściwe stanowisko i zachowaj źródło, ID szkicu, kartę, filtr i miejsce przewinięcia. Powrót odświeża prognozę bez edycji sekwencji działań. Wstęp do miejskiej Alei Mistrzów jest dostępny od początku. Sala w domu wymaga siedziby II.
- Telefon 1280 × 720 poziomo. U góry poziom, dzień, zmęczenie i saldo. Pięć zakładek — Stanowiska, Nauczyciele, Wyzwania, Forma, Rozbudowa. Po lewej dziewięć kafli 3 × 3, po prawej szczegóły. Wybrany kafel ma mosiężne obramowanie. Tekst i symbol rozróżniają „W toku”, „W formie”, „Pieczęć” i „Niedostępne”. W wąskim widoku użyj dwóch kolumn i pełnej karty z powrotem.
- Karta pokazuje stopień ścieżki, wymagania, nauczyciela, ćwiczenie, pozostały czas rzeczywisty, liczbę sesji, cenę, zmianę XP, F oraz nazwę zastępowanej premii. Przed potwierdzeniem pokaż także saldo po operacji. Po starcie widoczny skrót licznika w kryjówce i planerze. Po końcu pasywna informacja bez konieczności odbioru nagrody.
- Kamienna piwnica, ślady po naprawach, wytarte deski, cienie kotar, zimne okna i światło łojówek. Zmiana stanowiska podświetla właściwy rekwizyt. Po ukończeniu szelest tkaniny, stuk żetonu albo krótki ton zgodny ze stanowiskiem. Powtórne otwarcie widoku nie odtwarza nagrody.
- Cele min. 48 dp, przerwy 8 dp, duży tekst PL/EN, nazwy symboli podane słownie. Czytnik ogłasza rozpoczęcie i koniec, bez odczytywania każdej sekundy. Wyzwania mają alternatywę bez rytmu, przeciągania, koloru i dźwięku. Wyciszenie lub odmowa powiadomień nie powodują utraty nagrody.

## 2. Dziewięć stanowisk i 27 ćwiczeń

Każdy wiersz zawiera ćwiczenie samodzielne, lekcję i wyzwanie. Wszystkie stanowiska są dostępne od sali I jako przełączane zestawy rekwizytów. Rozwój sali zmienia czas i premię. Nie zamyka żadnego kierunku rozwoju. Ćwiczenia wykorzystują atrapy i fikcyjne symbole. Nie zużywają ekwipunku, materiałów, eliksirów, trwałości ani zasobów kontraktu.

| ID i ścieżka | Stanowisko i wygląd | Samodzielnie | Lekcja nauczyciela |
|---|---|---|---|
| T01 Ukrywanie | Sala cieni • ciemna kotara, makieta sylwetki i latarnie | **Ślad cienia** — Zapamiętaj kolejność trzech zgaszonych latarni. | **Zmiana światła** — Odtwórz sekwencję po zmianie jednej latarni. |
| T02 Przebiegłość | Lustro aktora • dwustronne lustro oraz teatralne maski | **Maski** — Połącz maski z rolami w krótkiej scence. | **Dwie wersje** — Znajdź sprzeczność w dwóch fikcyjnych opowieściach. |
| T03 Siła | Stanowisko ciężarowe • drewniany stojak, odważniki i waga | **Równa szala** — Rozłóż znaczniki ciężaru w granicach udźwigu. | **Ostatnia skrzynia** — Wybierz ładunek o największej wartości przy limicie pól. |
| T04 Mechanizmy i pułapki | Stół konstruktora • mosiężne koła i barwione tarcze | **Koło barw** — Dopasuj symbole do barwnych tarcz modelu. | **Zegar cechowy** — Ułóż cykl obrotu znaków według wzoru. |
| T05 Alchemia | Stół eksperymentalny • szklane atrapy, trzy fiolki i zegar | **Trzy fiolki** — Połącz fikcyjne etykiety z ikonami efektów. | **Okno działania** — Wskaż, które karty mieszczą się w czasie premii. |
| T06 Inteligencja | Stół z zagadkami • pulpit ze zmiennymi tabliczkami | **Brakujący wpis** — Odtwórz brakujący znak w spisie. | **Wspólne źródło** — Oddziel niezależny wpis od odpisów tego samego tomu. |
| T07 Charyzma | Scena przemówień • mała scena z bordową kotarą i mównicą | **Pierwsze słowa** — Dopasuj powitanie do nastroju postaci. | **Głos sali** — Ułóż argumenty według potrzeb rozmówcy. |
| T08 Ślusarstwo | Skrzynia ćwiczebna • okuty kufer i żetony z herbami | **Znaki cechu** — Dopasuj fikcyjne herby do pokryw atrap. | **Mozaika** — Odtwórz symetrię wzoru z żetonów. |
| T09 Zręczność | Tor akrobatyczny • drewniany podest, linie i obręcze | **Równowaga** — Zaznacz pola w pokazanym rytmie. | **Zmiana tempa** — Rozpoznaj odwróconą kolejność znaczników. |

Samodzielne ćwiczenie trwa w tle i daje pełną premię. Zadanie na ekranie jest dobrowolnym sposobem przećwiczenia zasady podczas odliczania. Nie wymagaj utrzymywania aplikacji na wierzchu. Lekcja zawiera przykład prowadzącego, próbę i komentarz do błędu. Przy pierwszym ukończeniu zapisuje przykład w notatniku, bez obowiązku ponownego kupowania w celu przeczytania go. Każda sesja ma jedno stanowisko. Zmiana kafla w trakcie pokazuje inną kartę, bez przeniesienia zegara lub premii.

## 3. Nauczyciele i ceny

Podstawowa sesja w domu jest darmowa. Płatna lekcja wymaga dostępności prowadzącego na starcie, także gdy jest zamawiana przez skrót w sali. Pokaż czas najbliższego dyżuru i możliwość ćwiczenia samodzielnego. Po potwierdzeniu koniec dyżuru nie przerywa treningu. Spotkania tej samej osoby w różnych lokalizacjach korzystają ze wspólnej relacji. Nie naliczaj zaufania za samo wielokrotne kupowanie lekcji.

| Ścieżka | Nauczyciel | Zadanie osobiste od 60 | Nagroda |
|---|---|---|---|
| Ukrywanie | Szary Kruk | Ostatni uczeń | Portret mistrza |
| Przebiegłość | Lis | Prawdziwa twarz | Maska kosmetyczna |
| Siła | Wielki Bruno | Obietnica siłacza | Puchar mistrza |
| Mechanizmy i pułapki | Trybik | Mechaniczny ptak | Mechaniczny ptak |
| Alchemia | Matka Piołun | Ostatni kwiat | Unikalne nasiona |
| Inteligencja | Archiwista | Księga bez autora | Dodatkowe badanie |
| Charyzma | Lady Violetta | Pierwszy bal | Unikalny strój |
| Ślusarstwo | Stary Klucz | Niedokończone dzieło | Dekoracja warsztatu |
| Zręczność | Ruda Kotka | Dziesiąte życie | Wyjątkowa skórka kota |

Proponowana cena = 30 × stopień ścieżki ograniczony do przedziału 1–5. Stopień 0 korzysta z ceny I, a VI z ceny V. Zaufanie od 40 daje proponowane 10% rabatu na lekcję. Zaokrąglaj w górę raz. Przyjmujemy cenę usługi szkoleniowej niezależną od rozgłosu. Schematy i wyposażenie nauczyciela mają własny cennik.

| Stopień | 0 lub I | II | III | IV | V lub VI |
|---|---:|---:|---:|---:|---:|
| Lekcja | 30 | 60 | 90 | 120 | 150 |
| Przy zaufaniu od 40 | 27 | 54 | 81 | 108 | 135 |

- Zaufanie 20 daje historię nauczyciela, 40 zniżkę, 60 osobiste zadanie, 80 dodatkową wskazówkę do właściwej próby, 100 pamiątkę i −20% czasu treningu jego ścieżki. Skrócenie działa także przy samodzielnym ćwiczeniu. Stosuj raz. Zmiana relacji przed następną sesją nie cofa zapisanego wyniku ani ukończonego zadania.
- Zajęcia specjalne kosztują 200 złota jednorazowo na ścieżkę. Oprócz standardowego treningu zapisują analizę wyzwania, listę przesłanek i opcjonalną podpowiedź następnego symbolu. Po ukończeniu zamiast kolejnej sprzedaży pokaż „Otwórz analizę”. Dostęp do samego wyzwania jest darmowy. Nie dodawaj premii do wyniku skoku za płacenie.
- Nauka stopni I–VI kosztuje 1/1/2/2/3/4 PU. Stopień V otwiera bezpłatną próbę mistrzowską. Jej ukończenie umożliwia zakup VI za 4 PU. Nie wymagaj zaufania, opłacenia lekcji, pieczęci ani posiadania sali do próby. Przebudowa ścieżek pozostaje oddzielną usługą. Żaden trening nie daje bezpośrednio PU, reputacji ani łupu.

## 4. Rozbudowa

| Poziom | Koszt kroku / suma | Budowa w zleceniach | Zwykły czas | Zaufanie 100 | W formie |
|---|---:|---:|---:|---:|---:|
| I Kącik ćwiczeń | 200 / 200 | 0 | 15:00 | 12:00 | +3 pp |
| II Sala ucznia | 400 / 600 | 0 | 12:00 | 9:36 | +4 pp |
| III Sala specjalisty | 900 / 1500 | 1 | 10:00 | 8:00 | +5 pp |
| IV Sala mistrza | 2000 / 3500 | 2 | 8:00 | 6:24 | +6 pp |
| V Akademia złodziei | 4500 / 8000 | 3 | 5:00 | 4:00 | +8 pp |

Poziom sali nie przekracza poziomu siedziby. I–II dostępne natychmiast po zapłacie. III–V wymagają wolnego miejsca w kolejce budowy. Sukces lub rozegrana porażka przesuwają prace raz przy zamknięciu całego kontraktu. Pośrednie etapy, trening, ćwiczenia bez nagród, upływ dni i wygaśnięcie bez próby nie przesuwają budowy. Stare wyposażenie sali działa w czasie prac. Koszt pobierz raz przy zamówieniu etapu, kolejny wymaga osobnej zgody.

Wizualnie I to wspólny stół z wymiennymi pomocami, II ma szafki i tablice, III stałe stanowiska z księgami wyników, IV pulpit nauczyciela i gablotę odznak, V dwie pieczęcie aktywnej formy i galerię dziewięciu mistrzów. W V można utrzymać dwie różne premie, nadal tylko jedna sesja trwa jednocześnie.

## 5. Zegary, doświadczenie i stan sesji

**Start** — sprawdź dostępność sali, brak trwającej sesji, limit dzienny, stan nauczyciela, środki i wybór zastępowanej premii. Po zatwierdzeniu atomowo pobierz cenę, zajmij jedno z trzech miejsc dnia i zapisz planowany wynik. Zapamiętaj ID sesji, dzień startu, poziom postaci, stopień ścieżki, relację, czas w sekundach, aktywność badania B07 oraz wielkość premii. Nie zmieniaj ich przy późniejszym awansie. Zamknięcie potwierdzenia przed zgodą jest darmowe. Po starcie można swobodnie odejść od stołu, bez skrótu do natychmiastowego anulowania i ponawiania.

**Czas** — odmierzaj monotonicznie minuty rzeczywiste. Świat gry pozostaje w miejscu, chyba że gracz uruchomi inną akcję z kosztem czasu świata. Sen, świt i przewinięcie kalendarza nie skracają odliczania. Przy wiarygodnym pomiarze uwzględnij czas w tle. Po utracie wiarygodnego pomiaru wznów zapisany czas pozostały. Zmiana daty urządzenia nie zapewnia darmowego ukończenia. Świt o 05.00 odnawia trzy starty dla nowego dnia, zachowując ewentualną trwającą sesję i przyznając jej koszt tylko w dniu rozpoczęcia.

**XP** — pierwsze uprawnienie po samouczku. Każde następne rzeczywiście rozegrane i zamknięte zlecenie, również nieudane, ustawia dostępność jednej wypłaty. Nie gromadź wielu uprawnień. Start z uprawnieniem rezerwuje je dla danej sesji. Bez niego pokaż 0 XP i pełną premię formy. Następne zamknięcie podczas treningu może odnowić jedno uprawnienie na przyszłość. Kończąca się sesja nie usuwa nowszego uprawnienia. Świt, powtórka, ćwiczenie wyzwania, porzucenie i etap pośredni nie odnawiają XP.

- Bazowo 5 × poziom postaci w chwili startu. Po badaniu „Kroniki mistrzów” B07 pomnóż przez 1,10 i zaokrąglij w dół raz. Przykłady 2 → 10 lub 11 XP, 11 → 55 lub 60 XP, 16 → 80 lub 88 XP. Trzy sesje na poziomie 16 bez kolejnego zlecenia z aktywnym B07 dają 88, 0, 0. Zmiana opłaty nie zmienia XP.
- Ukończenie rozlicz automatycznie raz. Awans z XP stosuje zwykłą tabelę LL-033. Na poziomie 30 zachowaj statystykę XP i MAX, bez dalszych punktów, złota lub reputacji za nadmiar.
- Sesja działa podczas planowania, handlu, rozbudowy i odliczania wcześniej rozpoczętego skoku. Jeśli jej koniec przypada dokładnie na potwierdzenie skoku, najpierw zakończ wszystkie dojrzałe sesje według czasu monotonicznego, przelicz prognozę i poproś ponownie o zgodę przy zmianie warunków.

## 6. Forma, zmęczenie i planer

Premia „W formie” obowiązuje w następnym rzeczywistym skoku przez całą wizytę, również w uruchomionym planie B i przy odruchach z kwalifikowanym testem. Obowiązuje na testy z odpowiednią etykietą, bez nadawania umiejętności, dostępu do zablokowanych kart, skrócenia ich czasu ani podnoszenia wyników deterministycznych. Przykład A20 zużywający eliksir bez rzutu nie dostaje sztucznej szansy sukcesu. Przy braku właściwych testów uprzedź przed wyjściem, że premia zostanie zużyta bez korzyści. Dla ścieżek z małą liczbą testów pokaż jawnie brak zastosowań i poleć trening z dostępnym testem.

- I–IV mają jedno miejsce. V ma dwa różne miejsca. Przed startem wybierz zastępowaną premię, pokazując jej nazwę i wartość. Do końca sesji działa stara. Powtórzenie tej samej dyscypliny odświeża ją bez sumowania. Przy teście z dwiema pasującymi ścieżkami proponujemy najwyższą pojedynczą premię. Po ukończeniu V nie zwiększaj automatycznie wcześniej zdobytej formy.
- Przy zatwierdzeniu skoku zapisz konkretne ID gotowych premii w stanie wizyty i zużyj je atomowo raz. Trening kończący się później przygotowuje następną wizytę. Nie usuwaj nowszej formy po ujawnieniu wyniku. Jeśli zastępowana premia została już zużyta, nowe wzmocnienie zajmuje wolne miejsce. Zwiad, odrzucony plan, odczyt raportu, trening, dzień świata i próba na sucho nie zużywają formy. Porażka rzeczywistej wizyty ją zużywa. W kontrakcie wieloetapowym forma dotyczy jednej wizyty, zaś odnowienie XP całego kontraktu.
- Wariant v1 treningu w tle dodaje **0 F** i nie regeneruje postaci. Również ćwiczenie Siły nie nalicza ponownie kosztu fizycznego skoku. Nie blokuj startu przy F=100. Poziom zmęczenia do oceny skoku pobierz w chwili zatwierdzenia wizyty.

| F | Stan | Fizyczne testy | Czas fizycznych działań |
|---|---|---:|---:|
| 0–24 | Wypoczęty | 0 | bez zmiany |
| 25–49 | Lekko zmęczony | 0 | bez zmiany, tylko wskazówka |
| 50–74 | Zmęczony | −3 pp | +5% |
| 75–89 | Wyczerpany | −6 pp | +10% |
| 90–100 | Skrajnie zmęczony | −10 pp | +15% |

Kara raz na oznaczoną czynność fizyczną. Nie obniżaj szans zwykłego dialogu, ceny, czasu rzeczywistego treningu ani XP. Siła V zmniejsza skutki istniejącego stanu o połowę. Oddech smoka pomija kary dla czynności zaczętych w jego oknie, bez zmiany F. Obliczaj z ustaloną precyzją i dopiero na końcu ogranicz zwykły test do 5–95%. Próba na sucho czyta aktualne gotowe premie bez ich zużywania.

**Przykład gracza.** Przy F68 i bazowej szansie fizycznego testu Ukrywania 70% bez innych modyfikatorów gracz ma 67%. Po ukończeniu sesji IV zyskuje 6 pp, więc wynik to 73%. Czas działania 20 sekund pozostaje wydłużony do 21 sekund. Po drzemce −25 F wynik przy F43 z tą samą formą wynosi 76% i 20 sekund, jeśli wystarcza czasu na drzemkę. Gdy wiedza jest niepełna, pokazuj przedział. Nie pokazuj ukrytego wyniku ani wartości nieznanych modyfikatorów.

## 7. Wyzwania stanowiskowe

Darmowe krótkie zadania można rozgrywać wielokrotnie, także podczas odliczania. Nie zajmują dziennej sesji. Zasada każdego zadania jest jawna. W wersji dostępnej można wskazać kolejność przyciskami lub odczytem tekstowym bez limitu czasu. Pierwsze poprawne ukończenie daje dokładnie jedną pieczęć. Przy błędzie zatrzymaj na błędnym kroku, wyjaśnij różnicę i pozwól ponowić bez utraty rzeczy. Przykładowe sekwencje poniżej służą też do odtworzenia scenariusza makiety.

| ID i nazwa | Cel w docelowej grze | Warunek pieczęci | Sekwencja pokazowa |
|---|---|---|---|
| W01 Bezszelestny rytm | Rozpoznaj trzy zmiany oświetlenia na makiecie | Odtwórz trzy kolejne znaki bez pomyłki | Półksiężyc, świeca, kruk |
| W02 Trzy oblicza | Połącz trzy wypowiedzi z poprawnymi maskami | Wszystkie role zgodne ze wskazówkami | Maska, pióro, róża |
| W03 Ciężar decyzji | Wypełnij trzy pola ładunkiem o wartościach 6, 5, 4, 3 i ciężarach 4, 3, 2, 1 | Ciężar do 6, razem co najmniej 12 wartości, bez powtórzeń | Sakwa, skrzynia, waga |
| W04 Rytm zegara | Dopasuj rytm trzech tarcz modelu zegara | Trzy kolejne pozycje zgodne z wzorem | Koło, gwiazda, dzwon |
| W05 Kropla czasu | Porównaj trzy chwile startu z efektem trwającym od 10. do 30. sekundy | Dla 10, 29 i 30 s odpowiednio tak, tak, nie | Liść, fiolka, księżyc |
| W06 Pieczęć kroniki | Oddziel pierwotny zapis od dwóch jego kopii i niezależnej relacji | Wskaż dokładnie dwa niezależne źródła | Księga, pióro, pieczęć |
| W07 Trzy oklaski | Dopasuj trzy kwestie do potrzeb fikcyjnego audytorium | Trzy trafne odpowiedzi bez powtórzenia argumentu | Róża, korona, wachlarz |
| W08 Sekret kufra | Uzupełnij trzy puste pola symetrycznej mozaiki na atrapie | Wszystkie pary zgodne z osią odbicia | Herb, romb, klucz |
| W09 Koci takt | Rozpoznaj układ trzech symboli po odwróceniu kierunku | Odtwórz odwróconą kolejność bez pomyłki | Łapa, obręcz, wstęga |

Propozycje nagród kolekcjonerskich — po 3 różnych pieczęciach proporzec ucznia, po 6 ozdobny pulpit, po 9 mozaika dziewięciu kruków. Nagrody są kosmetyczne, zapisywane raz na profil. Brak kolejnego XP, złota, PU, dodatkowej formy lub postępu budowy za bicie rekordu. Każdy kafel ma trzy odrębne oznaczenia — pieczęć ćwiczenia, osobista historia nauczyciela, ukończona próba mistrzowska. Pieczęcie nie uruchamiają Sali Legend ani sekretnego finału.

## 8. Zapis, obsługa błędów i odbiór

Zapisuj wersję reguł, ID sesji, identyfikator profilu i ścieżki, migawkę ustawień, opłatę, dzień startu, licznik dzienny, zarezerwowaną wypłatę, wiarygodną podstawę czasu i pozostałe sekundy, ID zastępowanej formy, pieczęcie, lekcje, przywileje i już rozliczone kontrakty. Rozpoczęcie i ukończenie mają osobne identyfikatory transakcji. Po wznowieniu nie ponawiaj opłaty, wypłaty i odblokowań. Zmiana ceny lub dostępności podczas potwierdzenia wymaga nowej wyceny. W razie braku środków pokaż różnicę i bezpłatny trening. Brak zgody na powiadomienia i praca offline nie blokują żadnej ścieżki.

| Test | Oczekiwany rezultat |
|---|---|
| TR01 | Dziewięć stanowisk, 27 ćwiczeń i dziewięciu właściwych mentorów. Nowy profil ma ścieżkę bezpłatną. |
| TR02 | Czas I–V i zaufanie 99/100. Na IV 480 lub 384 sekundy. Na V 300 lub 240 sekund. |
| TR03 | Trzy starty na dzień. Sesja 04.59 przechodząca przez 05.00 liczy się do dnia startu. Świt nie przyznaje XP. |
| TR04 | Profil 16 z B07 otrzyma 88, 0, 0. Dwa wcześniejsze zamknięcia nie tworzą dwóch wypłat. Nowe zamknięcie podczas sesji pozostawia jedno następne uprawnienie. |
| TR05 | Lekcja II przy zaufaniu 40 kosztuje 54. Anulowanie, brak złota i podwójny dotyk nie pobierają dodatkowej kwoty. Specjalna analiza tylko raz. |
| TR06 | Poziom V dopuszcza dwa różne kierunki. Trzeci wymaga wyboru zastępowanego. Jeden test nie uzyskuje podwójnej premii. |
| TR07 | Sprawdź F 24/25, 49/50, 74/75, 89/90 i 100, Siłę V oraz okno mikstury. Trening nie modyfikuje F. |
| TR08 | Próba na sucho i zwiad nie zużywają formy. Po rozpoczęciu skoku nowa forma nie zmienia zapisanej wizyty. Powtórka nie czyści nowej premii. |
| TR09 | Jedna pieczęć za każde wyzwanie, bez nagrody za wielokrotne ukończenie. Próby mistrzowskie pozostają niezależne. |
| TR10 | Zapis w tle, przerwanie przy płatności i końcu sesji, utrata wiarygodnego czasu, zmiana zegara urządzenia oraz odmowa powiadomień. |
| TR11 | Rozbudowa IV → V trwa trzy rozegrane zamknięcia. Sesja rozpoczęta na IV kończy się z zapisanymi parametrami IV. |
| TR12 | Obsługa dotykiem na telefonie poziomo, duży tekst PL/EN, nazwy symboli, wyciszenie i tryb bez wymogu reakcji na czas. |

**Makieta HTML.** Przykładowa postać na poziomie 16, profile relacji i sali IV z rozbudową do V. Działa odliczanie rzeczywiste, a dolny pasek służy wyłącznie do symulacji zakończenia, świtu, zmęczenia, badania B07 oraz rozegrania kontraktu. Wyzwania w demonstratorze korzystają ze wspólnej mechaniki kolejności trzech jawnych znaków. Właściwe reguły docelowe podano w tabeli W01–W09. Makieta nie symuluje trwałego zapisu, harmonogramów NPC, pełnej gry, indywidualnych minigier ani naliczania zmęczenia za symulowany kontrakt. Odświeżenie resetuje dane. TR01–12 to kryteria odbioru gry.
