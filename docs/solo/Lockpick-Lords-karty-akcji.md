## Biblioteka kart akcji • solo offline • v1

**Zakres.** Po samouczku gracz układa wizytę w kryjówce i zatwierdza ją raz. Wykonanie jest automatyczne. Brak ręcznych reakcji, minigier, kampanii i PvP. Karty są czasownikami dostępnymi w danym miejscu. Gracz nie losuje ręki ani nie kupuje kart. Zna czynność, jeżeli zna jej kontekst. Umiejętności, ekwipunek, wiedza i pora decydują o wykonalności.

LL-011 zaczyna od pięciu poleceń — ruch, czekanie, użycie punktu, podjęcie celu i wyjście. Wejście i data są parametrami. LL-017 obejmuje A01–A14 z §2.4.1. LL-039 dodaje A15–A26. A27–A40 to zapisane warianty interakcji i rozmów, w tym przykład K4. ID kart A i obiektów I mają niezależną numerację. Pełny atlas służy projektantom. W grze katalog ogranicza wiedza postaci.

**Status liczb.** Czasy i sygnały z §10.2, kalendarz LL-007 oraz przykład LL-011 pozostają punktem odniesienia. Nowe bazy testów, koszty trwałości, czasy uzupełniające, wartości relacji, przypisania dawnych talentów i animacje są propozycją do kalibracji w LL-068. Nie zmieniamy progów rozwoju profilu. Stosuj szczegółowy profil wariantu przed domyślną wartością karty. Brak wymaganego profilu blokuje publikację wariantu.

### Wygląd i obsługa

Ekran poziomy 1280 × 720. Pod mapą i osią czasu dolna talia wysokości 136 px mieści trzy karty 240 × 112 px oraz sterowanie. Przewijanie ma przyciski zastępcze. Cele dotyku co najmniej 48 dp, przerwy 8 dp. Gdy brakuje miejsca, zmniejsz liczbę widocznych kart. Zachowaj czytelność i skalę tekstu systemowego.

- Awers ma piktogram 32 × 32, nazwę, czas po premiach, koszt i romb testu albo napis „Bez rzutu”. Dolna krawędź pokazuje najważniejszy warunek. Przy powtórzeniu widnieje numer próby. Numer kroku na mapie i osi jest wspólny.
- Matowa skóra #241F1A, sadza #151614, litery #E9DFC5. Wybrana karta ma mosiężne naroża #D5AE65. Wycięcia na grzbiecie odróżniają jedną, dwie i trzy grupy. Ikony rysuj bez wygładzania. Ciemne drewno i przetarcia pozostają poza tekstem.
- Dotknięcie pokazuje szczegóły. Kolejno cel i godzina, źródło z datą, wariant, warunki z odsyłaczami, koszt i saldo po kroku, czas, hałas, rozpiska testu, oba skutki, plan B oraz „Dodaj” lub „Zapisz”. Zamknięcie anuluje zmiany. Przytrzymanie przesuwa, strzałki robią to samo. Cofnięcie przywraca również rezerwacje i reguły.
- Najpierw warianty celu, potem zwykłe i awaryjne. W grupie najpierw dostępne, następnie warunkowe i zablokowane, dalej stabilne ID. Nie pokazuj nawet liczby niewidocznych opcji. ✓ gotowa, ? założenie z datą, × blokada z powodem, B odnoga, kreskowanie przerwania. Przykład blokady „Brakuje arkusza po kroku 4. Zmień zawartość torby”. Przy jedynie niepewnym źródle wymagaj przyjęcia założenia. TalkBack czyta nazwę, stan, czas, koszt, test, powód i czynność.
- Na osi umieszczaj rzeczywisty czas, przy krótkiej karcie poszerz jedynie pole dotyku. Zmiana przelicza zależności od edytowanego kroku. Po utracie warunku zachowaj krok z błędem. Nie podmieniaj automatycznie metody ani wyposażenia.

### Ruch, czas i koszty

1. A01 pozwala również czekać do godziny z datą lub do innego znanego zdarzenia. Obecność można zaliczyć od razu, przybycia nie zaliczaj wstecz. Na granicy najpierw sprawdź zdarzenie, potem limit. A02 można połączyć z A01 w jednym przedziale. Wnęka mnoży widoczność przez 0,2, cień przez 0,6. Użyj jednego stanu. Po opuszczeniu punktu efekt wygasa.
2. Odcinek ma chód 1,2, bieg 3 lub A03 0,6 kafla/s przed modyfikatorami. Czas wynika z długości i efektywnej prędkości. A12 rozwija się w listę odcinków. Nalicz je raz. A14 ma bramę 30 s, kanał 60 s lub pion 120 s z wymaganiami A09. Jeśli pion jest częścią wyjścia, zasób i czas A09 są już w A14.
3. A08 wybiera jeden wariant. Zgodny klucz 30 s, hałas 0,2, bez zużycia i rzutu. Po wymianie zamka sprawdź wersję klucza. Wariant siłowy ze zgodnym wyposażeniem 60 s, hałas 0,7, jeden punkt trwałości, ślad, bez rzutu. Precyzyjny 120–360 s według profilu, test na próbę, zużycie 1, hałas 0 przy sukcesie, 0,1 przy błędzie lub 0,3 przy zniszczeniu zamiast 0,1. A11 ma czas 60/120/180 s według klasy. A05 definiuje opóźniony status. Okno aktywacji kończy profil lub koniec wizyty. Nie doliczaj go do czasu zajęcia postaci.
4. 1 tik = 1 s gry. Symuluj w przedziale od startu włącznie do końca wyłącznie. Rozmowa może skończyć się dokładnie o zamknięciu okna. Wyjście musi zakończyć się wcześniej niż zamknięcie lokacji. A32–A36 w rozpoznaniu korzystają z bloku 720 minut i +6 F raz. Wizyta kosztuje 1440 minut raz. Czasy kart mieszczą się we właściwym bloku. Edycja, próba i powtórka kosztują 0.
5. Sprawdź najpierw wymagania i rezerwacje na konkretnym przebiegu, w tym cztery bazowe sloty torby, masę i osobną sakiewkę. Dwie wykluczające się gałęzie mogą użyć tego samego zasobu. Powtórzenie po porażce musi mieć pozostałe zasoby. Wyświetl koszt podstawowy i maksymalny możliwy na pojedynczej ścieżce.
6. Przy starcie ponów sprawdzenie świata. Blokada przed startem kosztuje 0, nie wykonuje rzutu. Pobrane materiały, kwotę oferty, okazję i trwałość rozlicz przy starcie raz. Transfer rzeczy, status i dowód etapu zatwierdź dopiero przy skutecznym końcu. Przerwanie zachowuje upływ czasu i już pobrane koszty. Nie twórz części łupu. Gdy warunek już spełniony (np. A10), pomiń bez kosztu. Hałas w tabeli jest sygnałem świata, niezależnym od głośności UI. Zero kosztu zasobów nadal zajmuje czas.
7. Każdy punkt podaje swój typ interakcji. A22 i A39 rozróżnia etap umowy. A13 i A38 nie mogą pobrać jednego egzemplarza dwa razy. A27–A31 wymagają jawnego przypisania w scenariuszu, nie każdego I33 wyposażamy w spis. Pozostałe interakcje LL-055 korzystają z polecenia „Użyj punktu” według profilu lub rozmowy. Walidator wymaga pełnego przypisania przed publikacją.

### Testy i dziewięć ścieżek

Warunek dostępu sprawdzaj przed szansą. „Bez rzutu” oznacza brak losowania. Wciąż można się spóźnić, stracić dostęp lub nie spotkać NPC. Dla kart warunkowych tylko opisany wariant losuje. Ścieżka przy karcie bez rzutu wskazuje powiązanie lub premię. Wymaganą rangę podaje pole warunków.

**Propozycja obliczeń.** Szansa w procentach = baza + premia profilu + sprzęt + sytuacja − trudność celu − kara F, ograniczona do 5–95%. Składniki w punktach procentowych sumuj bez pośredniego zaokrąglania. Przechowuj setne punktu. Sukces gdy los z 0–9999 jest mniejszy od szansy w setnych. Pokazuj każdy składnik z nazwą źródła. Nie dodawaj automatycznej premii za samą rangę. Nieznaną trudność pokazuj jako przedział z dostępnych założeń albo „Brak danych”. Nigdy nie odczytuj ukrytego stanu do podglądu.

Dla fizycznych kart przedziały F 0–49 / 50–74 / 75–89 / 90–100 dają kary 0 / 3 / 6 / 10 pp i wydłużenie 0 / 5 / 10 / 15%. Mnożniki czasu stosuj raz, zaokrąglij w górę po wszystkich zmianach. F=100 dopuszcza próbę. Zamroź parametry na starcie każdej próby. Czekanie i rozmowy nie zwiększają aktywnych minut. Flaga fizyczności określa karę, aktywność do bilansu wizyty wynika z LL-007.

| Ścieżka | Zastosowanie i ograniczenie |
|---|---|
| Ukrywanie | I zmniejsza sygnał ruchu o 15%, II widoczność w cieniu o 20%. Nie dopisuj tego jako pp do A03. |
| Przebiegłość | II A25, III A19, V własna replika A23. Przy H≥50 rozpoznanie stroju ×1,25. Naruszenie obowiązkowego warunku przy lokalnej czujności ≥75 blokuje użyty strój tutaj na 4320 minut. |
| Siła | I udźwig +20%, III A24, IV ciężki wariant A09 w granicy udźwigu, V połowa obu kar F. |
| Mechanizmy i pułapki | II czas A11 ×0,8, III odblokowuje specjalistyczny wariant A11. VI raz na wizytę powtórka bez kosztu narzędzia, nadal zajmuje czas. Zapewnij obejście bez tej specjalizacji. |
| Alchemia | II wydłuża działanie A20 o 25%, V dwa różne efekty jednocześnie. Oddech smoka znosi kary F dla akcji zaczętych podczas efektu, nie usuwa F. |
| Inteligencja | A27–A28 i praca z wiedzą. Proponowana migracja reguł B na III +1 i VI +2 względem bazowej jednej, maks. 4. Zachowaj stary układ Sprytu I/III/V tylko dla profili historycznych do migracji. |
| Charyzma | A06 przejmuje dawny test Sprytu, I rabat 10% dla kwalifikowanej oferty, III A26, VI dodatkowa próba społeczna raz na wizytę przy otwartym oknie. |
| Ślusarstwo | A08 precyzyjna I +5 pp, II modyfikacja zużycia według profilu, III dodatkowa próba w limicie, V czas ×0,7, VI prosty wariant bez rzutu. |
| Zręczność | I A15, A18 przy NPC. A09 i A14 testują ciężki wariant. A11 przechodzi z dawnego testu Zręczności do Mechanizmów. Nie sumuj obu szkół. |

### Animacja, wykonanie i zapis

Karta wchodzi przez 120 ms, zaznaczenie podnosi ją o 4 px w 100 ms. Na osi początek ma dwie klatki przygotowania, praca cztery klatki zapętlone 8 kl./s, wynik dwie klatki i pieczęć przez 240 ms. Przy sukcesie domknij znak, przy błędzie przerwij gest, przy przerwaniu pozostaw przerwany obrys. Skrócona animacja przy szybkim odtwarzaniu pomija pętlę. Ograniczony ruch zostawia statyczną ikonę i podpis. Bez błysków. Dźwięk akcentu wywołuje zdarzenie raz, nie każda klatka. Wyciszenie nie zmienia symulacji. Atlas prezentuje uproszczone znaki 8 × 8, opis ruchu i dźwięku. Docelowe klatki świata są zadaniem LL-014.

Szkic → sprawdzenie → rezerwacja → wykonywanie → sukces, niepowodzenie, przerwanie lub pominięcie. Każda instancja ma wersję katalogu, ID kroku, typ karty, wariant, cel, początek, zależności, warunek, limit, regułę B i numer próby. Oddziel stan definicji od stanu wykonania. Dziennik przechowuje identyfikator wizyty, kroku i próby, czas, pobrania, składniki testu, wynik i zmiany świata. Ten sam klucz nie może drugi raz pobrać kosztu ani nadać efektu. Wznowienie korzysta z zapisanego wyniku. Nieznaną wersję kroku oznacz do poprawy. Powtórka odczytuje dziennik.

Odwrót 20 minut przed końcem okna lokacji ma pierwszeństwo, dalej pierwsza zgodna reguła B, odruch postawy i zachowanie domyślne. Zakaz cykli. Domyślnie jedna próba, maksymalnie trzy łącznie dla akcji powtarzalnej, z uwzględnieniem talentów i okna. Osobny numer i los dla każdej próby. Użyj stabilnych strumieni dla wizyty, kroku, celu i próby. Porównanie planów na wspólnych próbkach wiedzy. Właściwa wizyta ma własne ziarno. Nie przenoś faktów z próby na sucho.

### Przypadki odbioru

- K4 „Sygnatura cechu”. Wejście 12.35, dojście do 12.47, A28 z bazą 55 i premią +10 daje 65%. Po sukcesie 12.55 A01 czeka na obecność do 13.00, A30 do 13.15, dojście 5 min, A31 do 13.32, powrót z A14 do 13.44. Zużyty jeden arkusz.
- Po błędzie A28 ponowienie do 13.03 daje wyjście o 13.47. Zamiast ponowienia A29 prowadzi do wyjścia o 13.57. A27 dodaje 10 min i podnosi jeden test z 65 do 85%. Przy wejściu 13.20 ponowienie kończy rozmowę o 14.03, więc zaznacz konflikt. Dwie niezależne próby po 65% dają 87,75% na sam odczyt. Wynik 15/16 z LL-011 dotyczy prób całego planu.
- A15 bez innych modyfikatorów przy F=75 daje 49% i 33 s. Siła V daje 52% i 32 s. Oddech smoka na starcie daje 55% i 30 s. A31 zawsze 720 s. Dla szansy 55% los 5499 przechodzi, 5500 zawodzi.
- Dla każdej karty przetestuj brak wymagania, poprawny start, koszt, czas, sygnał, wynik pozytywny i negatywny lub przerwanie, odczyt zapisu i brak podwójnego efektu. Porównaj dwa światy różniące się ukrytą informacją. Talia i prognoza muszą być jednakowe. Sprawdź dotyk, czytnik, wyłączony ruch i brak dźwięku.

### Podstawowe

#### A01 · Poczekaj na zmianę warty

- **Znak i ruch** — klepsydra. Piasek opada, górna komora gaśnie. Tykanie urywa się na granicy.
- **Warunki** — Zdarzenie na znanej osi i ustawiony limit
- **Koszt** — 0 · **Czas** — Do zdarzenia, max. limit · **Hałas** — 0
- **Test** — bez rzutu · bez kary F
- **Sukces** — Warunek spełniony od razu lub w limicie. Przejdź do kolejnej karty.
- **Brak efektu lub wyjątek** — Upłynął limit. Uruchom regułę czasu.

#### A02 · Przeczekaj w ukryciu

- **Znak i ruch** — zasłona. Fałdy zasłony schodzą się i rozchylają. Szelest płótna.
- **Warunki** — Potwierdzony punkt I39 albo znacznik cienia, wybór czasu
- **Koszt** — 0 · **Czas** — Wybrany czas · **Hałas** — 0,05 na wejściu
- **Test** — bez rzutu · Ukrywanie · bez kary F
- **Sukces** — Ustaw czasowy stan ukrycia z profilu miejsca, zdejmij po zakończeniu.
- **Brak efektu lub wyjątek** — Punkt nie jest dostępny. Nie ustawiaj efektu.

#### A03 · Przemknij się

- **Znak i ruch** — ślad buta. Ślady pojawiają się kolejno. Ciche kroki zależne od nawierzchni.
- **Warunki** — Połączone punkty i dostępny tryb ruchu
- **Koszt** — 0 · **Czas** — Droga / 0,6 kafla na s · **Hałas** — Podłoże, kamień 0,05
- **Test** — Ukrywanie 65% (konflikt, poza tym bez rzutu) · fizyczna
- **Sukces** — Przejdź odcinek. Test tylko w oznaczonym konflikcie.
- **Brak efektu lub wyjątek** — Zapisz wynik testu i reakcję świata, bez automatycznego końca wizyty.

#### A04 · Odwróć uwagę

- **Znak i ruch** — kręgi. Dwa pierścienie rozchodzą się wokół znacznika. Krótki stuk.
- **Warunki** — Dozwolony punkt efektu i wabik w torbie
- **Koszt** — 1 wabik · **Czas** — 6 s · **Hałas** — 0,60
- **Test** — bez rzutu · Mechanizmy i pułapki · fizyczna
- **Sukces** — Dodaj jedno zdarzenie świata. Reakcja NPC wynika z symulacji.
- **Brak efektu lub wyjątek** — Brak reakcji nie przywraca wydanego przedmiotu.

#### A05 · Uśpij strażnika

- **Znak i ruch** — księżyc. Półksiężyc powoli przygasa. Miękki akord, bez przedstawiania metody.
- **Warunki** — Gra udostępnia punkt interakcji i fantastyczny efekt Snu
- **Koszt** — 1 ładunek Snu · **Czas** — 30 s · **Hałas** — 0,05
- **Test** — bez rzutu · Alchemia · bez kary F
- **Sukces** — Po zdarzeniu aktywacji uruchom status Sen na 30 min gry. Karta i efekt mają osobne czasy.
- **Brak efektu lub wyjątek** — Jeśli brak aktywacji w oknie, zakończ oczekiwanie bez efektu. Nie zwracaj wydanego ładunku.

#### A06 · Przekup

- **Znak i ruch** — monety. Monety przesuwają się po ladzie. Na końcu brzęk albo głuchy stuk.
- **Warunki** — Rozmówca z dostępną opcją i potwierdzona kwota
- **Koszt** — Oferta NPC z sakiewki · **Czas** — 60 s · **Hałas** — 0
- **Test** — Charyzma 50% · bez kary F
- **Sukces** — Zapisz zgodę do końca wskazanego bloku NPC. Nie zmieniaj trwale zaufania.
- **Brak efektu lub wyjątek** — Odmowa, kwota wydana, reakcja rozmówcy zgodnie z profilem.

#### A07 · Ogłusz

- **Znak i ruch** — gwiazdy. Nad znacznikiem wirują gwiazdy. Stłumiony dźwięk, bez animacji ciosu.
- **Warunki** — Gra udostępnia kontekst statusu przy wskazanym aktorze
- **Koszt** — 0 · **Czas** — 12 s · **Hałas** — 0,15
- **Test** — Zręczność 50% · fizyczna
- **Sukces** — Zapisz czasowe wyłączenie aktora według profilu, konsekwencję dla oceny i ślad w raporcie.
- **Brak efektu lub wyjątek** — Brak statusu, odnotuj nieudany test i reakcję NPC.

#### A08 · Otwórz drzwi

- **Znak i ruch** — klucz. Rygiel ikony przesuwa się o jeden piksel, znacznik rozchyla się. Metaliczny klik.
- **Warunki** — Znane przejście i zgodna metoda wybrana w parametrach
- **Koszt** — 1 użycie narzędzia lub zgodny klucz · **Czas** — Metoda 30 / 60 / 120–360 s · **Hałas** — Zależny od metody
- **Test** — Ślusarstwo 60% (metoda precyzyjna, poza tym bez rzutu) · fizyczna
- **Sukces** — Zmień stan przejścia i przelicz dostępność dalszych kroków. Test dotyczy wariantu precyzyjnego.
- **Brak efektu lub wyjątek** — Pozostaw stan zamknięty. Pokaż zużycie i liczbę pozostałych prób.

#### A09 · Wespnij się

- **Znak i ruch** — lina. Sylwetka przesuwa się pionowo. Skrzypienie włókien.
- **Warunki** — Połączenie pionowe, sprawna lina i dopuszczalny ciężar
- **Koszt** — 1 pkt trwałości liny · **Czas** — 120 s · **Hałas** — Profil przejścia
- **Test** — Zręczność 65% (ciężki łup, poza tym bez rzutu) · fizyczna
- **Sukces** — Zmień pozycję na drugi koniec połączenia. Przy zwykłym obciążeniu bez testu.
- **Brak efektu lub wyjątek** — Pozostań na ostatnim dozwolonym polu. Zgłoś brak przejścia lub porażkę testu.

#### A10 · Zgaś pochodnię

- **Znak i ruch** — płomień. Płomień kurczy się do iskry. Krótkie syknięcie.
- **Warunki** — Aktywne, znane źródło światła I40
- **Koszt** — 0 · **Czas** — 12 s · **Hałas** — 0,05
- **Test** — bez rzutu · fizyczna
- **Sukces** — Od końca karty zmień stan źródła i oświetlenie w symulacji.
- **Brak efektu lub wyjątek** — Jeżeli źródło jest już wygaszone, oznacz skutek jako spełniony bez kolejnego zdarzenia.

#### A11 · Rozbrój pułapkę

- **Znak i ruch** — koło zębate. Koło ikony obraca się i staje. Krótka zapadka.
- **Warunki** — Znany interaktywny mechanizm i zgodne narzędzie
- **Koszt** — 1 użycie narzędzia · **Czas** — 60–180 s · **Hałas** — 0,05
- **Test** — Mechanizmy i pułapki 55% · fizyczna
- **Sukces** — Ustaw stan nieaktywny tylko dla przypisanej instancji.
- **Brak efektu lub wyjątek** — Zachowaj stan wynikający z profilu obiektu. Nie zaliczaj celu.

#### A12 · Obejdź

- **Znak i ruch** — rozwidlenie. Na szkicu narasta druga linia. Szmer grafitu.
- **Warunki** — Znane połączenie alternatywne bez wskazanego odcinka
- **Koszt** — 0 · **Czas** — Suma odcinków · **Hałas** — Z trasy
- **Test** — bez rzutu · fizyczna
- **Sukces** — Zastąp odcinek drogą alternatywną, dolicz realną różnicę czasu.
- **Brak efektu lub wyjątek** — Nieznana lub nieciągła trasa daje błąd albo przerwę wykonania.

#### A13 · Zabierz łup

- **Znak i ruch** — worek. Znacznik rzeczy przesuwa się do sakwy. Dźwięk materiału.
- **Warunki** — Znany egzemplarz, dozwolony transfer, miejsce i udźwig
- **Koszt** — Wolne miejsce na rzecz · **Czas** — 30 s · **Hałas** — Profil rzeczy
- **Test** — bez rzutu · Siła · fizyczna
- **Sukces** — Przenieś item_id ze świata do torby. Zaktualizuj masę i dalszy ruch od chwili odbioru.
- **Brak efektu lub wyjątek** — Pełna torba pozostawia rzecz w świecie. Nie wypłacaj jej wartości.

#### A14 · Wyjdź

- **Znak i ruch** — łuk bramy. Sylwetka znika pod łukiem. Krok cichnie, pojawia się pieczęć wyniku.
- **Warunki** — Znane wyjście, dostępna droga i prawidłowe obciążenie
- **Koszt** — Według wyjścia · **Czas** — 30 / 60 / 120 s · **Hałas** — Profil wyjścia
- **Test** — Zręczność 65% (pion i ciężki łup, poza tym bez rzutu) · fizyczna
- **Sukces** — Zakończ wizytę po przekroczeniu granicy. Test jedynie dla oznaczonego wariantu pionowego.
- **Brak efektu lub wyjątek** — Zablokowany wariant wymaga innego wyjścia. Nie rozliczaj drugi raz.

### Zaawansowane

#### A15 · Kradzież kieszonkowa

- **Znak i ruch** — sakiewka. Sznurek sakiewki drga, licznik zmienia się raz. Szmer skóry.
- **Warunki** — Zręczność I, dostępny aktor w zasięgu 1 pola, miejsce w torbie
- **Koszt** — Miejsce na zdobycz · **Czas** — 30 s · **Hałas** — 0 lub 0,8 przy krzyku
- **Test** — Zręczność 55% · fizyczna
- **Sukces** — Przenieś jedną wskazaną rzecz z ekwipunku NPC. Zapisz jej pochodzenie.
- **Brak efektu lub wyjątek** — Rzecz zostaje u właściciela. Odpowiedź NPC zależy od archetypu.

#### A16 · Zabierz klucz z haczyka

- **Znak i ruch** — haczyk. Pod haczykiem zostaje pusty obrys. Brzęk.
- **Warunki** — Znany uchwyt z przypisanym kluczem, dostęp do punktu
- **Koszt** — Miejsce na klucz · **Czas** — 30 s · **Hałas** — 0,05
- **Test** — bez rzutu · fizyczna
- **Sukces** — Przenieś egzemplarz i oznacz pusty uchwyt do czasu zwrotu.
- **Brak efektu lub wyjątek** — Pusty uchwyt daje komunikat o braku rzeczy i uruchamia plan B.

#### A17 · Odcisk w wosku

- **Znak i ruch** — pieczęć. W wosku pojawia się herb. Tępy stuk.
- **Warunki** — Dostęp do klucza z funkcją odcisku i wolne miejsce po zużyciu wosku
- **Koszt** — 1 wosk · **Czas** — 180 s lub 60 s z talentem · **Hałas** — 0,05
- **Test** — bez rzutu · Ślusarstwo · fizyczna
- **Sukces** — Dodaj wzór do zamówienia u kowala przed następną wizytą. Oryginał pozostaje na miejscu.
- **Brak efektu lub wyjątek** — Nieważny wzór nie daje zamówienia. Pokaż powód po ujawnieniu.

#### A18 · Zwróć przedmiot

- **Znak i ruch** — strzałka powrotu. Strzałka domyka łuk nad przedmiotem. Pojedynczy klik.
- **Warunki** — Właściwy egzemplarz i właściciel lub uchwyt, dla NPC wymagania A15
- **Koszt** — Oddanie egzemplarza · **Czas** — 30 s · **Hałas** — 0,05
- **Test** — Zręczność 35% (zwrot NPC, poza tym bez rzutu) · fizyczna
- **Sukces** — Przywróć przedmiot i zamknij etap zwrotu. Uchwyt bez rzutu, dla NPC baza A15 pomniejszona o 20 pp.
- **Brak efektu lub wyjątek** — Przedmiot pozostaje w torbie. Zachowaj wcześniejsze konsekwencje braku.

#### A19 · Przebierz się

- **Znak i ruch** — maska. Dwie sylwetki zamieniają miejsca. Fałdy tkaniny.
- **Warunki** — Przebiegłość III i dostępny lokalnie strój
- **Koszt** — Zajęty slot stroju · **Czas** — 60 s · **Hałas** — 0
- **Test** — bez rzutu · Przebiegłość · bez kary F
- **Sukces** — Zmień aktywną tożsamość od końca karty. Obowiązuje do zmiany lub utraty ważności.
- **Brak efektu lub wyjątek** — Zablokowany strój pozostawia poprzedni wygląd. Pokaż termin odblokowania, jeśli znany.

#### A20 · Użyj eliksiru

- **Znak i ruch** — fiolka. Poziom płynu opada, pojawia się pierścień czasu. Dźwięk szkła.
- **Warunki** — Dawka i wolne miejsce na efekt lub dozwolone odświeżenie
- **Koszt** — 1 dawka · **Czas** — 6 s · **Hałas** — 0,05
- **Test** — bez rzutu · Alchemia · bez kary F
- **Sukces** — Uruchom efekt na czas z definicji od końca kroku. Pokaż na osi dokładny koniec.
- **Brak efektu lub wyjątek** — Konflikt efektów blokuje zużycie przed startem. Przerwanie po wydaniu dawki nie daje premii.

#### A21 · Odwróć uwagę psa

- **Znak i ruch** — łapa. Ślad łapy przesuwa się na bok. Cichy pomruk.
- **Warunki** — Znany pies i aktywna interakcja z przynętą
- **Koszt** — 1 porcja · **Czas** — 6 s · **Hałas** — 0
- **Test** — bez rzutu · fizyczna
- **Sukces** — Nadaj aktorowi stan Rozproszenie na 600 s. Odnowienie zastępuje czas końca.
- **Brak efektu lub wyjątek** — Nieobecny aktor nie otrzymuje stanu. Pokaż niewykonany krok.

#### A22 · Podrzuć dowód

- **Znak i ruch** — koperta. Koperta zsuwa się pod znacznik zadania. Szelest.
- **Warunki** — Etap plant, oznaczona tacka I38 i przedmiot umowy
- **Koszt** — Przekazanie dowodu · **Czas** — 30 s · **Hałas** — 0,05
- **Test** — bez rzutu · fizyczna
- **Sukces** — Zapisz łącznie zmianę właściciela i dowód ukończenia etapu.
- **Brak efektu lub wyjątek** — Odmowa punktu nie przenosi przedmiotu ani nie zamyka celu.

#### A23 · Podmień miniaturę

- **Znak i ruch** — dwa odlewy. Dwie figury mijają się na suknie. Podwójny stuk.
- **Warunki** — I37 i zgodna replika z umowy lub własna z Przebiegłości V, udźwig po zamianie
- **Koszt** — Replika w zamian za oryginał · **Czas** — 60 s · **Hałas** — 0,05
- **Test** — bez rzutu · Przebiegłość · fizyczna
- **Sukces** — Zamień dwa różne ID i potwierdź etap w jednej transakcji.
- **Brak efektu lub wyjątek** — Niezgodność cofa całą wymianę. Brak częściowego zaliczenia.

#### A24 · Przesuń obiekt

- **Znak i ruch** — skrzynia. Skrzynia przesuwa się o jedno pole. Szuranie drewna.
- **Warunki** — Siła III, ruchomy element z zatwierdzonym polem końcowym
- **Koszt** — 0 · **Czas** — 90 s · **Hałas** — 0,40
- **Test** — bez rzutu · Siła · fizyczna
- **Sukces** — Ustaw drugi stan obiektu i odśwież połączenia mapy zgodnie z prefabem.
- **Brak efektu lub wyjątek** — Zajęte pole blokuje ruch. Nie zmieniaj stałej geometrii.

#### A25 · Podaj wymówkę

- **Znak i ruch** — dymek z kropką. W dymku pojawia się znak, potem znika. Krótki pomruk.
- **Warunki** — Przebiegłość II, aktywna kwestia w dialogu z opcją wymówki
- **Koszt** — 1 okazja w rozmowie · **Czas** — 30 s · **Hałas** — 0
- **Test** — Przebiegłość 50% · bez kary F
- **Sukces** — Otwórz węzeł zgody na bieżącą rozmowę. Zakończ oczekującą reakcję.
- **Brak efektu lub wyjątek** — Otwórz węzeł odmowy, zaufanie −2 raz w rozmowie.

#### A26 · Przekonaj rozmówcę

- **Znak i ruch** — dwie kwestie. Dwa dymki nachodzą na siebie. Akord zgody lub odmowy.
- **Warunki** — Charyzma III, właściwy rozmówca i dostępny argument
- **Koszt** — 1 użycie argumentu · **Czas** — 120 s · **Hałas** — 0
- **Test** — Charyzma 55% · bez kary F
- **Sukces** — Ustaw zgodę dla wskazanego celu i +2 zaufania raz na cel.
- **Brak efektu lub wyjątek** — Odmowa bez zgody, −1 zaufania raz na cel. Udostępnij drogę zastępczą.

### Kontekstowe

#### A27 · Porównaj wzór

- **Znak i ruch** — próbnik. Dwie połówki znaku składają się. Przesunięcie kartki.
- **Warunki** — Wzór z holu S02 i dostępne porównanie I30
- **Koszt** — 0 · **Czas** — 10 min · **Hałas** — 0
- **Test** — bez rzutu · Inteligencja · bez kary F
- **Sukces** — Zapisz +20 pp do następnego testu A28 dla tej teczki. Zużyj przy rzucie, bez kumulacji.
- **Brak efektu lub wyjątek** — Niezgodny wzór nie daje premii. Podstawowy odczyt pozostaje dostępny.

#### A28 · Odczytaj indeks

- **Znak i ruch** — otwarta księga. Palec przesuwa się po wierszach. Szelest strony.
- **Warunki** — Archiwum T01 i dostępny katalog I33
- **Koszt** — 0 · **Czas** — 8 min · **Hałas** — 0
- **Test** — Inteligencja 55% · bez kary F
- **Sukces** — Dodaj właściwą sygnaturę do wiedzy. Odblokuj pytanie A30.
- **Brak efektu lub wyjątek** — Brak sygnatury. Plan B może ponowić próbę lub wybrać A29.

#### A29 · Sprawdź spis pomocniczy

- **Znak i ruch** — zwój. Zwój rozwija się w trzech krokach. Chrobot papieru.
- **Warunki** — Potwierdzony drugi spis przy I33 i brak sygnatury
- **Koszt** — 0 · **Czas** — 18 min · **Hałas** — 0
- **Test** — bez rzutu · bez kary F
- **Sukces** — Nadaj ten sam fakt co A28. Nie przyznawaj drugiego etapu.
- **Brak efektu lub wyjątek** — Zamknięcie archiwum przerywa odczyt. Brak faktu.

#### A30 · Zapytaj archiwistkę

- **Znak i ruch** — pióro. Pióro kreśli znak zgody. Cichy głos.
- **Warunki** — N20, sygnatura i pełne 15 minut w oknie 13.00–14.00
- **Koszt** — 0 · **Czas** — 15 min · **Hałas** — 0
- **Test** — bez rzutu · Charyzma · bez kary F
- **Sukces** — Uzyskaj zgodę na odpis w izbie B07. Zapisz identyfikator rozmowy.
- **Brak efektu lub wyjątek** — Brak pełnego okna pozostawia etap otwarty. Pokaż konflikt godzin.

#### A31 · Wykonaj odpis

- **Znak i ruch** — arkusze. Na drugim arkuszu przybywa wierszy. Skrzypienie stalówki.
- **Warunki** — I24 w B07, zgoda N20, papier i miejsce na odpis
- **Koszt** — 1 arkusz · **Czas** — 12 min · **Hałas** — 0,05
- **Test** — bez rzutu · Inteligencja · bez kary F
- **Sukces** — Zapisz odpis i dowód kontraktu. Wymagany powrót z dokumentem.
- **Brak efektu lub wyjątek** — Przerwanie po starcie zużywa arkusz. Niedokończona kopia nie zalicza celu.

#### A32 · Obserwuj zdarzenie

- **Znak i ruch** — oko. Powieka otwiera się, przesuwa się cień. Tło lokacji.
- **Warunki** — I20 z widokiem na znany temat obserwacji, wybór okresu
- **Koszt** — 0 · **Czas** — 30–180 min co 15 min · **Hałas** — 0
- **Test** — bez rzutu · Inteligencja · bez kary F
- **Sukces** — Zapisz do trzech różnych faktów o wydarzeniach, źródło, czas i ważność. Ten sam fakt licz raz.
- **Brak efektu lub wyjątek** — Bez zdarzenia zapisz zakres obserwacji. Brak wyniku nie wyklucza zdarzeń poza zakresem.

#### A33 · Wysłuchaj świadka

- **Znak i ruch** — ucho. Przy uchu rosną dwa łuki. Szept.
- **Warunki** — I22, obecność właściwego świadka i zgoda na rozmowę
- **Koszt** — 0 · **Czas** — 15 min · **Hałas** — 0
- **Test** — bez rzutu · Charyzma · bez kary F
- **Sukces** — Dodaj wypowiedź z ID źródła i datą. Wiarygodność zależy od relacji i źródła.
- **Brak efektu lub wyjątek** — Odmowa zamyka pytanie na ten blok. Alternatywą jest drugi świadek.

#### A34 · Przeczytaj plan

- **Znak i ruch** — złożona mapa. Rozwija się narożnik mapy. Trzask pergaminu.
- **Warunki** — Dostępny I14 z czytelną nazwą
- **Koszt** — 0 · **Czas** — 30 min · **Hałas** — 0
- **Test** — bez rzutu · Inteligencja · bez kary F
- **Sukces** — Potwierdź nazwę oznaczonej strefy. Zachowaj mgłę poza ujawnionym obszarem.
- **Brak efektu lub wyjątek** — Brak czytelnej nazwy pozostawia poprzedni szkic.

#### A35 · Sprawdź wykaz

- **Znak i ruch** — lista. Wskaźnik zatrzymuje się przy wierszu. Stuk paznokcia.
- **Warunki** — I09, I13 lub I27 i wybrana osoba albo stanowisko
- **Koszt** — 0 · **Czas** — 15 min · **Hałas** — 0
- **Test** — bez rzutu · Inteligencja · bez kary F
- **Sukces** — Zapisz wpis i okres obowiązywania. Obecność w wykazie nie potwierdza bieżącej pozycji.
- **Brak efektu lub wyjątek** — Brak wpisu oznacz dla tej wersji księgi. Nie usuwaj innych źródeł.

#### A36 · Rozpoznaj znak

- **Znak i ruch** — herb. Obrys herbu wypełnia się kreskami. Szmer kredy.
- **Warunki** — Widoczny I06, I21, I25 lub I29 i znany wzorzec
- **Koszt** — 0 · **Czas** — 15 min · **Hałas** — 0
- **Test** — bez rzutu · Inteligencja · bez kary F
- **Sukces** — Zapisz dopasowanie właściciela, osoby, daty albo partii do wzorca.
- **Brak efektu lub wyjątek** — Pozostaw hipotezę. Udostępnij sprawdzenie w wykazie, jeśli istnieje.

#### A37 · Zbierz podpis

- **Znak i ruch** — parafa. Kreska domyka parafę. Skrobanie pióra.
- **Warunki** — I26, dokument i zgoda konkretnej strony w jej oknie
- **Koszt** — 0 · **Czas** — 10 min · **Hałas** — 0
- **Test** — bez rzutu · Charyzma · bez kary F
- **Sukces** — Dodaj podpis tej strony do zbioru. Obie różne strony domykają ugodę raz.
- **Brak efektu lub wyjątek** — Zachowaj wcześniejsze podpisy. Nie dodawaj brakującego.

#### A38 · Odbierz pakunek

- **Znak i ruch** — paczka. Węzeł paczki podnosi się. Stuk pakunku.
- **Warunki** — I10, zlecenie wydania i udźwig
- **Koszt** — Miejsce na paczkę · **Czas** — 30 s · **Hałas** — Z pakunku
- **Test** — bez rzutu · Siła · fizyczna
- **Sukces** — Przenieś przypisane ID do torby i otwórz etap dostawy.
- **Brak efektu lub wyjątek** — Brak miejsca pozostawia pakunek w punkcie. Przyjęcie umowy pozostaje ważne.

#### A39 · Dostarcz przesyłkę

- **Znak i ruch** — tacka. Pakunek osiada na tacy. Brzęk mosiądzu.
- **Warunki** — I38, etap dostawy i zgodna paczka A38
- **Koszt** — Oddanie paczki · **Czas** — 30 s · **Hałas** — 0,05
- **Test** — bez rzutu · fizyczna
- **Sukces** — Przenieś paczkę i zapisz odbiór raz. Usuń jej ciężar od końca kroku.
- **Brak efektu lub wyjątek** — Zły adres pozostawia paczkę w torbie. Wskaż znany punkt docelowy.

#### A40 · Potwierdź wycenę

- **Znak i ruch** — waga. Szale wyrównują się. Lekki dzwonek.
- **Warunki** — I31 i dostępny zbiór lub I35 i obecny rzeczoznawca
- **Koszt** — 0 · **Czas** — 15 min · **Hałas** — 0
- **Test** — Inteligencja 55% (samodzielnie, poza tym bez rzutu) · bez kary F
- **Sukces** — Własna wycena daje przedział. Ekspert bez rzutu potwierdza wartość na chwilę rozmowy.
- **Brak efektu lub wyjątek** — Zachowaj poprzedni szacunek i datę. Nie generuj nowej ceny sprzedaży.
