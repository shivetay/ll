# Priorytet 1 • od oferty do rozliczenia

[Otwórz wspólną makietę offline](Lockpick-Lords-kontrakt.html). Pobierz katalog docs/solo i otwórz plik w przeglądarce. GitHub wyświetla kod. Zaczynasz na tablicy. Wybierz „Sygnaturę cechu”, przyjmij umowę i wróć do karty 01. Odsyłacze poniżej uruchamiają przygotowane przykłady w osobnych sesjach. Przycisk Reset makiety wraca do tablicy.

| Nr | Widok | Przykład | Obraz | Główny zakres |
|---|---|---|---|---|
| 01 | Karta aktywnego zlecenia | [Makieta](Lockpick-Lords-kontrakt.html#01) | [PNG](Lockpick-Lords-kontrakt-01.png) | [LL-038](https://github.com/shivetay/ll/issues/38) |
| 02 | Tablica zleceń | [Makieta](Lockpick-Lords-kontrakt.html#02) | [PNG](Lockpick-Lords-kontrakt-02.png) | [LL-054](https://github.com/shivetay/ll/issues/54) |
| 03 | Szczegóły oferty | [Makieta](Lockpick-Lords-kontrakt.html#03) | [PNG](Lockpick-Lords-kontrakt-03.png) | [LL-038](https://github.com/shivetay/ll/issues/38) |
| 04 | Kalendarz świata | [Makieta](Lockpick-Lords-kontrakt.html#04) | [PNG](Lockpick-Lords-kontrakt-04.png) | [LL-007](https://github.com/shivetay/ll/issues/7) |
| 05 | Torba i sakiewka | [Makieta](Lockpick-Lords-kontrakt.html#05) | [PNG](Lockpick-Lords-kontrakt-05.png) | [LL-023](https://github.com/shivetay/ll/issues/23) |
| 06 | Weryfikacja planu | [Makieta](Lockpick-Lords-kontrakt.html#06) | [PNG](Lockpick-Lords-kontrakt-06.png) | [LL-022](https://github.com/shivetay/ll/issues/22) |
| 07 | Skok w toku | [Makieta](Lockpick-Lords-kontrakt.html#07) | [PNG](Lockpick-Lords-kontrakt-07.png) | [LL-024](https://github.com/shivetay/ll/issues/24) |
| 08 | Etapy zlecenia | [Makieta](Lockpick-Lords-kontrakt.html#08) | [PNG](Lockpick-Lords-kontrakt-08.png) | [LL-038](https://github.com/shivetay/ll/issues/38) |
| 09 | Nieudany skok | [Makieta](Lockpick-Lords-kontrakt.html#09) | [PNG](Lockpick-Lords-kontrakt-09.png) | [LL-040](https://github.com/shivetay/ll/issues/40) |
| 10 | Odbiór nagrody | [Makieta](Lockpick-Lords-kontrakt.html#10) | [PNG](Lockpick-Lords-kontrakt-10.png) | [LL-025](https://github.com/shivetay/ll/issues/25) |

## Kontrakt wspólny dla dziesięciu ekranów

To projekt gry solo po jednym zadaniu szkoleniowym. O przyjęciu kolejnego zlecenia decyduje gracz. Propozycjami do sprawdzenia są układ, nazwy przykładów, wybór między dwiema trasami, uzgodnienie materiału i terminy poszczególnych faktów. Reguły liczbowe pochodzą z [generatora ofert](Lockpick-Lords-generator-zlecen.md), [czasu](Lockpick-Lords-czas-solo.md), [progresji](Lockpick-Lords-progresja-solo.md), [reputacji](Lockpick-Lords-reputacja-solo.md) i [raportu](Lockpick-Lords-raport-i-powtorka.md).

**Kolejność gry.** 02 → 03 → 01 → 04 → 05 → 06 → 07. Po ujawnieniu wyniku 08 pokazuje zaliczenie etapu pośredniego, 09 porażkę lub wycofanie, 10 zamknięty sukces. Z 08 i z odwracalnej porażki można wrócić do 01. Pomyślna wizyta pośrednia nie wypłaca nagrody. Raz zamkniętej umowy nie uruchamiamy ponownie. Kolejny szkic korzysta z aktualnego stanu.

| Zdarzenie | Właściciel zmiany | Trwały efekt w grze |
|---|---|---|
| Przypięcie, porównanie, odrzucenie | Widok tablicy | Brak opłaty, rozpoczęcia terminu i zużycia ochrony |
| Przyjęcie | Umowa | Jedna migawka warunków, czas rozpoczęcia i termin |
| Zwiad lub odpoczynek | Zegar | Czas, F, ważność faktów i ponowna walidacja |
| Edycja torby, okna lub planu | Szkic | Nowa wersja, unieważnienie prognozy |
| Potwierdzenie | Wizyta | Rezerwacja, wynik i ślad pod jednym ID przed prezentacją |
| Ujawnienie | Raport | Jeden odczyt skutków wizyty, nowy stan umowy |
| Zamknięcie | Rozliczenie | Jeden zapis nagrody albo kary końcowej |
| Odebranie i powtórka | Poczta | Tylko status przeczytania i pozycja odtwarzacza |

**Oprawa.** Poziomy ekran 1280 × 720, ciemna stolarka, mosiężne litery, brudny pergamin, ostre piksele i bursztynowe okna. Po lewej nawigacja, pośrodku scena z czytelnym podpisem, po prawej zmienne dane i stały dostęp do decyzji. Na wąskim ekranie lista przechodzi nad kartę. W grze kolejne zakładki udostępnia stan umowy. W demonstratorze można sprawdzić również puste stany. Docelowo dolny pasek wraca do ostatniego kontekstu, utrzymuje filtr i fokus. Przyciski co najmniej 48 dp, przerwy 8 dp, nazwy przy ikonach, kolejność czytnika od statusu do akcji. Tekst PL/EN ma się zawijać, istotne informacje nie mogą zależeć od koloru, dźwięku ani animacji.

## 01. Karta aktywnego zlecenia

Wejście z kryjówki, tablicy, kalendarza lub po zatwierdzeniu oferty. Bez umowy ukaż nazwę tablicy i jedno przejście. Przy aktywnej pokaż klienta, typ, znaną lokację, datę, cele, ważność informacji i kwotę bazową. Po zamknięciu główna akcja prowadzi do zapisanego wyniku.

- **Cele.** „Sygnatura cechu” u Heleny w Domu kartografów ma dwa etapy po 50%. Potwierdź sygnaturę i dostarcz odpis. Zachowanie pieczęci jest dodatkowe. Suma wag obowiązkowych to 100%. Przykład pierwszej wizyty pokazuje 50% po zaliczeniu, bez wypłaty połowy kwoty.
- **Decyzja.** Przy braku faktu wskaż kalendarz i źródło. Po potwierdzeniu wskaż pakowanie. Raport z poprzedniej wizyty, atlas i historia pozostają dostępne. W grze miniatura mapy pochodzi z wiedzy gracza. Brak danych pokaż jako nieznany obszar. Atlas osobno ilustruje dostępne lokacje.
- **Czas.** Zapas bez zwiadu = termin − teraz − 1440 × pozostałe wizyty. To górna granica. Obok pokaż datę najwcześniejszego powrotu z uwzględnieniem wiedzy, oczekiwania i zwrotów. W próbce o 18.00 dnia pierwszego termin przypada o 18.00 dnia piątego. Dwie wizyty zostawiają 2880 minut, po zwiadzie 2160.
- **Wycofanie.** Przed porzuceniem pokaż utratę 35% bazowego R, brak częściowych XP i zwrot własności klienta. Dla K4 oznacza to 5 R. Domyślne „Wróć” zachowuje stan. Oferta pomocowa ma własny wyjątek. Przy działającym liczniku zablokuj wycofanie.

## 02. Tablica dostępnych zleceń

Wspólna lista u Maurycego, w gildii i kryjówce. Pokaż nazwę, K, trudność, czas, liczbę wizyt, wymagania wejścia, bazę wypłaty i przypięcie. Otwórz 03 dotknięciem karty. „Jedna wizyta” zawęża widok, „Najwyższa wypłata” zmienia kolejność bez generowania nowych ofert. Zachowaj ID zaznaczenia. Gdy filtr wykluczy wybór, ustaw pierwszą widoczną kartę. Pusty wynik ma akcję „Wyczyść filtry”.

| Przykład L4 • R420 | K | Wizyty / doby | Baza złota / XP / R | Zastosowanie |
|---|---:|---|---|---|
| Srebrny guzik | 2 | 1 / 2 | 90 / 54 / 10 | Pierwsza pozycja, od klienta komplet informacji |
| Sygnatura cechu | 4 | 2 / 4 | 154 / 86 / 17 | Przeniesienie dowodu między etapami |
| Bursztynowa brosza | 4 | 1 / 3 | 140 / 86 / 17 | Odzyskanie własności |
| Księga barwników | 6 | 2 / 5 | 209 / 112 / 22 | Dłuższy wariant, dwie czaszki |

Docelowa tablica używa jednego ziarna i numeru generacji. L−2, L, L, L+2 lub L+3, z przycięciem do zakresu rangi. Dodatkowe sloty za Mistrza cienia i gabinet II. Przy H≥75 maksymalnie trzy karty. Pilne wymagają odpowiedniej rangi. Odświeżenie kosztuje 20 × L do trzech razy na dobę od 05.00. Nigdy nie pobieraj opłaty za ponowne wejście. Przypięcie jest zakładką. Zachowanie oferty między generacjami wymaga przysługi Maurycego. Po trzech końcowych porażkach pierwszą pozycję zastępuje „Burzowa noc” bez kosztu wejścia.

## 03. Szczegóły oferty

Pokaż portret lub pieczęć klienta, przedmiot umowy, cele w kolejności, okna, przedmioty użyczone i zwracane, możliwe premie, liczbę prób i skutki porażki. Na ekranie porównania trzymaj osobno nominalną wypłatę i koszt przygotowania. Gracz może wrócić do tablicy bez odrzucania puli. Przy aktywnej umowie zablokuj podpisanie drugiej.

**Przykład uzgodnienia.** Przy dokumentach można poprosić klienta o arkusz. Potwierdzenie zapisuje ustalenie dla jednej oferty. Przy wolnym miejscu po pierwszym etapie arkusz trafia do torby. Pełna torba pozostawia konieczność ręcznego wyboru przy pakowaniu. Własny arkusz jest dostępny również bez uzgodnienia. Brak dodatkowej wypłaty za samo otwarcie rozmowy. W grze przedmiot klienta jest związany z umową i nie podlega skupowi. Dalsze warianty negocjacji wymagają osobnego balansu.

Dwie sakiewki stanowią punkt odniesienia. Maksymalna grzywna zależy od K i dostępnego portfela. Wskaż bieżącą ochronę. Pierwsze trzy przyjęte losowe kontrakty dostają ochronę na wszystkie wizyty. W próbce postać jest już poza tym okresem. Podpisanie zamraża klienta, K, mapę, cele, wersję stawek, ochronę, termin i uzgodnienia. Przelicz warunki przy zapisie i odrzuć nieaktualną ofertę przed pobraniem kosztu.

## 04. Kalendarz i zegar świata

Rozróżnij minuty świata, sekundy wewnątrz wizyty i rzeczywiste sekundy licznika. Doba ma 1440 minut od 05.00. Północ zmienia godzinę, następny dzień zaczyna się o świcie. Ścieżka czasu pokazuje teraz, okno klienta, prognozowane wyjście, ważność faktu i termin. Warstwy kalendarza w grze obejmują pogodę, wydarzenia i znaną dostępność rozmówców. Nie potwierdzaj nieznanego harmonogramu.

| Wybór | Koszt świata | Konsekwencja |
|---|---:|---|
| Czekanie | 15 albo 1440 min w przykładzie | Bez dodatkowego F i odnowienia przywilejów kontraktowych |
| Własny zwiad | 720 min | +6 F, potwierdzenie ważne w próbce 2880 minut od uzyskania |
| Pełny odpoczynek | 720 min | F do zera, bez postępu budowy |
| Wizyta | 1440 min | Wlicza wejście i powrót również po porażce |
| Próba lub powtórka | 0 | Bez zmiany świata i ekwipunku |

Przy każdym przesunięciu pokaż skutek i zagrożone terminy. Odmowa niczego nie zmienia. Zgoda może świadomie pozostawić niewykonalny plan, ale zablokuj jego start. Powrót dokładnie na granicy terminu zalicza umowę. Wyjście z lokalnego okna wymaga zakończenia **przed** jego końcem. W przykładzie 20.35 + 25 min daje 21.00 i blokadę. Samo odczytanie wyniku nie powiększa kosztu wizyty. Czas przewinięty przez oczekiwanie nie obniża H.

## 05. Torba i sakiewka

Cztery bazowe miejsca. Pokaż przedmiot, wolne sztuki, stos, zajęte miejsce, masę, pozostałą trwałość, właściciela oraz kartę wymagającą przedmiotu. W wersji docelowej osobne zakładki obsługują zestaw, rolę, [przebranie](https://github.com/shivetay/ll/issues/34#issuecomment-7714145530), [prototyp](https://github.com/shivetay/ll/issues/34#issuecomment-7714391177), mikstury i formę. Wyposażenie pozostaje edytowalne do zatwierdzenia wizyty. Konfiguracje i stosy pochodzą z [magazynu](Lockpick-Lords-magazyn.md). Nie zabieraj przedmiotu zajętego przez inną wizytę, sprzedaż lub usługę.

| Przykład | Masa | Znaczenie |
|---|---:|---|
| Kwit klienta | 1 | Wymagany w każdej wizycie, pozostaje do końca umowy |
| Arkusz | 1 | Wymagany przy odpisie, zużywany po wykonaniu |
| Lupa | 2 | Opcjonalna, w próbce 80/100 |
| Prowiant | 2 | Przykład zapasu wpływającego na obciążenie |
| Szkicownik | 1 | Przykład dodatku obserwacyjnego |

„Spakuj wymagane” proponuje minimalny zestaw dla bieżącego etapu. W demonstracji żądanie zastępuje wybór, bez zakupów. W grze przy zmianie chronionego zestawu pokaż różnice do akceptacji. Uwzględnij miejsce na powrót z celem. Przy udźwigu 6 masa 4 daje 0 dodatkowego F, 5–6 daje +4. Powyżej limitu zablokuj start, chyba że postać ma uprawnienie do przeciążenia, wtedy +8. Przeniesienie własnego złota do sakiewki jest rezerwacją. Wylicz maksymalny koszt wykonalnej gałęzi, zamiast sumować wzajemnie wykluczające się wydatki.

Plan A nie wymaga pieniędzy. Wariant B oznacza usługę skryby za 10. Ustawienie 20 daje 10 wydane i 10 odblokowane. Portfel 200 po tej usłudze wynosi 190 przed innymi skutkami. Nigdy nie dopisuj zwrotu jako dochodu.

## 06. Weryfikacja planu

Sprawdź po kolei aktywność umowy, gotowość etapu, dostępne dowody, aktualność faktów, wymagania kart, stan wyposażenia, pojemność, wydatki, czas i wyjście. Przy każdym problemie pokaż źródło, skutek i przejście do korekty. Czerwone blokady uniemożliwiają start. Ostrzeżenia o niepełnej wiedzy nie mogą zdradzać ukrytego obiektu. Nie unieważniaj umowy z powodu samej zmiany prognozy.

- **Plan A.** Hol, galeria, powrót. Bazowo 20 minut. **Plan B.** Hol, skryba, powrót. Bazowo 25 minut. Są to dwa gotowe skróty. Docelowy [planer](Lockpick-Lords-planer.md) obsługuje kolejność, warunki przejścia i edycję kart.
- Wejście o 20.00 lub 20.35. F od 50/75/90 oznacza odpowiednio −3/−6/−10 pp w testach i +5/10/15% czasu. W próbce czas zaokrąglamy w górę do minuty. Drugi termin wariantu B jest zablokowany przy wyjściu równym 21.00. Pokaż wcześniejsze wejście albo krótszą trasę.
- Próba nie zmienia kwot, zużycia, XP, F, terminu, wiedzy ani ziarna wizyty. W demonstracji etykiety 75%/10% i 85%/5% oznaczają przykładową szansę sukcesu i schwytania przed korektą F. Nie są pomiarem generatora. Nieznane ryzyko pokaż osobno. Po edycji usuń stary wynik i ignoruj spóźnioną odpowiedź starszej wersji.
- „Ruszamy” otwiera drugie potwierdzenie z rezerwacją i czasem powrotu. Ponownie sprawdź wersję planu, magazynu i zegara. Błąd zapisu zostawia ostatni poprawny szkic. W grze zapisz parametry, stan wejścia, wynik, ślad i rezerwacje atomowo, zanim pokażesz licznik.

## 07. Skok w toku

Na ekranie widać numer wizyty, pozostały czas i pasek. Wyłącz dostęp do drugiej wizyty, edycji, zwiadu, odpoczynku i przewijania czasu. Nie ujawniaj wyniku przez zmianę F, salda, ikon, muzyki, oferty rynku lub wiadomości. W docelowej kryjówce i mieście pokaż ten sam pasek. Zakupy i trening dotyczą wyłącznie przyszłego przygotowania. Po ujawnieniu zastosuj zarezerwowane zmiany bez nadpisania reszty profilu.

Licznik prezentacji = 10 sekund + 3 sekundy × minuty planu, zakres 30–180 sekund. Dla A bez kary to 70 s, dla B 85 s. Mierz czas monotonicznie. Makieta udostępnia skrót „Test • zakończ odliczanie”. Obie ścieżki czytają jeden zapisany wynik. Wznowienie z wiarygodnym pomiarem w grze kontynuuje pozostały czas. Przy jego braku odczytaj utrwalony raport. W demonstracji przeładowanie z dostępnym zapisem sesji wykonuje ten drugi wariant. Nie wykonuj ponownie symulacji.

## 08. Etapy zlecenia

Oddziel listę etapów od historii wizyt. Każdy etap ma wagę, wymagany dowód, okno, status i zależności. Każda wizyta ma własne ID, datę, wynik, koszt, zmiany wiedzy i czujności. Wymagania równoległe sprawdzaj przed wyjściem. Suma prób nie jest miarą postępu.

1. W próbce po zwiadzie D2 06.00 potwierdzenie jest ważne do D4 06.00. Pierwszy powrót D3 06.00 utrwala wzór. Klient nie wypłaca jeszcze złota. Kwit zachowuje to samo ID.
2. Przygotuj arkusz. Przy drugim starcie sprawdź aktualność wpisu, ważność kwitu i godzinę. W przykładzie wpis musi być aktualny przy starcie. Po uzyskaniu samodzielnego odpisu wygaśnięcie wskazówki nie kasuje ukończonego celu. Późniejsze wejście wymaga ponownego zwiadu.
3. Po drugiej udanej wizycie automatyczne przekazanie odpisu jest częścią zamknięcia. Osobny wymagany zwrot w innych szablonach musi mieć własną pozycję w harmonogramie. Klucze, oryginały i wypożyczone przedmioty oznacz jako odebrane, użyte, zwrócone lub oczekujące. Nie duplikuj obiektu po wznowieniu.
4. Między etapami zachowaj rozpoznane fakty wraz z datami, decyzje NPC, stan przedmiotów i czujność przypisaną do lokacji. Pierwsze schwytanie w przykładzie daje +40 czujności. Zaliczonego etapu nie naliczaj ponownie. Dopiero zamknięcie rozegranej umowy przesuwa liczniki budowy, ogrodu i serii.

## 09. Nieudany skok

Najpierw pokaż wynik wizyty i stan umowy. Następnie maksymalnie trzy znane przyczyny z odnośnikami do zdarzeń, bilans wydatków, utracony łup, zachowane postępy, wolny czas i następną decyzję. Oddziel przyczyny pewne od hipotez. Nie ujawniaj ukrytych informacji. Przy braku celu i możliwości kontynuacji proponuj „Popraw przygotowania”. Przy zamknięciu pokaż historię i tablicę. Częściowy sukces spełniający cel główny przechodzi do 10.

| Zdarzenie | Strata bazowego R | H przed redukcją | Dalszy stan |
|---|---:|---:|---|
| Pierwsze schwytanie | 50% | +20 | Powrót, jeśli wykonalny |
| Drugie schwytanie | 50% | +20 | Umowa zakończona |
| Ucieczka, można wrócić | 0 | +5 | Aktywna |
| Ucieczka końcowa | 25% | +5 | Nieudana |
| Upływ terminu | 35% | +5 | Nie doliczaj wizyty |
| Porzucenie | 35% | 0 | Bez XP |
| Złamanie obowiązkowego „bez śladów” | 40% | +10 | Szczególne skutki z LL-040 |

Jedna przyczyna główna. Przy zbiegu schwytania i terminu zastosuj tylko schwytanie. W = środki po rzeczywistych wydatkach i zwolnieniu niewydanej sakiewki. Grzywna to mniejsza z 50% bazowego złota przed typem oraz 15% W, następnie ochrona i zaokrąglenie w dół. Nie naliczaj długu. Pierwsze trzy chronione umowy stosują 0,5 przed zaokrągleniem grzywny, straty R i dodatniego H. Ochrona nie obniża wydatków. Każde 1440 aktywnych minut obniża H o 3. Zsumuj wzrost i redukcje przed ograniczeniem do 0–100.

Przy K4, H10, R420, W200 i braku ochrony pierwsze schwytanie daje grzywnę 30, portfel 170, R413, H27. Przy ponowieniu zachowaj poniesione koszty, bez częściowego XP. Dopiero końcowa porażka przyznaje w dół 25% bazowego XP po typie za faktycznie zaliczoną część. Dokumenty K4 przy 50% postępu dają 10 XP. Druga kara za tę samą przyczynę jest błędem. Po serii 2/3/4/5 przegranych stosuj kolejno podpowiedź, ofertę pomocową, zestaw szkoleniowy i bezpłatną wskazówkę zgodnie z LL-040.

## 10. Odbiór nagrody

Pokaż stan celu, liczbę sakiewek i przyczyny pominięcia warunku, kwotę umowy, XP, reputację, rozgłos, wydatki, zwolnione rezerwy i stan portfela. Wartość niesprzedanego łupu pokazuj poza zmianą gotówki. Raport odsyła do powtórki, rozładunku torby lub kolejnej oferty. Pełny magazyn przechowuje przypisane przedmioty w odbiorze oczekującym. Ponowne otwarcie lub próba odbioru nie przyznaje drugiej kopii.

- Jedna sakiewka za realizację celu, druga za uniknięcie schwytania i alarm poniżej 2, trzecia za co najmniej dwa kwalifikujące się kryteria dodatkowe zgodnie z raportem. Przypisz każdy warunek tylko raz. W próbce wariant częściowy oznacza dostarczony cel przy utraconym warunku dodatkowym i ocenie 1. Pełny wariant zakłada komplet warunków na 3. Po niepowodzeniu demonstrator ogranicza ocenę do 2.
- Podstawy złota, XP i R to 40 + 25K, 30 + 12K i 6 + 2K. Pomnóż przez typ, następnie przez właściwy współczynnik oceny 0,8/1/1,2 z dodatkami. Pierwsze udane podejście +10% złota i R, +15% XP. Zwiad +10% XP. Limit współczynnika 1,50. Obowiązkowa druga wizyta nie jest ponowieniem. Zaokrąglaj dodatnie kwoty na końcu, połówki w górę. Sprawdź wyjątki poziomu i rangi w LL-040. Sukces na co najmniej dwie sakiewki odejmuje dodatkowe 8 H raz.
- **Kontrola „Sygnatury cechu”.** Przy dwóch sukcesach, zwiadzie i bez wydatków wynik to 140 × 1,1 × 1,3 → 200 złota, 78 × 1,1 × 1,45 → 124 XP oraz 14 × 1,2 × 1,3 → 22 R. Stan końcowy 400 złota, R442, H0 i F52 przy lekkim zestawie. Wynagrodzenie jest już w saldzie. „Potwierdź odbiór” oznacza przeczytanie powiadomienia.

## Kontrola i granice demonstratora

1. Bez fragmentu adresu rozpocznij na 02. Filtruj, porównaj i anuluj. Następnie podpisz „Sygnaturę cechu”. Sprawdź blokadę startu bez wiedzy i kwitu.
2. Zrób zwiad, spakuj wymagane rzeczy, wypróbuj B z zerowym budżetem i godziną 20.35. Usuń obie blokady. Dla przykładu bez wydatków wybierz A o 20.00.
3. Uruchom próbę i porównaj stan. Uruchom skok i zakończ licznik. Po pierwszym etapie oczekuj 50% i 0 wypłaty. Przygotuj arkusz, ukończ drugi etap i porównaj z sekcją 10.
4. Przy nowym profilu wybierz „Srebrny guzik”. W polu „Test wizyty” ustaw schwytanie dwukrotnie, osobno przed każdym startem. Oczekuj 170, potem 145 złota, zamknięcia i braku trzeciej wizyty. Osobno sprawdź ucieczkę, anulowanie rezygnacji i porzucenie.
5. Na dwudniowej umowie dwa pełne odpoczynki pozostawiają dokładnie jedną dobę. Start jest dozwolony. Po dodatkowych 15 minutach zablokuj go. Przewiń do terminu i odczytaj przyczynę.
6. Automatyczne sprawdzenia uruchamia lokalny plik z dopiskiem `?qa` przed ewentualnym fragmentem adresu. Odczytaj status u dołu lub atrybut `data-result` w elemencie body. Test ma osobny klucz sesji. Zawiera kontrolę przycisków, przejść, czterech wyników, terminu, sakiewki, ponowienia i wczytania oczekującego raportu.

**Ograniczenia.** To polski prototyp z czterema przygotowanymi ofertami, dwiema trasami i jawnym wyborem wyniku do testów. Nie wykonuje obliczeń pełnego świata ani losowania wyników. Na końcu umowy reset umożliwia przejście kolejnego scenariusza. Przykładowe kwoty, wiedza i obciążenie nie odczytują innych makiet. Dane przechowuje sessionStorage w bieżącej karcie, przy braku dostępu pozostają w pamięci. Zapis przeglądarkowy nie zapewnia właściwości atomowego zapisu gry. Integracja z Godot, właściwy generator, kary specjalne i ochrona, wirtualny magazyn, pełne negocjacje, tło telefonu, wersja EN oraz dostępność wymagają osobnego odbioru. Łącza ze strzałką otwierają wcześniejsze przykłady, bez przekazywania stanu.
