# Czas, kalendarz, zmęczenie i regeneracja • solo

Projekt do wdrożenia i kalibracji. Podstawa to dokumentacja 2.4 (§2.6, §7, §14.4, §14.11), [kryjówka](https://github.com/shivetay/ll/issues/34#issuecomment-7693220624), [miasto](https://github.com/shivetay/ll/issues/36#issuecomment-7693933855), [relacje](https://github.com/shivetay/ll/issues/33#issuecomment-7694287505) i [rozwój](https://github.com/shivetay/ll/issues/33). Kampania i PvP poza zakresem. Po jednym zadaniu szkoleniowym gracz decyduje, co robi dalej. Nie ma płatnego odnawiania energii.

## 1. Kiedy mija czas

| Warstwa | Jednostka i zastosowanie |
|---|---|
| Kalendarz świata | Całkowite minuty od świtu pierwszego dnia. Przesuwają go tylko zatwierdzone działania. Wpływa na wszystkie aktywne terminy, kalendarz i kontakty. |
| Symulacja wizyty | 1 tik = 1 sekunda gry, stała precyzja ×1000. Godzina lokalna pochodzi z wybranej daty i minuty wejścia. Okno i harmonogram działają także przez północ. Symulacja nie dopisuje godzin drugi raz do kosztu wizyty. |
| Prezentacja i trening | Odliczanie skoku, oglądanie śladu i trening mają oddzielne liczniki. Upływ czasu telefonu nie przedawnia kontraktów, nie zmienia zmęczenia i nie przynosi plonów. |

Nowy profil zaczyna szkolenie w pierwszą noc, 21.00, czyli minuta 960. Samouczek w piwnicy jest wyłączony z kosztów kalendarza, zmęczenia i odnawiania usług. Pierwszy swobodny powrót do kryjówki to nadal noc 1, zmęczenie 0. Koniec bez kolejnej obowiązkowej misji.

Doba trwa 1440 minut, od 05.00 włącznie do następnego świtu. Dzień = 1 + floor(minuty / 1440). Minuta zegarowa = (minuty + 300) mod 1440. Dni 1–7 tworzą tydzień 1, dni 8–14 tydzień 2 itd. Północ zmienia godzinę, ale pozostaje częścią tej samej nocy. Nie zerujemy numeru dnia po tygodniu.

| Pora miasta | Dostępność |
|---|---|
| 05.00–08.00 | Świt, karawany i otwarcie warsztatów |
| 08.00–17.00 | Dzień, handel i spotkania |
| 17.00–21.00 | Wieczór, tawerny i teatr |
| 21.00–02.00 | Noc, specjalni kupcy i kontakty |
| 02.00–05.00 | Późna noc, podziemia i rzadkie zdarzenia |

Powyższe przedziały sterują usługami. Fazy oświetlenia lokacji z §7 pozostają odrębne (05, 07, 18, 21). Początek włącznie, koniec wyłącznie. Zwykła oferta, podstawowe zakupy i sprzedaż są stale dostępne przez zastępców. Zamknięty punkt pokazuje następną godzinę otwarcia.

## 2. Koszty działań

| Działanie | Minuty świata | Zmiana zmęczenia |
|---|---:|---:|
| Planowanie, edycja, próba, powtórka, menu, handel, dialog, przyjęcie, zakup faktu, warsztat i przejście między usługami | 0 | 0 |
| Własny zwiad | 720 | +6 |
| Wykonana wizyta, także nieudana | 1440 | Według §5 |
| Poczekaj do wybranej godziny | Dokładna różnica | 0 |
| Drzemka w kryjówce | 240 | −25 |
| Sen w kryjówce | 480 | −60 |
| Pełny odpoczynek w kryjówce | 720 | Do 0 |
| Pokój u Borysa, 25 złota | Do kolejnego świtu | Do 0 |
| Posiłek, 10 złota | 0 | −10% przyrostu przy następnej wizycie |

Kryjówka daje darmowy odpoczynek od początku. Pokój jest wygodną opcją przy krótkim czasie do świtu. O 05.00 pokój kosztuje pełną dobę świata, co musi być widoczne przed zakupem. Czekanie do bieżącej godziny jest bezczynne, chyba że gracz jawnie wybierze następny dzień. Sen przesuwa grę natychmiast. Zmiana daty urządzenia nic nie daje. Posiłek nie sumuje się z kolejnym, drugi zakup blokujemy bez pobrania złota. Przy odpowiednim przywileju Borysa pierwszy posiłek w dniu świata kosztuje 0.

## 3. Terminy i wspólny kalendarz

- Termin bezwzględny = minuta przyjęcia + przydział w minutach. Typowe zlecenie 2–5 dób, pilne 1–2, wieloetapowe 4–10. Samouczek nie ma terminu. Oferty mogą mieć osobny termin przyjęcia. Nieprzyjęta oferta znika bez kary.
- Okno lokalne, np. 20.00–05.00, ogranicza czynności wewnątrz wizyty. Jeżeli koniec wypada przed startem, przypada następnego dnia zegarowego. Walidator wymaga wyjścia przed końcem okna. Przebieg po 05.00 obsługuje §14.4. Przejście przez północ nie dodaje drugiej doby.
- Blok wizyty obejmuje przygotowanie, wybraną godzinę wejścia, wykonanie i powrót. Plan w całości musi zmieścić się w 24 godzinach od startu bloku, zwiad w 12 godzinach. W razie potrzeby przed zatwierdzeniem zaproponuj osobne oczekiwanie i pokaż jego pełny koszt. Nie przenoś po cichu wejścia na inny dzień. Cele wydarzeń muszą trafić w rzeczywisty przedział występowania.
- Termin kontraktu dopuszcza rozliczenie dokładnie na granicy. Najpierw uznaj ukończone cele, potem zamknij niewykonane kontrakty, których termin już nadszedł. Bezczasowy automatyczny zwrot wymagany po ostatniej wizycie zalicz w tej samej transakcji. Odczyt raportu i odbiór przyznanej wypłaty później nie powodują porażki.
- Przed ruchem pokaż godzinę przed i po, koszt, nowe zmęczenie, wydarzenia i listę zagrożonych zobowiązań. Policz najkrótszy osiągalny wariant pozostałych wymaganych etapów, łącznie z oczekiwaniem, bez sumowania alternatyw. Gdy zabraknie czasu, ostrzeż również wtedy, gdy termin jeszcze nie mija. Domyślna akcja to „Wróć”. Odpoczynek lub inne zlecenie można świadomie zatwierdzić mimo konsekwencji. Zablokuj start konkretnego planu, który z góry nie może zmieścić się w swoim terminie, i wskaż alternatywę. Przy niewystarczających danych pokaż niepewność.
- Każde przekroczenie świtu rozlicz raz, po kolei, nawet gdy pomijamy kilka dni. Przetwarzaj też pośrednie daty ważności, obietnice i zdarzenia. Gdy kończą się w jednej minucie, kolejność to cele, wygaśnięcia, reset dnia i tygodnia, nowe wydarzenia. Rozliczenie terminu i kary ma osobny unikatowy identyfikator.

Przykład. Poniedziałek 21.00, termin środa 21.00. Zwiad do wtorku 09.00, pełny odpoczynek do wtorku 21.00, wykonanie do środy 21.00. Powrót na styk jest ważny. Dodatkowe 15 minut czekania przed wykonaniem spowoduje przekroczenie terminu. Interfejs musi ostrzec przed tym czekaniem.

## 4. Kalendarz miasta i rytm gospodarki

Na siedem dni od dziś pokaż terminy, okna, zaproszenia, wydarzenia, przywileje i datę utraty aktualności informacji. Stałe wydarzenia mogą współistnieć. Kolizja w jednej lokalizacji wymaga wskazania alternatywnej godziny albo oferty, zanim gracz przyjmie zadanie. Wiedza niepotwierdzona pozostaje pogłoską.

| Wydarzenie | Częstotliwość | Proponowane godziny i efekt |
|---|---|---|
| Festyn | Co 7 dni | 12–21, zlecenia społeczne |
| Turniej | Co 10 dni | 08–17, oferty turniejowe |
| Bal maskowy | Co 12 dni | 18–02, spotkania dworskie |
| Noc Księżyca | Co 14 dni | 21–05, alchemia |
| Aukcja | Co 15 dni | 17–21, przedmioty rzadkie |
| Zjazd kupców | Co 18 dni | 08–17, zlecenia handlowe |
| Święto plonów | Co 20 dni | 08–17, tańsze składniki |
| Dzień założyciela | Co 30 dni | 05–05 następnego dnia, opcjonalne zlecenia miejskie |

Pierwsze wystąpienie przypada na dzień równy okresowi. Pogoda i zdarzenia losowe używają odrębnego ziarna, daty i wersji danych. Ponowne otwarcie kalendarza nie zmienia ofert. Dzień targowy wynika z pięciu faktycznie rozegranych kontraktów, a nie z pięciu świtów. Zapowiedz go od kolejnego świtu na jedną dobę.

Świt odnawia limity usług, m.in. prezent i istotną rozmowę na NPC, maksymalnie trzy ręczne odświeżenia tablicy, treningi i wybór premii odpoczynku. W tygodniu powtarzany prezent daje 100/50/25/0% dodatniej wartości. Reset tygodnia co siedem dni o 05.00. Ważność faktów zapisuj w minutach, premia czytelni III to +1440 minut jednokrotnie. Zakończenie ważności oznacza nieaktualną informację w notatniku, bez kasowania historii.

Budowa i ogród korzystają z odrębnego licznika zamkniętych, rozegranych kontraktów. Sukces lub rzeczywista porażka liczą się raz, również w zadaniach wieloetapowych. Samo czekanie, upływ terminu bez próby, porzucenie i symulacja nie tworzą plonów, postępu budowy ani nagród. Rotacja sklepu co 3 rozegrane kontrakty, bonus katalogowy co 5 sukcesów.

**Propozycja przeciw nadużyciom do testów.** Samo przewijanie dni nie może bez końca obniżać rozgłosu ani produkować XP. Każde 1440 minut łącznego kosztu zwiadów i realnych wizyt daje −3 rozgłosu, z zachowaniem reszty. To jawna zmiana względem „każdy dzień” z §14.11. Pozostałe efekty rozgłosu zostają. Trening trwa równolegle 15/12/10/8/5 minut rzeczywistych według sali, do 3 treningów na dzień świata. Zachowaj premię do następnego skoku. XP za trening (5 × poziom przy starcie treningu) najwyżej raz na rozegrany kontrakt, bez gromadzenia uprawnień, pierwszy dostęp po szkoleniu. Wcześniejsza reguła dawała XP za każdy trening. Przetestować zmianę względem tempa z #68.

## 5. Zmęczenie i kondycja

Jedna zapisywana wartość F od 0 do 100. Kondycja = 100 − F i jest wyłącznie alternatywną prezentacją. Pokazujemy jeden pasek z liczbą, opisem i skutkiem. Nie ma drugiego kosztu, limitu podejść ani konieczności logowania się o konkretnej porze.

| F na początku wizyty | Stan | Modyfikator do testów fizycznych | Czas działań fizycznych |
|---|---|---:|---:|
| 0–24 | Wypoczęty | 0 | bez zmiany |
| 25–49 | Lekko zmęczony | 0 | bez zmiany, tylko wskazówka |
| 50–74 | Zmęczony | −3 p.p. | +5% |
| 75–89 | Wyczerpany | −6 p.p. | +10% |
| 90–100 | Skrajnie zmęczony | −10 p.p. | +15% |

Testy i czasy dotyczą działań oznaczonych jako fizyczne, w tym ruchu i transportu. Jedna akcja dostaje każdy efekt raz, również przy kilku ścieżkach. Dialog, czekanie w planie, ceny, XP, pasywne premie i zegary wydarzeń pozostają bez zmian. Czas akcji zaokrąglaj w górę do tiku po modyfikatorach. Testy stosują globalne limity. Start przy 100 jest dozwolony. Prognozę liczymy na stanie z chwili rozpoczęcia. Zmiana progu po rozliczeniu wpływa dopiero na następną wizytę.

### Koszt wysiłku jednej wizyty

1. Baza = 16 + 2 × (trudność w czaszkach − 1). Dla 1–5 czaszek kolejno 16, 18, 20, 22, 24.
2. Dodaj 2 za każde pełne 15 minut faktycznego działania fizycznego, najwyżej 8. Pasywne oczekiwanie nie zwiększa tego licznika. Szczytowe obciążenie do 75% udźwigu włącznie daje 0, powyżej 75% do 100% daje +4, legalne przeciążenie powyżej 100% daje +8. Uwzględnij aktualny udźwig. Brak dodatkowej kary za sam fakt porażki.
3. Dla każdej kategorii zamknij powtórzone źródła, następnie dodaj procenty redukcji przyrostu z sypialni, stroju, Siły, posiłku i premii odpoczynku. Globalny limit redukcji 50% zgodny z wyposażeniem. Przyrost = floor((baza z dodatkami × (100 − redukcja) + 50) / 100). Dodaj go raz do F i ogranicz do 100. Zwiad dodaje zawsze 6 i nie konsumuje premii.
4. Siła V „Niezmordowany” w tym wariancie zmniejsza o połowę skutki istniejącego stanu, nie dubluje redukcji jego przyrostu. Przykład −3 p.p. staje się −1,5 p.p., +5% czasu staje się +2,5%. „Oddech smoka” pomija kary przy rozpoczęciu akcji przez czas działania eliksiru. Nie zeruje F ani kosztu kolejnego rozliczenia. Jedna akcja rozpoczęta podczas efektu kończy się z ustalonym czasem.

### Przykład kontrolny

F=40. Zwiad daje 46. Wizyta 3 czaszki, 30 minut pracy fizycznej, obciążenie 80% to 20+4+4=28. Sypialnia III i posiłek dają razem 20% redukcji. Przyrost 22, po wizycie F=68. Następna wizyta miałaby −3 p.p. oraz +5% czasu. Drzemka obniża F do 43, więc usuwa obie kary. Bez odpoczynku trzy wizyty 2 czaszki po 30 minut wysiłku z lekką torbą dają kolejno F=22, 44, 66. Pierwsze trzy zaczynają się bez kary.

## 6. Sypialnia i premie

| Poziom | Koszt kroku w złocie | Redukcja przyrostu | Wybór po śnie |
|---|---:|---:|---:|
| I • słomiany materac | 0 | 0% | 0 |
| II • drewniane łóżko | 150 | 5% | 0 |
| III • wygodna sypialnia | 500 | 10% | 1 |
| IV • komnata mistrza | 1300 | 15% | 1 |
| V • królewska komnata | 3000 | 20% | 2 różne |

Redukcja jest stała, stosuj jedynie najwyższy poziom. Sen 8 h lub pełny odpoczynek 12 h we własnej kryjówce daje wybór raz na dzień zakończenia odpoczynku. Drzemka i pokój nie dają wyboru. Wybór można pominąć. Kolejny zestaw zastępuje poprzedni dopiero po potwierdzeniu. Efekty zużywa pierwsza prawdziwa wizyta, także nieudana. Wygaśnięcie oferty, zakup sprzętu, zwiad i próba ich nie zużywają.

- Wypoczęty — przyrost F mniejszy o 10%.
- Skoncentrowany — +3 p.p. do jednej kategorii testów.
- Lekki krok — hałas ruchu −5%.
- Pełen energii — +1 do udźwigu.
- Jasny umysł — dokładność analizy +5%, bez ujawniania ukrytych faktów.
- Pewny siebie — perswazja +5 p.p.

## 7. Ekrany i obsługa

1. Pasek kryjówki otwiera kalendarz na 7 dni. Pokaż dzień, porę, godzinę, stan F i najbliższy termin. Posłanie otwiera odpoczynek. Nie dodawaj obowiązkowego okna po samouczku.
2. Panel odpoczynku porównuje przed i po dla każdego wariantu. Przykładowy komunikat „Po śnie będzie środa, 06.00. Zmęczenie spadnie z 68 do 8. Zlecenie «Stary zegar» wygaśnie o 05.00”. Domyślnie wróć bez zmian.
3. Planer pokazuje zmodyfikowane czasy, źródła kary i przewidywane F po wizycie. Nieznane dane prezentuj jako zakres. Próba i wykonanie korzystają z tych samych wzorów, lecz próba zna tylko odkryte fakty. Raport pokazuje rzeczywisty koszt, zmiany dat i wykorzystane premie. Historia rozdziela czas działania od kosztu kalendarzowego.
4. Styl według #14. Ciemne drewno i czytelne cyfry, ikona oraz tekst niezależnie od koloru. PL/EN, skala do 150%, przewijanie, dotyk ≥48 dp.

## 8. Zapis, wznowienie i testy

- Zapisuj wersję reguł, minutę świata, F, terminy i okna, ważność faktów, liczniki dnia i tygodnia, rezerwacje, wykorzystane premie, stan treningu, resztę aktywnych minut rozgłosu, licznik kontraktów, identyfikatory transakcji i ziarna. Stary zapis z półdniami przelicz jako liczba półdni × 720 plus znana minuta początkowa. Przy braku godziny zachowaj względny czas pozostały i ustaw 05.00. Bez historycznych nagród lub kar. Starszy profil bez F ma 0. Nie resetuj istniejących kontraktów.
- Po potwierdzeniu zamroź stan, oblicz i utrwal atomowo wynik, koszt kalendarza i F, zużycie oraz rozliczenie. Do końca licznika przechowuj ukryty wynik i zarezerwowane zasoby. Dozwolone zakupy i trening dotyczą kolejnego planu, nie mogą zostać nadpisane przy ujawnieniu. Blokuj drugą wizytę, zwiad, wypoczynek i przewijanie czasu, dopóki trwa prezentacja. Bez ujawniania F po akcji lub wyniku przed raportem. Błąd zapisu zostawia poprzedni stan.
- Licznik prezentacji według §2.6, proponowane 10 s + 3 s × minuty planu, granice 30–180 s. Odliczanie monotoniczne. Po ponownym uruchomieniu urządzenia bez wiarygodnego pomiaru pokaż zapisany wynik bez ponownego naliczania. Trening przy braku wiarygodnego zegara wznawia zapisany pozostały czas. Odmowa powiadomień nie blokuje gry.
- Testy graniczne obejmują 23.59/00.00, 04.59/05.00, tydzień 7/8, terminy −1/0/+1 min, okno 20–05, 2 zwiady = doba, obciążenie 75/100%, progi F 24/25, 49/50, 74/75, 89/90 i 100, limit redukcji 50%, wygaśnięcie mikstury, brak podwójnego użycia premii, dwa równoległe kontrakty i przejście przez wiele świtów. Wczytanie, edycja, przewinięcie odtwarzacza, zmiana zegara telefonu i ponowne odebranie raportu nie mogą zmienić wypłaty.
- Kalibracja #68. Porównaj profile lekkie i ciężkie oraz sypialnię I/III/V. Mierz udział wizyt z karą, odpoczynki na 10 wizyt, odsetek utraconych terminów przez odpoczynek i zmianę liczby kontraktów do poziomu 30 po doliczeniu treningu. Cel roboczy to 2–3 zwykłe wizyty bez odczuwalnej kary. Nie wprowadzaj twardego limitu skoków.
