## Echa skoku • konsekwencje i żyjące miasto • solo offline v1

### 1. Rola widoku

Po ujawnieniu raportu gracz może przejść do „Echa skoku” albo od razu wrócić do kryjówki. Ten sam widok jest dostępny na stole gildii i z mapy miasta. Nie wymaga drugiego listu, kampanii, rozgrywki sieciowej ani codziennego logowania. Po samouczku rozliczenie u Borysa otwiera swobodną rozgrywkę. Nie blokuj sterowania serią okien.

Raport LL-025 przechowuje przebieg konkretnej wizyty. Echa pokazują, które jej skutki nadal obowiązują i jakie decyzje są teraz dostępne. Wpis „Wtedy” pozostaje historyczny. „Teraz” odczytuje bieżącą wersję miasta. „Prognoza” jest kopią do przewidywania upływu czasu bez nowych działań i incydentów. Nie wylosuje przyszłych zdarzeń ani nie pokaże ukrytych informacji.

Podstawa to §14.5.3–4, LL-007, LL-009–012, LL-016, LL-024–025, LL-033–041 i LL-054. **Nowe propozycje do kalibracji w LL-068** obejmują układ ekranu, chwile aktualizacji przy świcie, czas pamięci bieżącej, priorytety wpisów, limity i parametry okazji. Przykładowe liczby w makiecie dotyczą konkretnych zapisów. Zachowujemy wcześniej ustalone zasady H, ceny, czas i jeden aktywny kontrakt.

### 2. Stół w kryjówce i interakcje

Telefon poziomo 1280 × 720, widoczne od razu miejsce, skutek, termin i przycisk. Pas 64 px pokazuje powrót, datę świata i źródłową wizytę. Kolejne 88 px to rozgłos przed i po, lokalna czujność, stan umowy oraz zmiana cen. Filtry zajmują 56 px. Obszar 416 px dzielimy na mapę ok. 60% i przewijany panel szczegółów. Dół 96 px zawiera dziś, najbliższe terminy i kalendarz. Przy dużym tekście osobne zakładki mapy i listy, bez zmniejszania pól dotyku.

- Widok z góry na ciężki dębowy stół, przygaszona świeca, przetarte drewno, okucia z matowego mosiądzu, plan miasta ze spękanymi murami, rzeką i mostami. Znaki tuszem oraz pieczęcie z ciemnego wosku. Pixel art z filtrem nearest. Bez błyszczących odznak i konfetti. Najjaśniejszy element to decyzja gracza.
- Mapa grupuje jawne wpisy po miejscu i dzielnicy. Dzielnica nie ma drugiego mnożnika kar. Numer na mapie odpowiada numerowi wpisu na liście w danym filtrze. Przy kilku wpisach w miejscu wyświetl liczbę i listę po dotknięciu. Nie ujawniaj liczby ukrytych wiadomości. Brak danych pokaż znakiem zapytania zamiast zera.
- Filtry „Wszystko”, „Miasto”, „Kontakty”, „Okazje”, „Przypięte”. W pełnej grze osobny przełącznik „Pokaż zakończone”. Przytrzymanie nie jest konieczne. Tapnięcie wybiera kartę, drugie otwiera źródło lub usługę. Powrót zachowuje filtr, wybrany wpis i położenie mapy.
- Karta pokazuje kto, gdzie, co się stało, skutek liczbowy, czas początku i końca, wiarygodność, źródło, działanie i powód niedostępności. Zdarzenie lokalne oznacza pieczęć, pamięć osoby portret, pogłoskę ucho, ofertę sakiewka, termin klepsydra. Kolor jest dodatkowym wyróżnieniem. „Przypnij” nie przedłuża terminu ani nie rezerwuje rzeczy.
- Góra listy pokazuje zagrożone obowiązkowe etapy, następnie wygasające dzisiaj możliwości, zmiany progów, reakcje kontaktów i pozostałe wieści. Wewnątrz kategorii decydują termin, czas ujawnienia i stałe ID. Pokaż najwyżej trzy wyróżnione wpisy, reszta pozostaje dostępna. Powtarzające się skutki jednego źródła agreguj pod nagłówkiem z rozwijanym wyliczeniem.
- Nowe wpisy oznacz pojedynczą pieczęcią przez 250 ms. W ograniczonym ruchu zastosuj statyczny znacznik. Dźwięk papieru i pieczęci raz przy ręcznym otwarciu, z możliwością wyciszenia. Tekst PL/EN, odmiana dni i monet, czytnik stanu, punktów i terminu. Cele dotyku min. 48 dp, przerwy 8 dp. Gdy nic się nie zmieniło, pokaż „Brak nowych wieści” oraz drogę do tablicy, bez sztucznego wydarzenia.

### 3. Pięć niezależnych stanów

| Stan | Zasięg | Co zachować |
|---|---|---|
| Podejrzenie i alarm | Osoba lub lokacja podczas jednej wizyty | Ostatni wynik pozostaje w raporcie. Nie przenoś aktywnego pościgu albo chwilowego podejrzenia do miasta. |
| Czujność C, 0–100 | Para kontrakt i instancja lokacji | Przenoś do następnej wizyty tej samej umowy. Po zamknięciu zachowaj w historii. Nie przenoś C na nowy niezależny kontrakt w tym samym budynku. |
| Rozgłos H, 0–100 | Profil w całym mieście | Wpływa na ceny i warunki zgodnie z LL-040. Zmiana nagłówka na mapie nie nalicza kolejnej zmiany H. |
| Zaufanie i pamięć | Konkretna trwała osoba | Zaufanie zmienia tylko rozliczona decyzja, obietnica lub reguła zadania. Każdy NPC pamięta własne źródła i zobowiązania. |
| Reputacja R i ranga | Gildia | Decyduje o dostępie do usług i ofert. Wysoka ranga nie usuwa H. Nie dodawaj nowej punktacji dzielnic. |

### 4. Aktualizacja świata

1. LL-012 kończy symulację. LL-040 wyznacza jeden wynik, stan kontraktu, transakcje i zmiany profilu. Zapisz uporządkowane zdarzenia świata z oryginalnym czasem, sygnały, ujawnienia i skutki. Wydatki oraz nagrody mają jednego właściciela. Echa odczytują rozliczone kwoty.
2. Przetwórz minuty kalendarza zgodnie z LL-007. Każdy świt o 05.00 rozlicz raz. W tej samej minucie najpierw zakończ cele, potem wygaśnięcia, reset dnia i tygodnia, następnie nowe wydarzenia. Północ zmienia datę zegarową. Rejestruj fakty w chwili zajścia, nawet gdy powrót nastąpił później. Odróżniaj czas zajścia, czas przekazania i czas pokazania.
3. Aktualizuj C z potwierdzonych zdarzeń i spokojnych dób. Wyznacz stan lokacji kolejnej wizyty. Przelicz H i dostępność na końcowych wartościach bez pośredniego odświeżania tablicy przy każdym przekroczeniu progu. Rozstrzygnij sytuację umowy, sprawdź wykonalność i zaznacz zależne obserwacje wymagające weryfikacji.
4. Rozprowadź pamięć wyłącznie po dopuszczonych spotkaniach lub usługach, utwórz jawne wiadomości, oceń kandydatów okazji. Rozdziel „Skutek skoku”, „Wieści zasłyszane” i „Kalendarz miasta”. Zbieżność aukcji z powrotem nie znaczy, że skok wywołał aukcję.
5. Utrwal zmiany z wynikiem pod tym samym visit_id przed licznikiem. Udostępnij raport, Echa i nowe ceny razem dopiero po odsłonięciu. Do tego czasu obowiązuje publiczny stan sprzed wizyty i ograniczenia LL-024. Ponowne otwarcie lub przewijanie nic nie nalicza.
6. Przy późniejszej zmianie czasu symuluj kolejne daty graniczne w kolejności bez ponownego stosowania skoku. Oferty pozbawione przedmiotu lub źródła zaktualizuj od razu. Spóźniona wiadomość o zakończonej okazji trafia tylko do historii. Czas rzeczywisty i data urządzenia nie zmieniają świata.

### 5. Reakcje miasta i usług

| H po rozliczeniu | Nazwa | Sklep | Informator | Skutek widoczny dla gracza |
|---|---|---:|---:|---|
| 0–24 | Nieznany | ×1 | ×1 | Zwykła dostępność. |
| 25–49 | Zauważony | ×1,10 | ×1,10 | Warunki nowych wizyt według LL-040. Ostrzeż o zmianie prognozy. |
| 50–74 | Poszukiwany | ×1,20 | ×2 | Rozpoznanie stroju ×1,25 w nowej wizycie. Uaktualnij ceny usług. |
| 75–100 | List gończy | ×1,30 | ×2 | Po wszystkich bonusach maks. trzy oferty, bez nowych pilnych umów. Zachowaj aktywne zobowiązanie. |

Ceny zaokrąglaj w górę po rabacie do 20% i pojedynczym mnożniku. Przy bazie 100 i rabacie 10% sklep w kolejnych progach pobiera 90, 99, 108, 117, informator 90, 99, 180, 180. Skup, grzywny i urzędowa redukcja nie otrzymują dopłaty. Dialogi oznaczone jako wrażliwe na H mają odpowiednio 0, −5, −10, −20 pp. Nie odejmuj zaufania przy samym przekroczeniu progu.

- **Ratusz.** Bernard pokazuje bezpłatną historię H i zmianę cen. Usługa kosztuje 30 × poziom i zmniejsza H najwyżej o 20. Przy H=0 lub braku środków nie pobieraj opłaty. Zawsze pokaż faktyczną redukcję przed potwierdzeniem.
- **Tawerna.** Borys podaje źródło i ważność zasłyszanej relacji. „Porównaj relacje” otwiera notatnik. Czytanie istniejącej wiadomości kosztuje zero. Nowe wypytywanie lub rozpoznanie ma koszt LL-016.
- **Paser i rynek.** Miedzianek porównuje dostępne stawki dla rzeczy zwolnionej przez kontrakt. Targ i aukcja mają własny harmonogram. Zwykły zastępca obsłuży podstawowy skup, ale nie otrzymuje osobistej oferty Miedzianka.
- **Gildia.** Gdy kontrakt pozostaje aktywny, kieruj do jego planu. Zamknięcie wywołuje jedną zmianę tablicy. Okazja kontraktowa korzysta z istniejącego generatora i limitów LL-041. Nie dodawaj drugiej aktywnej umowy ani serii obowiązkowych misji.
- **Archiwum i pracownie.** Zmiana dotycząca wpisu wskazuje zakres do weryfikacji. Pracownia pokazuje tylko istniejące naprawy. Usługi podstawowe pozostają dostępne według harmonogramu. Wygaśnięcie wybranej okazji nie zamyka dostępu do zawodu.

Każde pełne 1440 aktywnych minut obniża H o 3. Zwiad dodaje 720 do licznika. Udane zakończenie na co najmniej dwie sakiewki odejmuje dodatkowo 8 raz. Zdolność „Zatarte ślady” może odjąć kolejne 5 tylko po spełnieniu jej reguły. Ochrona pierwszych trzech losowych umów zmniejsza dodatnie H zgodnie z LL-040, bez redukcji C. Sumuj przed ograniczeniem H. Sen i czekanie nie zmniejszają H. Pokaż osobne składniki i końcowy próg.

### 6. Czujność miejsca między wizytami

| Zdarzenie §14.5.3 | Zmiana C | Jednostka rozliczenia |
|---|---:|---|
| Potwierdzony brak klucza | +30 | Raz na epizod braku konkretnego egzemplarza |
| Znalezione uszkodzenie drzwi | +25 | Raz na zdarzenie uszkodzenia |
| Zgłoszony niedostępny strażnik po A07 | +20 | Raz na potwierdzony epizod |
| Maksymalny alarm wizyty co najmniej 2 | +25 | Raz na wizytę, także po przejściu 2→3 |
| Pozostawione na noc otwarte drzwi lub wygaszone źródło | +5 | Raz na konkretny pozostawiony stan obiektu. Nie licz ponownie tego samego stanu przy każdym odczycie. |
| Zwrot przed kontrolą | 0 | Brak epizodu stwierdzonego braku |
| Zwrot po potwierdzonym braku | −10 | Raz, przypisany do uprzednio naliczonego epizodu |
| Pierwsze schwytanie z możliwością powrotu | +40 | Raz na umowę zgodnie z LL-040 |
| Spokojna doba | −10 | Raz na pełny dzień świata bez incydentu w aktywnej lokacji |

Sumuj różne potwierdzone przyczyny. Dla tej samej instancji śladu i zdarzenia stosuj tylko jedną kwalifikację, np. uszkodzenie drzwi +25 zamiast jednoczesnego +5 za tę samą zmianę. Niezależny alarm i pierwsze schwytanie mogą dać razem +65 C. Nie ma drugiej grzywny. Zlicz zmiany tej samej minuty, potem ogranicz wynik do 0–100. Dodatnie zdarzenie ustawia flagę dnia nawet przy C=100. Zwrot nie kasuje tej flagi.

**Propozycja rozliczenia doby.** O 05.00 sprawdź miniony dzień od 05.00 do 05.00. Nalicz −10 tylko za pełny dzień aktywnej lokacji bez dodatniego zdarzenia. Pierwszy świt po incydencie zamyka jego dzień bez obniżki. Aktywacja umowy w południe nie daje rabatu za niepełny dzień. Wcześniejsze zakończenie umowy zatrzymuje lokalny licznik. Świt, na którym powstaje nowy incydent, zamyka poprzednią dobę, a zdarzenie należy już do następnej. Kilka spokojnych dni nie przywraca raz zmienionych egzemplarzy.

| C | Widok i stan kolejnej wizyty |
|---|---|
| 0–24 Spokój | Standardowy profil lokacji z zachowaniem trwałych zmian przedmiotów. |
| 25–49 Niepokój | Wariant podwyższonej czujności z §14.5.3. Wskaż możliwość zmiany obsady bez ujawniania nieznanych osób. |
| 50–74 Podejrzenia | Zastosuj odpowiedni profil miejsca i wersje obiektów zależne od potwierdzonych zdarzeń. Zaznacz tylko zależne fakty jako „Do sprawdzenia”. |
| 75–100 Wysoka czujność | Sprawdź dozwoloną wersję celu, warunki twarde i ważność stroju. Pokaż skutki tylko w granicach wiedzy. Przy naruszeniu obowiązkowego „bez śladów” i C≥75 blokada użytego stroju tutaj na 4320 minut. |

Nowy próg ustala wariant kolejnej wizyty. Nie sumuj obsady wszystkich przekroczonych progów. Wycofuj przemijające modyfikatory przy obniżeniu progu. Nie przywracaj dawnego klucza, zabranego celu ani zamkniętej obietnicy. Pełny stan generatora zależy od utrwalonej wersji mapy i CastleState. Szkic po zmianie otrzymuje ostrzeżenia LL-011. Faktyczna przyczyna ukrytej zmiany pozostaje nieznana do obserwacji. Gdy C obejmuje tajne zdarzenia, karta pokazuje wyłącznie znany przedział albo ostatni potwierdzony stan z datą. Nie wyliczaj tajnego przyrostu z pozostałych liczb.

Warunki porażki muszą wynikać z przyjętego wariantu umowy. Wariant dokumentu z obowiązkowym zwrotem klucza ma próg C≥50 przed ukończeniem zgodnie z §14.5.3. Nie przenoś go na każdy odpis. Cel wymagający C<25 rozlicza LL-040. Po zmianie sprawdź, czy kolejny etap nadal ma legalny wariant. Niewykonalność spowodowana błędem generatora wymaga powrotu do ostatniego spójnego stanu i diagnostyki bez kary.

### 7. Pamięć NPC i obieg wieści

Stała tożsamość osoby jest niezależna od archetypu, miejsca i instancji wizyty. Dwie różne osoby N20 nie dzielą wspomnień. Zastępca nie przejmuje osobistych zadań, uprawnień, długu ani zaufania. Zdarzenie świata, wiedza osoby i wiedza gracza są odrębnymi zapisami. UI otrzymuje jedynie jawne komunikaty, a nie listę myśli wszystkich mieszkańców.

| Rodzaj pamięci | Proponowany czas aktywnej reakcji | Co pozostaje |
|---|---|---|
| Przypadkowa pogłoska | Do 1440 minut od powstania, krócej przy terminie źródła | Historia wypowiedzi z pierwotną datą, bez bieżącej premii |
| Własna rozmowa o skoku | 4320 minut | Krótkie nawiązanie w rozmowie. Potem zwykłe powitanie i zachowana decyzja. |
| Potwierdzone zdarzenie dotyczące usługi | Do zmiany właściwego bloku lub wersji usługi | Data ostatniego potwierdzenia, bez obietnicy dostępności teraz |
| Ustalony termin i obietnica | Do wypełnienia, anulowania albo terminu | Jedna decyzja o dotrzymaniu lub złamaniu i jeden wpis do relacji |
| Zgoda, podpis, własność, oddany depozyt | Do rozliczenia etapu jako bieżący warunek | Trwały dowód w historii umowy, bez ponownego przyznania nagrody |
| Zaufanie i przywileje | Według reguł relacji | Nie wygasają z czasem pogłoski. Niedostępny NPC zachowuje relację. |

**Przykład języka postaci.** N20 po rozmowie mówi „Pamiętam twoje pytanie o depozyt. Wpis nadal czeka na potwierdzenie”. Po wygaśnięciu bieżącego wspomnienia znika pierwsze zdanie. Jeśli etap już zaliczono, pokaż zamiast tego „Odbiór jest wpisany do księgi”. Gdy N20 nie uczestniczyła w zdarzeniu, nie wypowiada tych kwestii. Borys mówi „Dwóch gości powtarza słowa jednego pisarza”. Ekran wyjaśnia „Dwie relacje, jedno źródło”.

**Reguły przekazania.**

1. Zapisz tylko osoby obecne, uczestniczące lub faktycznie poinformowane. Każdy rekord ma memory_id, person_id, origin_id, topic_id, subject_id albo brak rozpoznania, rodzaj dowodu, czas powstania, czas otrzymania, ważność, wersję faktu i dozwolonych odbiorców. Nie przypisuj graczowi anonimowego incydentu.
2. Przy realnym przecięciu bloków LL-009 lub dozwolonym przekazaniu przez usługę wybierz aktualny temat zgodny z rolą i relacją. Proponowany limit to jeden temat na parę osób i blok, dwa przekazania pośrednie od źródła. Doręczenie kolejnej osobie dopiero przy osobnym późniejszym spotkaniu. Nie rozpowszechniaj prywatnego podpisu jak miejskiej plotki.
3. Kopia zachowuje origin_id, temat i pierwotny koniec ważności. Klucz odbiorca + origin_id + wersja zapobiega powrotowi do nadawcy, podwójnemu wpisowi i ponownemu odświeżaniu daty. Nowa własna obserwacja może mieć nowe źródło. Liczba powtórzeń nie potwierdza prawdziwości wypowiedzi.
4. Najpierw obsłuż zobowiązanie, potem potwierdzoną obserwację, osobistą reakcję, pogłoskę oraz kwestię domyślną. Przy sprzeczności zachowaj obie wersje, zakres i datę według LL-016. Zaufanie zmienia tylko efekt konkretnego węzła LL-033, raz na decision_id. Sama wiedza o wydarzeniu nie oznacza obniżenia relacji.
5. Oznaczenia gracza „Własna obserwacja”, „Potwierdzenie”, „Pogłoska”, „Sprzeczne”, „Do sprawdzenia”, „Wygasłe” mają osobne wyjaśnienia. Bez ujawniania ukrytej wiarygodności liczbowej. Wygaśnięcie aktualności nie cofa zdobytej wiedzy historycznej ani permanentnej decyzji.

### 8. Nowe okazje

Każda karta ma źródło, warunek, jawny koszt w czasie i złocie, końcowy termin, spodziewaną korzyść oraz drogę do właściwego ekranu. Nie wszystkie wieści niosą premię. Odróżnij nową ofertę, przypomnienie o istniejącej usłudze i publiczne wydarzenie. Zignorowanie dobrowolnej okazji nie powoduje kary.

| ID i typ | Warunek i ważność | Korzyść, cena i dalsze działanie |
|---|---|---|
| O01 Kupiec szuka srebra | Wyceniony, zwolniony przez umowę srebrny łup w magazynie, Miedzianek i dostępny kupiec. Do 2880 min od oferty. | Skup jednej sztuki za 80% wyceny w dół zamiast przykładowych 70%. Dla 36 złota to 28 zamiast 25. Przejdź do porównania. Brak dopłaty H. |
| O02 Słowo świadka | Znana osoba, dostępna wypowiedź o niepotwierdzonym fakcie i legalne okno I22. | Pokaż temat bez treści. A33 zajmuje 15 minut wewnątrz zwiadu 720 min i +6 F raz. Brak dodatkowego złota. Bez niezależnego źródła nie obiecuj potwierdzenia. |
| O03 Poprawka w rejestrze | Własny wpis z kwestionowaną datą i jawna dostępność właściwego wykazu do końca bloku. | A35 zajmuje 15 min w bloku zwiadu. Aktualizuje jedną pozycję. Nie potwierdza fizycznej obecności osoby. |
| O04 Wiadomość informatora | Fakt wymaga weryfikacji, kontakt ma nową legalną pozycję i czynne okno usługi. | Zapowiedź bezpłatna. Standardowa informacja dla K4, H50, bez rabatu kosztuje (10 + 4 × 4) × 2 = 52. Pokaż zakres, termin i cenę przed zakupem. |
| O05 Aukcja | Co 15. dzień świata od 17.00 do 21.00, miejsce i usługa publiczne. | Przejdź do istniejącego katalogu wydarzenia. Oglądanie 0, faktyczna cena na karcie przedmiotu. Wydarzenie nie zależy od skoku. |
| O06 Zjazd kupców | Co 18. dzień od 08.00 do 17.00. Kwalifikujące się zlecenie handlowe w puli. | Otwórz aktualną ofertę LL-041, bez darmowego przelosowania. Przy aktywnej umowie można przeczytać szczegóły, przyjęcie wymaga wolnego miejsca. |
| O07 Dzień targowy | Pięć faktycznie rozegranych kontraktów według licznika LL-007. Od kolejnego świtu na dobę. | Zapowiedź rynku i jego istniejących warunków. Nie naliczaj piątego kontraktu od piątej wizyty ani od porzucenia. |
| O08 Powrót do sprawy | Aktywna umowa, ujawniona zmiana mogąca wpływać na kolejny etap i czas na powrót. | Bezpłatne otwarcie szkicu z wyróżnionym miejscem. Rzeczywista wizyta kosztuje 1440 minut. Przy braku czasu pokaż powód. |
| O09 Sprawa u Bernarda | H>0, urząd dostępny, usługa zmieni bieżący próg. | Pokaż różnicę w cenach oraz koszt 30 × L. Przy braku środków wyłącznie historia i objaśnienie naturalnego spadku. |
| O10 Odłożona propozycja | Maurycy, zaufanie ≥80, ważna oferta i dozwolone odświeżenie. | Można zachować jedną ofertę na zasadach LL-036. Cena regularna 20 × L. Przy 100 zaufania pierwsza ręczna zmiana na dobę bezpłatna, nadal zużywa jedno z trzech użyć. |

**Dobór w pełnej grze.** Najpierw wylicz terminy obowiązkowe i publiczne cykle. Nie wliczaj ich do limitu okazji osobistych. Z katalogu wybierz kandydatów według jawnych, już odkrytych faktów i faktycznej dostępności. Sprawdź najbliższe okno osoby, koszt dojścia czasowego, dostęp do usługi, własność, stan umowy, aktualność faktu i możliwość zakończenia przed terminem. Jeśli warunek nie jest spełniony, nie twórz fałszywej obietnicy. Warunek ujawniony jako brak środków może pokazać zablokowaną publiczną usługę.

Proponowane maksimum to dwie nowe okazje osobiste z jednej wizyty i trzy aktywne równocześnie. Ta sama osoba najwyżej raz na dobór. Kolejność — pomoc przy obowiązkowym etapie, możliwość wykorzystania rzeczy, wiedza, pozostałe. Przy remisie decyduje krótszy czas do końca i stabilne ID. Nie wypieraj ważnych ofert wcześniejszych, nie losuj przy otwarciu widoku. Brak odpowiedniej propozycji daje pustą listę. Kursy miasta, gwarantowane zlecenia pomocowe i dostępne usługi pozostają niezależne.

**Stany.** Zapowiedziana → dostępna → wykorzystana albo wygasła, wycofana lub zastąpiona. Przypięcie i przeczytanie to niezależne flagi. Obowiązuje przedział od początku włącznie do końca wyłącznie. Przy końcu oferty o 18.00 potwierdzenie o 18.00 jest już nieważne. Przy zmianie ceny, ilości, zaufania, H albo dyżuru wyświetl nową wycenę i wymagaj ponownego potwierdzenia. Właściwa usługa w jednej operacji sprawdza ofertę, przenosi rzecz, księguje środki i oznacza wykorzystanie. Podwójne dotknięcie zwraca wynik pierwszej transakcji.

O01 wiąże się z konkretnym egzemplarzem. Wybierz korzystniejszą z aktualnej ceny zwykłej i specjalnej, bez mnożenia obu stawek. Sposób rozliczenia pozostałych legalnych premii określa LL-035. Gdy stawka specjalna nie daje korzyści, nie twórz okazji. Sprzedaż gdzie indziej natychmiast wycofuje wpis. Wyłączenia sprzętu, depozytów i przedmiotów misji pozostają w mocy. Porażka nie daje nowej rzeczy ani ponownej oferty na ten sam egzemplarz. Zachowany legalny łup nadal może kwalifikować się do skupu.

### 9. Scenariusz kontrolny „Srebrny depozyt”

Cztery alternatywne zapisy K4 przy poziomie 4, bez ochrony nowicjusza, bez premii za zatarcie śladów i z jedną dobą aktywności. Dzień 14, godz. 18.00 po powrocie. Termin aktywnej umowy przypada w dniu 18 o 18.00. To osobny przykład od „Sygnatury cechu”. Zapinka jest dodatkową, zbywalną rzeczą, nie powierzonym depozytem.

| Wizyta | H | C | Co może zrobić gracz |
|---|---|---|---|
| Ucieczka | 48 + 5 − 3 = 50 | 30 + 25 = 55 | Sprawdzić szkic, porównać ceny i wykorzystać wycenę srebrnej zapinki. |
| Udana | 33 − 3 − 8 = 22 | 15 w archiwum | Przejść do tablicy, zobaczyć tańsze usługi i ofertę kupca. |
| Częściowa, dwie sakiewki | 28 − 3 − 8 = 17 | 20 + 5 = 25 w archiwum | Umowa zakończona, brak sprzedaży niezdobytej zapinki. |
| Pierwsze schwytanie z możliwością powrotu | 59 + 20 − 3 = 76 | 15 + 25 + 40 = 80 | Sprawdzić zmienione warunki i ograniczenia tablicy. Brak kupca na utraconą rzecz. |

**Po ucieczce, bez nowych incydentów.** Dzień 15 o 18.00 — C55, aukcja trwa, pogłoska wygasła. Dzień 16 o 18.00 — C45, oferta srebra właśnie wygasła. Dzień 17 o 18.00 — C35, bieżące wspomnienie N20 wygasło, zobowiązanie pozostało. H nadal 50. Wizyta rozpoczęta w tej chwili zajmie ostatnią dobę, powrót na styk jest legalny. Dodatkowy zwiad przed nią nie zmieści się. Podgląd nie zmienia kolejnej wizyty. W aktywnej grze nie wolno obiecywać konkretnego przebiegu nieznanych wydarzeń.

### 10. Dane i odporność na błędy

- WorldEvent — event_id, origin_id, rodzaj, czas zajścia, ujawnienia i końca, visit_id, contract_id, location_instance_id, osoba, przedmiot, zakres widoczności i wersja. Zdarzenie historyczne jest niezmienne.
- LocationState — C, dzień ostatniego zamknięcia, flaga dodatniego incydentu, zbiór rozliczonych epizodów, zmiany trwałe, wersje obiektów i identyfikatory zależności. Klucz obejmuje umowę i instancję.
- NpcMemory — stała osoba, źródło, wersja, odbiorcy, termin, zobowiązanie, decyzja i zakres udostępnienia. Indeks według osoby i tematu. Zachowuj historię obowiązków niezależnie od usunięcia reakcji czasowej.
- Opportunity — opportunity_id, typ, źródło, warunki, właściciel usługi, slot, rewizja ceny, ważność, status, item_instance_id, transaction_id. Unikalność typu, źródła, odbiorcy i przedmiotu, a dla cyklu także daty wystąpienia.
- EchoEntry — odnośniki do jawnych zdarzeń i źródłowego raportu, klucz tekstu i parametry, stan przeczytania, przypięcie oraz cel nawigacji. Powiązanie z archiwum nie wymaga pliku animacji. Brak portretu daje emblemat zawodu.
- Po awarii przed zatwierdzeniem odtwórz ostatni spójny stan i wykonaj brakujące operacje z tymi samymi identyfikatorami. Po zatwierdzeniu tylko odczyt. Przy migracji zachowaj H, C, rzeczy, historyczne decyzje, obowiązki i daty. Nie generuj wstecz okazji, kar ani zaufania. Usunięcie powtórki nie usuwa stanu świata.

### 11. Kryteria odbioru

| ID | Sprawdzenie |
|---|---|
| E01 | Licznik, restart, poczta i archiwum ujawniają jeden zestaw skutków bez wycieku przed raportem. |
| E02 | H 24/25, 49/50, 74/75 w obu kierunkach. Prawidłowe ceny, limity, brak anulowania aktywnej pilnej umowy. |
| E03 | C 24/25, 49/50, 74/75 i zejście w dół. Zmiana dotyczy jednej instancji, bez usunięcia trwałych skutków. |
| E04 | Alarm 2→3 i trzy kopie zgłoszenia dają raz +25. Zwrot po wykrytym braku odejmuje 10 raz. |
| E05 | Pierwsze schwytanie i niezależny alarm dają +65 C, jedno rozliczenie finansowe. Ochrona nie obniża C. |
| E06 | Dni 14–17 dla ucieczki dają C55/55/45/35 i H50. Sen, sam podgląd i zmiana daty urządzenia nie redukują H. |
| E07 | Dwie relacje od jednego pisarza nie tworzą drugiego dowodu. Powrót relacji do nadawcy nie przedłuża terminu. |
| E08 | Zastępca obsługuje zwykły skup, nie przejmuje prywatnej oferty. Po 4320 min znika nawiązanie, trwała decyzja pozostaje. |
| E09 | Zapinka 36 daje 25 lub 28, nigdy obie kwoty. Dwuklik, sprzedaż gdzie indziej, utrata i koniec terminu nie tworzą drugiej wypłaty. |
| E10 | Oferta H≥75, brak wolnego miejsca na kontrakt, brak pieniędzy i wygaśnięcie w trakcie potwierdzania mają jawne powody. |
| E11 | Bez nowego zdarzenia ponowne otwarcie, przypięcie i zmiana dnia podglądu nie zmieniają ceny, pamięci, nagrody ani terminu. |
| E12 | Identyczna wiedza i różny sekret dają identyczne karty, liczby, filtry, opisy dla czytnika i dostępne podpowiedzi. |
| E13 | Aktywna umowa dopuszcza powrót dokładnie na granicy terminu. Dodatkowy zwiad powoduje ostrzeżenie. Zamknięta umowa prowadzi do historii. |
| E14 | Pusty stan, łączenie znaczników, PL/EN, duża czcionka, sterowanie bez gestów, wyciszenie i tryb bez ruchu. |
| E15 | Przeskok kilku dób daje taki sam stan jak kolejne świty. Przerwanie zapisu i brak animacji nie gubią skutków. |
| E16 | Uszkodzona zmiana stanu lokacji nie odbiera nagrody, nie tworzy porażki i nie pozostawia niemożliwego obowiązkowego etapu. |

**Zakres makiety.** Samodzielny HTML pokazuje cztery przygotowane zapisy i cztery terminy. Ma sześć przykładowych miejsc, filtry, przypinanie w sesji, porównanie cen i opisy skutków. W makiecie filtr „Wszystko” obejmuje też wpisy wygasłe, żeby dało się porównać daty. Nie zapisuje transakcji, nie symuluje pełnych harmonogramów, nie łączy się z Godot. Docelowe grafiki, powiązania z usługami i testy E01–E16 wymagają wdrożenia w grze.
