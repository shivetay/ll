# Lockpick Lords • księga oprawy Ravengradu

Projekt produkcyjny dla gry solo offline. Materiał do wdrożenia i prób w [LL-014](https://github.com/shivetay/ll/issues/14) i [LL-026](https://github.com/shivetay/ll/issues/26). Pierwsza scena pokazuje kryjówkę po powrocie z piwnicy Borysa. Po szkoleniu gracz wybiera kierunek samodzielnie. Muzyka i obraz nie zapowiadają obowiązkowej fabuły.

[Interaktywny katalog do pobrania](Lockpick-Lords-oprawa.html) · [Montaż odsłuchowy WAV, 32 sekundy](Lockpick-Lords-oprawa.wav) · [Obsada, 55 widoków i 40 kart](Lockpick-Lords-rezyseria.md)

Pobierz HTML i otwórz go lokalnie. Zakładki pozwalają zmienić wnętrze, pogodę, mimikę, ruch, język wybranych przykładów, muzykę i efekty. „Zapisz atlas PNG” eksportuje zaznaczony zestaw. „Zapisz WAV” zapisuje sam sygnał bez ustawień odsłuchowych. Muzyka i efekty grają po świadomym uruchomieniu. Pierwsze osiem sekund montażu to kryjówka, następnie handel, podziemia i menu. Co cztery sekundy słychać przykład pojedynczej czynności.

![Kryjówka po samouczku](Lockpick-Lords-oprawa-0.png)

| Plansza | Próba |
|---|---|
| [Kryjówka](Lockpick-Lords-oprawa-0.png) | Porównaj trzy etapy i opady za oknem. |
| [Znaki i przedmioty](Lockpick-Lords-oprawa-1.png) | Wybierz kartę A01–A40 lub symbol U01–U24. Odsłuchaj przypisany akcent. |
| [Twarze Ravengradu](Lockpick-Lords-oprawa-2.png) | Porównaj sześć emocji tej samej osoby. |
| [Ciężar kroku](Lockpick-Lords-oprawa-3.png) | Zatrzymaj ruch i przejdź sekwencję klatka po klatce. |
| [Dom cechu](Lockpick-Lords-oprawa-4.png) | Sprawdź położenie wejścia po rozbudowie. |
| [Nad dachami](Lockpick-Lords-oprawa-5.png) | Zmień porę dnia bez zmiany układu ulicy. |
| [Plan skoku](Lockpick-Lords-oprawa-6.png) | Porównaj pięć punktów, widoczność i stany trzech kart. |
| [Karty i typografia](Lockpick-Lords-oprawa-7.png) | Przełącz PL/EN oraz 100, 125 i 150%. |
| [Biblioteka efektów](Lockpick-Lords-oprawa-8.png) | Wybierz S01–S32, sprawdź napis przy wyciszeniu. |
| [Muzyka miejsc](Lockpick-Lords-oprawa-9.png) | Porównaj M01–M10. Zmień głośność muzyki bez wyciszenia efektów. |

## Zasada przewodnia

Nocny Ravengrad rozpoznaje się po smugach wody pod oknem, sadzy nad knotem i jaśniejszym drewnie w miejscu, gdzie dłoń przez lata przesuwała rygiel. Ubóstwo widać w naprawianych przedmiotach. Bogactwo widać w jakości splotu, symetrii kamienia i liczbie suchych świec. Nawet w pałacu ślad popiołu zostaje przy palenisku. Dorosłe sylwetki, ciężkie tkaniny i powściągliwa mimika. Odrzucamy cukierkowe barwy, karykaturalne głowy, świetliste ramy każdej karty i deszcz monet.

| Materiał | Barwy referencyjne | Rysunek i dźwięk |
|---|---|---|
| Sadza i żelazo | #0C1115, #161E23, #263239 | Krawędzie przerywane, pojedyncza jasna rysa. Krótki, nierówny rezonans. |
| Mokry łupek | #405056, #627272 | Poziome smugi po 2–6 pikseli, odbicia urywane w fugach. Krok z krótkim odbiciem. |
| Dąb i skóra | #39291F, #674630, #956340 | Słoje wzdłuż belki, ciemna krawędź szwu. Matowy stuk i opór powierzchni. |
| Wosk i miedź | #B07C4A, #EFBB73 | Akcent przy źródle ciepła lub decyzji. Zużyty stempel, drobny metal. |
| Pismo | #EDD7B2 na #161E23 | Jasne cyfry i litery bez wzoru pod tekstem. |
| Konflikt i potwierdzenie | #723832, #64877C | Kolory tła znaku, jasny tekst, przekreślenie lub haczyk. |

Zachowaj trzy plany wartości. Tło ma niską rozpiętość, przedmioty średnią, a aktywna krawędź i pismo najwyższą. Na scenę wybierz jeden punkt skupienia i dwa słabsze źródła. Punkt interakcji ma czytelny zarys również w dzień. Ziarnistość i wilgoć są stałe w obrębie materiału. Ruch dotyczy światła, deszczu i gestów. Zmiana dekoracji nie może przelosować świata.

## 01. Biblioteka ikon i kafli

[Arkusz 64 znaków PNG](Lockpick-Lords-atlas-ikony.png). Osiem kolumn i osiem rzędów. Komórka 32 × 32, rysunek oparty na siatce 8 × 8 powiększonej trzykrotnie. Indeks od zera, lewo do prawa. Pierwsze 40 znaków zachowuje identyfikatory i glify [katalogu kart](Lockpick-Lords-karty-akcji.json). Ostatnie trzy rzędy to nawigacja, wartości i stany. W grze pole dotyku obejmuje podpis i tło. Przy najmniejszej skali pozostaw pojedynczy kontur i czytelny prześwit.

| ID | Zastosowania w kolejności |
|---|---|
| U01–U08 | Dom · Mapa · Zegar · Złoto · Reputacja · Rozgłos · Zmęczenie · Wiedza |
| U09–U16 | Relacja · Pogoda · Profil · Ustawienia · Nowe · Wybór · Konflikt · Blokada |
| U17–U24 | Nieznane · Gotowe · Plan B · Próba · Pauza · Odtwórz · Wycisz · Napisy |

**Kafle i mapa.** Wzorzec układu to wariant 4, lokalnie mockups/pixel-art/02-plan-skoku.png. W grafice przestrzeni proponujemy moduł 16 × 16 px i grupy wielokrotności. Warstwy od spodu to podłoże, przejścia, ściana, obiekt, aktor, strefy, linia trasy, etykiety, interfejs. Kotwica kafla w lewym górnym rogu, postaci pośrodku stóp, obiektu w punkcie zajętości. Plan i raport czytają to samo piętro, ID i współrzędne. Odbicie przedmiotu nie odwraca numeru ani napisu.

Zestaw produkcyjny na rodzinę obejmuje podłoże czyste i trzy odmiany zużycia, ściany w 16 kombinacjach sąsiedztwa, narożniki, próg, wejście otwarte i zamknięte, cień, schody oraz obrys interakcji. Przechowuj osobno maskę logiki i dekorację. Dla każdej z [48 grup prefabów](Lockpick-Lords-prefaby.md) przeprowadź próbę przy czterech legalnych orientacjach tam, gdzie dopuszcza je projekt. Wariant nieobsługiwany ma być jawnie wyłączony. Lista materiałów 12 rodzin znajduje się w reżyserii.

Stany ikony obejmują podstawowy, fokus, wybór, użycie, niedostępność, konflikt, gotowość i nieznany. Nie blokuj powodu niedostępności za nieaktywnym przyciskiem. Uszkodzenie sprzętu ma pęknięcie i liczbę, rzadkość nazwę i liczbę nacięć. W nieznanym polu ukryj sylwetkę oraz identyfikator obiektu.

## 02. Portrety NPC i emocje

[Osoby 01–20](Lockpick-Lords-atlas-npc-01.png) · [21–40](Lockpick-Lords-atlas-npc-02.png) · [41–60](Lockpick-Lords-atlas-npc-03.png). Trzy arkusze 480 × 1840, jedna osoba na rząd, komórka 80 × 92. Prototypy modułowe używają wspólnej konstrukcji twarzy. Przy finalnym rysunku zachowaj rozpoznawalny nos, linię szczęki, wiek, ślad pracy i kierunek światła każdej postaci. Imiona nie są identyfikatorami. Kolejność arkuszy w osobnym wykazie.

| Kolumna | Ekspresja | Zdarzenie i ograniczenie |
|---|---|---|
| 1 | Spokój, wzrok na rozmówcy | Wejście do dialogu, bez informacji o wyniku. |
| 2 | Życzliwość, lekki ruch kącików ust | Przyjęcie pomocy, bez infantylnego uśmiechu. |
| 3 | Podejrzenie, spojrzenie w bok | Jawne pytanie o sprzeczność. Nie sygnalizuj ukrytego testu. |
| 4 | Gniew, brwi ściągnięte do środka | Reakcja po decyzji. Nie podmieniaj stanu przed zapisem. |
| 5 | Zmęczenie, niskie powieki | Późna pora lub wyczerpanie rozmówcy. |
| 6 | Zaskoczenie, rozchylenie ust | Krótki akcent po ujawnieniu faktu, powrót do nastroju. |

Najpierw reakcja na potwierdzoną kwestię, potem stan rozmowy, następnie spokój. Odczyt historii odtwarza zapisaną ekspresję. Brak portretu daje anonimowy kaptur z etykietą. Nie ujawniaj niepoznanego NPC przez barwę rodu. Wspólna osoba, np. Archiwista, zachowuje twarz w bibliotece i Alei. Borys ma osmolony fartuch i ciężkie powieki, Helena ślad atramentu i okulary, Wiktor przepaskę, Eleonora metalowe zapięcie. Do małych kart wytnij twarz bez zmiany proporcji.

## 03. Animacje postaci

[Arkusz ruchu PNG](Lockpick-Lords-atlas-ruch.png) ma 256 × 192 px, osiem kolumn i cztery rzędy po 32 × 48. Podgląd odtwarza osiem faz na sekundę. Rysunek boczny pokazuje pierwszy kierunek. Do produkcji przygotuj przód, tył, oba profile i przejścia, zachowując stronę sakwy oraz charakterystyczne znaki. Docelowa wysokość dorosłego około siedmiu głów. Podparcie stopy ustala położenie, peleryna podąża z opóźnieniem jednej klatki.

| Czynność | Klatki i tempo docelowe | Punkty synchronizacji |
|---|---|---|
| Spoczynek | 8 przy 4 kl./s | Oddech o 1 px, bez przesuwania stóp. |
| Chód | 8 przy 8 kl./s | Fazy 1 i 5 kontakt, 3 i 7 przeniesienie ciężaru. Odległość reguluje tempo. |
| Skradanie | 8 przy 6 kl./s | Niższy środek ciężkości, krótszy wykrok, materiał później niż bark. |
| Sięganie | 8 przy 8 kl./s | Przygotowanie 1–3, kontakt 4–5, wycofanie 6–8. Stan obiektu wyłącznie ze śladu. |
| Obrót, przysiad, oglądanie | 4 / 6 / 8 | Ruch wzroku, barku, potem stopy. Wariant bez przemieszczania. |
| Czytanie, pakowanie, rozmowa | 6 / 8 / 6 | Pętla środkowa dla długich kart, pojedynczy akcent zatwierdzenia. |
| Wyjście i przerwanie | 6 / 3 | Zatrzymaj w pozycji ze śladu. Bez wizualnej nagrody za nieukończoną czynność. |

Lokomocję wybiera kierunek śladu, nigdy odwrotnie. Wydłużenie karty skaluje środek sekwencji. Na skróconej osi zachowaj początek, kontakt i koniec. Przy przewijaniu ustaw pozę z czasu docelowego. Tryb ograniczenia ruchu pokazuje zmianę pozycji i podpis. Własne animacje 40 kart opisano w reżyserii. Karty abstrakcyjne korzystają z symbolu i krótkiego wygaszenia.

## 04. Pomieszczenia kryjówki

Wnętrza łączą belki, łupek, płótno i jeden ciepły punkt pracy. Światło odbite od stołu delikatnie oświetla przedmiot. Pętle mają różne przesunięcie startu. Dekoracje można zatrzymać. Zapisany odbiór uruchamia pojedynczy gest. Ponowne otwarcie widoku nie odtwarza wszystkich zakończonych prac.

| Pomieszczenie | Ruch tła | Zmiana użytkowa i akcent |
|---|---|---|
| Stół i powrót | Łojówka 6 faz, ruch cienia do 1 px | Rozpięcie torby S02, nowe przedmioty w kolejności. |
| Magazyn | Kurz w świetle, 8 s | Przeniesienie potwierdzonej partii S22. |
| Skarbiec | Ruch odbicia na wadze, 5 s | Jedno zamknięcie S23. Kwota wynika z operacji. |
| Sypialnia | Powolny ruch płótna, 7 s | Zmiana światła po rozliczeniu snu S12. |
| Gabinet informatora | Kartka pod podmuchem, 6 s | Przypięcie S03, fakt i plotka mają inne symbole. |
| Warsztat | Żar w palenisku, 4 s | Naprawa S01, odbiór S22. Bez stałego stukania. |
| Laboratorium | Pęcherzyk i para, 5 s | Odbiór porcji S08. Wynik jakości po zatwierdzeniu. |
| Ogród | Woda na szybie, 8 s | Zbiór S12, wpis S05. Pora dnia nie zwiększa plonu. |
| Biblioteka | Cień na grzbietach, 9 s | Przewrócenie strony S05, notatka S19. |
| Sala treningowa | Kołysanie sznura, 6 s | Start S01, zakończenie S27. Wznowienie bez dodatkowego sygnału XP. |
| Garderoba | Ruch dolnej krawędzi stroju, 7 s | Przymiarka S12, zatwierdzenie S03. |
| Pracownia mechanika | Obrót koła o ząb, 3 s | Zamknięcie obudowy S15, próba dzięcioła S24. |
| Sala Legend | Ruch światła na gablocie, 10 s | Pierwsze osadzenie pamiątki S27. Kolejny odczyt cichy. |

## 05. Rozbudowa i dzielnice

Trzy warianty ekspozycji ilustrują postęp materiałów. Produkcyjne stopnie I–V pomieszczeń dodają po kolei stabilną podstawę, uporządkowanie, stanowisko specjalistyczne, wzmocnienie i sygnaturę mistrza. W kryjówce przeciekający dach, miska i połatany siennik z lokalnego wzorca mroczne/36-kryjowka ustępują suchej izbie i regałom, potem pojawiają się gobelin i pamiątka. Punkt stołu, przejścia i kamera stałe. Zachowuj umieszczone dekoracje przy zmianie wersji kotwic. Niedopasowane wracają do schowka.

Dom cechu na planszy pokazuje drogę od straganu przez dom z łukiem po budynek z chorągwiami. Dla miasta osobno zachowaj progi dzielnicy 3/6/10 z [projektu systemów](https://github.com/shivetay/ll/pull/88). Nie zamieniaj ich na poziom pokoju. Dla biedoty zmiana ław i szyldu, handlu zadaszenia i tkanin, rzemiosła dymu i okuć, szlachty szyb i galerii, podziemi lamp i pieczęci. Przy obniżeniu progu zachowaj zdobyte pamiątki. Zmiana pojawia się po rozliczeniu, bez przesuwania punktów dotyku lub przebudowy aktywnej mapy.

## 06. Światło, noc i pogoda

| Godziny świata | Obraz | Tło |
|---|---|---|
| 05–07 | Blady bursztyn przy horyzoncie, gasnące lampy | Daleki plac, pojedynczy dzwon tylko przy wejściu w fazę. |
| 07–18 | Chłodny błękit, krótki cień w bramie | Warsztaty za murem i oszczędne kroki. |
| 18–21 | Rdza na dachach, światło w oknach | Zamykane okiennice i cichnący gwar. |
| 21–05 | Granatowy łupek, światło przy drzwiach | Wiatr, krople i pojedynczy skrzyp drewna. |

Granice oświetlenia są niezależne od godzin otwarcia. Odczytaj pogodę z kalendarza. Przejaśnienia odsłaniają dachy, deszcz biegnie ukośnie i tworzy odbicia, mgła przesuwa dwa pasma pod znacznikami, chłód zostawia szron. Śnieg to zimowa forma chłodu. Wiosną zacieki, latem suche płótna, jesienią mokre liście, zimą szron na otworach. W środku deszcz widać tylko za oknami. Zmiana oprawy nie zmienia widoczności w symulacji. Zakryte pola pozostają zakryte. W trybie oszczędnym użyj stałej maski i wyłącz cząstki.

## 07. Typografia i komponenty

Makieta korzysta z lokalnego kroju szeryfowego dla tytułu i systemowego bezszeryfowego dla treści. Do wydania wybierz licencjonowany krój z kompletnym łacińskim zestawem rozszerzonym, cyframi tabelarycznymi i czytelnym rozróżnieniem 0/O, 1/I/l. Nie dołączamy plików fontów. Sprawdź „Pójdźże, kiń tę chmurność w głąb flaszy”, „Łaźnia”, „Święto plonów”, „Restore previous save” i „Remaining time 01:08:09”.

| Element przy 1280 × 720 | Skala bazowa | Zachowanie |
|---|---|---|
| Tytuł / podtytuł | 30/22 px | Maksymalnie dwa wiersze. Skracaj opis pomocniczy przed nazwą celu. |
| Tekst / wartość | 16/18 px | Interlinia 1,4, cyfry wyrównane do prawej. |
| Podpis pomocniczy | 14 px | Nie umieszczaj tu jedynego ostrzeżenia. |
| Przycisk | Minimum 48 dp, przerwa 8 dp | Uprawnienie, fokus, wciśnięcie, praca, wynik. W trakcie zapisu zablokuj ponowienie. |
| Karta | Ikona 32 px i nazwa, czas, koszt, test | Długi opis rozwijany. Wybór zaznacz dodatkową krawędzią i etykietą. |
| Dialog | Obiekt, skutek, termin, decyzja | Bezpieczny fokus na „Wróć”. Po zamknięciu wróć do pola źródłowego. |
| Pasek postępu | Wypełnienie, liczba, cel | W trakcie skoku tylko pozostały czas. Ukryj zmiany salda i kolory wyniku. |

[Planer](Lockpick-Lords-planer.md) zachowuje podział 64/392/128/136 px na nagłówek, mapę, oś i talię. Plansza 07 katalogu jest studium znaków i trasy. W grze mapa, ruch oraz powtórka mają wspólną transformację. Panel wiedzy odróżnia niepewność od konfliktu. Linia ciągła oznacza wykonanie, przerywana plan, rozgałęzienie alternatywę. Przy przybliżaniu zmieniaj położenie kotwicy, zachowaj czytelną wielkość numerów.

## 08. Efekty, napisy i odczucia dotykowe

Dwa niezależne suwaki muzyki i efektów oraz globalne wyciszenie. W grze wydziel podrzędne grupy interfejsu, czynności, otoczenia i sygnałów. Zmiana głośności działa bez restartu i nie wpływa na parametr hałasu symulacji. Napisy i wibracje mają własne przełączniki. W przykładzie eksport WAV to mono PCM 16 bitów przy 24 kHz. Wydanie wymaga finalnego miksu, odsłuchu na urządzeniach i sprawdzenia pętli po konwersji do formatu gry.

| ID | Sygnał | Długość | Zastosowanie |
|---|---|---:|---|
| S01 | Wybór • drewno | 140 ms | Wybór pola, bez dźwięku przy samym przewijaniu |
| S02 | Powrót • skóra | 240 ms | Zamknięcie panelu lub przesunięcie sakwy |
| S03 | Potwierdzenie • wosk | 340 ms | Dopiero po zapisanej decyzji |
| S04 | Odmowa • zasuwka | 260 ms | Zablokowany zamiar, pokaż powód |
| S05 | Przewrócenie strony | 490 ms | List, kronika lub potwierdzony wpis |
| S06 | Grafit na mapie | 420 ms | Zmiana trasy |
| S07 | Monety na ladzie | 550 ms | Zaksięgowana transakcja, jeden akcent na koszyk |
| S08 | Szkło na desce | 690 ms | Porcja w magazynie |
| S09 | Krok na łupku | 310 ms | Posadzka, wyłącznie w odtwarzaniu |
| S10 | Krok na deskach | 380 ms | Pomost lub deski |
| S11 | Krok w błocie | 380 ms | Dziedziniec po deszczu |
| S12 | Szelest tkaniny | 500 ms | Płaszcz lub zasłona |
| S13 | Krople deszczu | 1600 ms | Pogoda, nie używaj jako pętli bez obróbki |
| S14 | Dzwon dzielnicy | 2400 ms | Zmiana pory lub punkt orientacyjny |
| S15 | Obrót klucza | 400 ms | Rygiel i techniczne potwierdzenie |
| S16 | Naprężenie liny | 660 ms | Lina i praca materiału |
| S17 | Żar paleniska | 850 ms | Kuźnia i palenisko |
| S18 | Szuflada | 530 ms | Otwarcie schowka |
| S19 | Stalówka | 420 ms | Notatka, odpis lub podpis |
| S20 | Wahadło | 200 ms | Położenie kursora, nie tykaj w czasie licznika |
| S21 | Trzask pergaminu | 290 ms | Rozwinięcie mapy |
| S22 | Paczka na ladzie | 450 ms | Dostawa lub przesunięcie paczki |
| S23 | Zamknięcie skrzyni | 650 ms | Zabezpieczenie pojemnika |
| S24 | Mechaniczny dzięcioł | 1040 ms | Dopiero po odkryciu źródła w samouczku |
| S25 | Przychylność | 1100 ms | Jawna przychylna odpowiedź |
| S26 | Wątpliwość | 1150 ms | Jawna odmowa w rozmowie |
| S27 | Cel osiągnięty | 1600 ms | Pierwszy odczyt osiągnięcia po rozliczeniu |
| S28 | Niepowodzenie | 1700 ms | Ujawniony wynik negatywny |
| S29 | Sygnał w powtórce | 1500 ms | Zdarzenie na śladzie, poza odliczaniem |
| S30 | Wiadomość | 900 ms | Nowa wiadomość, grupowanie po powrocie |
| S31 | Daleki pomruk | 1150 ms | Niski pomruk w scenie |
| S32 | Oddech ulicy | 2000 ms | Dalekie otoczenie, bez informacji taktycznej |

**Kolejność.** Przy naciśnięciu odwracalnego wyboru S01. Dla kosztu najpierw podgląd, potem zapis i jeden właściwy akcent. Przy błędzie S04 zamiast sukcesu. Anulowanie nie brzmi jak wypłata. Wiele pozycji w paczce uruchamia jeden sygnał. Dla ekwipunku przeznacz jeden miękki dźwięk na przeniesienie partii, bez osobnej monety dla każdej sztuki.

**Powtórka.** Odtwarzaj tylko ujawnione zdarzenia przechodzące przez kursor do przodu. Identyfikator odtworzenia, wizyty, zdarzenia i warstwy rozróżnia ponowne wejście od podwójnego sygnału. Pauza wygasza pętle, skok kursora odtwarza stan bez zaległych akcentów. Przy ×4/×8 grupuj kroki jednej postaci w oknie 300 ms. Najważniejszy jest skutek, następnie interakcja, krok i tło. Proponujemy maksymalnie osiem jednoczesnych głosów efektów na słabym urządzeniu, z pierwszeństwem dla sygnału i zatwierdzenia. Krótkie wyciszenie muzyki o 4 dB przy ważnym komunikacie, powrót w 350 ms. Wartości wymagają odsłuchu.

**Dostępność.** Napisy „[Kroki z lewej]” / “[Footsteps on the left]”, „[Dzwon w oddali]” / “[Distant bell]”, „[Skrzynia zamknięta]” / “[Chest closed]”. Kierunek tylko jeśli wynika z ujawnionego zdarzenia. Do dwóch wierszy nad osią, historia w raporcie. Przy grupowaniu zachowaj liczbę i kierunek. Opcjonalne krótkie drgnięcie dla zatwierdzenia, dwa rozdzielone dla jawnej blokady, nigdy przy samym przesuwaniu. Podczas licznika wyłącz wszelkie sygnały, napisy, wibracje i zmiany muzyki zależne od ukrytego przebiegu.

## 09. Muzyka miejsc i przejścia

Tonalność prowadzi otwarta kwinta. Powracający gest menu to D–F–E–A w dół na końcu. Struna ma słyszalny atak i szybkie gaśnięcie. Niski głos utrzymuje napięcie. Na rynku przesunięty akcent ożywia krok, pod ziemią półton rozstraja poczucie spokoju. Pozostaw miejsce na ciszę. Unikaj triumfalnych fanfar przy drobnych zyskach. Wersje demonstracyjne to oryginalna synteza z pulsującym burdonem, szarpaną struną z linią opóźniającą i krótkimi odbiciami. Docelowe barwy instrumentalne są wskazówką dla produkcji.

| ID | Miejsce i motyw | BPM | Długość | Kierunek produkcyjny |
|---|---|---:|---:|---|
| M01 | Kryjówka • Popiół pod belkami | 60 | 16 s | Lutnia blisko stołu, niska smyczkowa podstawa i szum paleniska. |
| M02 | Biedota • Rynsztok o świcie | 72 | 13.33 s | Pojedynczy bęben obręczowy, krótka fraza grana tuż nad burdonem. |
| M03 | Handel • Sól i miedź | 90 | 10.67 s | Szarpana struna, blacha odważników, nieregularne odpowiedzi. |
| M04 | Rzemiosło • Miara cechu | 80 | 12 s | Matowe drewno i puls paleniska. Nie synchronizuj z zakończeniem produkcji. |
| M05 | Szlachta • Puste loże | 64 | 15 s | Dwie przeplatające się struny, długa odpowiedź smyczka. |
| M06 | Podziemia • Zasypane przejście | 48 | 20 s | Osamotniona niska struna, półton i dalekie odbicie. |
| M07 | Planer • Linie na wosku | 60 | 16 s | Rzadkie wejścia, bez perkusji odmierzającej wynik. |
| M08 | Powtórka • Odcisk na łupku | 80 | 12 s | Równy puls i ostinato, bez uprzedzania zwrotów zdarzeń. |
| M09 | Sanktuarium • Dziewiąty głos | 50 | 19.2 s | Długi rezonans kamienia i spokojny głos bez słów. |
| M10 | Menu • Mgła nad bramą | 60 | 16 s | Pierwsza prezentacja motywu miasta, wygaszenie do kryjówki. |

Każdy szkic zawiera 16 uderzeń. Do pełnych utworów zaprojektuj 3–4 warianty po 16 taktów, dłuższe przerwy i osobny podkład otoczenia. Przy pozostaniu w tej samej dzielnicy zachowaj pozycję muzyki. Wejście do budynku ścisza ulicę w 400 ms. Zmiana dzielnicy uruchamia przejście przy najbliższym takcie z nakładką 1,5 s. Przy częstym otwieraniu menu zachowaj jedną sesję dźwięku. Po przejściu w tło zatrzymaj odtwarzanie. Wznów z uwzględnieniem wyciszenia i ustawień, bez odtwarzania zaległych akcentów. Poza grą katalog pozwala niezależnie porównywać pojedynczą pętlę i efekt.

## 10. Telefony, produkcja i odbiór

- Przy 16:9 zachowaj czytelny obszar 1280 × 720. Przy 21:9 rozszerz tło i panel, pozostaw środek mapy. Przy wycięciu przenieś przyciski do bezpiecznego prostokąta. Przy 125% i 150% pozwól rosnąć karcie i przewijać zawartość. Zastąp trzecią kolumnę wysuwanym panelem. Wszystkie kroki mają odpowiednik na liście z akcjami przeniesienia.
- Warstwa grafiki używa najbliższego sąsiada. W katalogu scena ma 432 × 216, tekst otaczający ją pozostaje oddzielny. W grze utrzymuj całkowite pozycje kamery w przestrzeni rysunku, stabilne marginesy atlasu i test szwów przy przewijaniu. Paczki do 2048 × 2048, osobno dzielnice, postacie i interfejs. Nie ładuj całej biblioteki portretów dla jednego dialogu.
- Opcja niska wyłącza pył, rozbudowane odbicia i ruch dekoracyjny. Nie usuwa znaków, tras, tekstu, stanów ani obiektów interaktywnych. Cele LL-067 to stabilne 30 FPS na słabym urządzeniu, 60 FPS na średnim i instalacja bazowa poniżej 150 MB. Budżet jest do pomiaru na sprzęcie.
- Przy imporcie do Godota oddziel pliki źródłowe od artefaktów eksportu. PNG, WAV i OGG produkcyjne w game/assets podlegają LFS. Wersje referencyjne w docs/solo są częścią dokumentacji. Rysunki, muzyka i efekty powstały proceduralnie na potrzeby projektu. Glify kart pochodzą z istniejącego katalogu repozytorium. Bez dołączonych cudzych sampli, fontów i nagrań głosu.
- Wariant testowy HTML z końcówką `?qa` sprawdza zakładki, podpisy, unikalność glifów i arkuszy, wymiary, wyciszenie, uruchomienie źródeł i zatrzymanie. Próba nie mierzy jakości głośnika ani poprawności czasu w silniku. Ręcznie sprawdź w pętli dwie granice każdego utworu, głośnik telefonu, słuchawki, monofonię, ekran bez koloru i brak dźwięku.

| Próba integracyjna | Warunek odbioru |
|---|---|
| Pierwszy powrót z piwnicy | Ciepły stół, wolne przejście, S24 wyłącznie przy odkryciu, bez dźwięku następnego obowiązkowego zadania. |
| Planer i raport | Ten sam punkt kontrolny na obu mapach. Zmiana powiększenia zachowuje zaznaczenie i numer. |
| Dwa skrajnie różne wyniki z tym samym czasem prezentacji | Podczas licznika identyczny obraz, muzyka, napisy i wibracje aż do ujawnienia. |
| Powtórka, skok i zmiana tempa | Bez serii zaległych efektów. Podpisy widoczne po wyciszeniu. Ślad bez zmian. |
| Budowa, pogoda, dzień 28/29 | Dekoracja zachowana, wejście dostępne, żadnego dodatkowego kroku produkcji od animacji. |
| Utrata fokusu i powrót | Bez drugiej pętli, bez ponowienia zakupu, zachowane ustawienia. |
| PL/EN na 150% | Wszystkie decyzje i przyczyny blokad dostępne jedną ręką, bez wymagania szybkiej reakcji. |

**Stan dostawy.** Katalog i arkusze są materiałami referencyjnymi. Trzy etapy wnętrza i budynku, ruch boczny, modularne portrety oraz czterotaktowe pętle demonstrują język oprawy. Docelowe kafle wszystkich lokacji, indywidualne rysunki postaci, pełne sekwencje ruchu, nagrania, licencjonowany font, integracja Godota, miks końcowy i testy urządzeń pozostają do wykonania.
