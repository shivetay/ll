## Biblioteka archetypów NPC i harmonogramy • solo offline

Po samouczku gracz sam wybiera umowy. Świat działa zgodnie z kalendarzem gry. Żadne spotkanie, postać ani cykl miasta nie uruchamia kampanii. Wariant nie wymaga sieci ani PvP. Poniższe 36 ról, rozkłady pracy, przykładowe obsady i parametry generatora stanowią propozycję do testów. Podstawy czasu, kalendarza, kosztów i walidacji pozostają zgodne z LL-007, LL-038 i LL-041.

### 1. Kto jest kim

- **Archetyp** definiuje wygląd, zestaw animacji, zawód, możliwe obowiązki, temperament i typy miejsc. Można wykorzystać go wielokrotnie. **Osoba** ma stały actor_id, imię, relacje, własność i pamięć. **Rola w umowie** wiąże konkretną osobę z etapem. Dwóch tragarzy nie może wymienić się tożsamością po przyjęciu umowy.
- **Stałe kontakty** zachowują ustalone imiona, profesje, zaufanie i przywileje. Borys, Maurycy, Helena, Bernard czy Tymon nie powstają z losowania zwykłych mieszkańców. Przypisanie im zgodnej rutyny nie kopiuje ich relacji na zastępców. Wspólny rejestr obecności wyklucza równoczesne wystąpienie tej samej osoby w lokacji i w miejskiej usłudze.
- **Mieszkańcy** wracają do swoich zajęć w kolejnych dobach. **Goście** mają termin przybycia i wyjazdu. **Tło** ma uproszczone animacje i nie jest wymaganym świadkiem. Po awansie statysty do roli zadaniowej nadaj mu trwałe ID jeszcze przed publikacją oferty. Powtarzalny zawód nie uprawnia do podwójnego zaliczenia tej samej osoby.
- Pole „kontakt” oznacza możliwą więź społeczną. Wiąż konkretną parę jedynie wtedy, gdy współistnieje w świecie. Relacja może być jednostronna. Nie generuje automatycznie drugiego obowiązkowego NPC. Jeśli etap wymaga dwóch osób, rezerwuj obie jawnie.

### 2. Sześć rytmów dobrych do prototypowania

Dzień gry licz od 05.00 do 05.00. Czas wewnętrzny to liczba całkowitych minut od początku świata. Dla dnia d i godziny h:m użyj 1440 × (d−1) + ((60h + m − 300 + 1440) mod 1440). Przedział obejmuje początek, pomija koniec. Jeśli koniec jest wcześniejszy, dodaj dobę. Pełna doba wymaga jawnego czasu 1440. Zwykłe równe końce to błąd. W symulacji wizyty jeden tik to sekunda. Północ nie odnawia limitów, nie tworzy drugiej opłaty i nie zmienia daty gry.

| Kod | Rytm | Obowiązki, z przerwą | Zwykłe spotkanie w drugim miejscu | Przykład |
|---|---|---|---|---|
| R | Ranny | 05.30–13.30 | 10.30–11.30 | Warsztat, postój |
| T | Targowy | 07.00–15.00 | 12.00–13.00 | Kram, dostawa |
| D | Dzienny | 08.00–16.00 | 13.00–14.00 | Mieszkańcy |
| U | Urzędowy | 09.00–17.00 | 14.00–15.00 | Kancelaria |
| W | Wieczorny | 16.00–00.00 | 21.00–22.00 | Tawerna, dwór |
| N | Nocny | 20.00–04.00 | 01.00–02.00 | Nocne kontakty |

Wzorzec zwykłego dnia ma przygotowanie i dojście, główną pracę, 30 minut przerwy po 165 minutach, wznowienie pracy, przejście, godzinne spotkanie, powrót, zamknięcie spraw i wyjście. Czas poza sceną obejmuje sprawy prywatne, posiłki i sen. Dla osoby z domem na aktywnej mapie zapisz rzeczywiste bloki domowe zamiast jej zniknięcia. Wyjście poza scenę musi prowadzić przez poprawne wyjście. Osoba na miejscu nie musi świadczyć usługi przez całą zmianę.

Proponowany cykl tygodnia dla stałych pracowników obejmuje pięć zwykłych dni, dzień skrócony oraz odpoczynek. Przesuń fazę osobno dla osób z jednego zawodu. W skróconym dniu użyj czterech godzin od początku zmiany z jedną 15-minutową przerwą i pomiń nieobowiązkowe spotkanie. W wolnym dniu wyłącz zwykłe obowiązki, pozostaw zgodne spotkanie prywatne lub wcześniej uzgodnioną rolę wydarzenia. Dla gości używaj dat pobytu. Dzień wolny nie może odebrać już obiecanego spotkania. Przed przyjęciem zaproponuj inny termin, gdy dyżur nie pasuje. Jako parametry projektowe przyjmij co najmniej 8 godzin ciągłego odpoczynku między zmianami i maksymalnie 10 godzin planowanej aktywności zawodowej na dobę. Sprawdzaj również sąsiednie dni.

### 3. Jak czytać karty

Pierwszy kod po rytmie oznacza przykładowe miejsce obowiązku, drugi miejsce spotkania. Litera na końcu jest wariantem prefabu z LL-055, np. S01A to szynk z dwoma świadkami. Wskazane miejsca są preferencjami. Rola może być tłem w danej strefie, ale wtedy nie otrzymuje automatycznie jej interakcji. Uprawnienie do konkretnego obiektu wynika z etapu, pola obsługi i odpowiedniego wariantu. Nie umieszczaj dwóch różnych wariantów tej samej instancji w jednym planie.

Dla grafiki przygotuj wspólną sylwetkę dorosłej postaci w naturalnych proporcjach, warstwę stroju, ślad zużycia i dwa gesty z karty. Odmiana robocza nosi widoczny rekwizyt, poza pracą chowa go lub przewiesza przez ramię. Rozpoznawalny detal i paleta pozostają stałe. Zakurzone płótna, matowe okucia, zgaszone barwy i mokre brzegi odzieży wspierają średniowieczny klimat. Gest nie przyznaje przedmiotu. Wymienione rekwizyty są własnością NPC, chyba że etap przypisuje konkretne item_id.

### Mieszkańcy

**N01 · Praczka** — Zakasane lniane rękawy, mokra chusta. Składa płótno / suszy chustę.

- Rozmowna. Kiedy pada, przenosi kosze pod dach. Oddaje bieliznę. Płócienny znak. Rozpoznaje zamówienie po numerze.
- Rytm D · P04A → S01A · Festyn. Kontakt N02. Zna tragarza z pralni. Na jarmarku oddaje zamówienie gospodarzowi.

**N02 · Tragarz** — Filcowy kaptur, przetarte pasy na ramionach. Poprawia pas / liczy pakunki.

- Rzeczowy. Przy opóźnieniu żąda nowego potwierdzenia. Zdaje pakunki. List załadunku. Potwierdza, kto odebrał paczkę.
- Rytm D · P06B → S01A · Festyn. Kontakt N01. Rozpoznaje znak praczki. Potrafi potwierdzić miejsce odbioru, ale nie zawartość.

**N03 · Woźny** — Gruby kaftan, miedziana zawieszka. Przekłada tabliczki / wywołuje numer.

- Skrupulatny. Przy kolejce rozdaje kolejne numery. Wywołuje petentów. Deseczka dyżurów. Potwierdza obecność pisarza.
- Rytm U · L01B → S02A · Zjazd kupców. Kontakt N19. Kieruje do pisarza. Nie zastępuje jego podpisu.

### Handel

**N04 · Kramarka** — Wypłowiały fartuch, pasiasta chusta. Wykłada kosze / zwija płótno.

- Bezpośrednia. Po zamknięciu zostawia nazwę dostawcy. Wydaje zamówienia. Kredowa tabliczka. Identyfikuje producenta.
- Rytm T · P01A → L05A · Święto plonów. Kontakt N05. Zna dostawcę hurtowego. Po święcie pozostawia tablicę I18 tylko w zgodnym wariancie.

**N05 · Kupiec hurtowy** — Wyświecony płaszcz, pierścień cechu. Rozwija próbkę / porównuje barwy.

- Ostrożny. Przy sporze prosi o wycenę. Rozlicza partię. Próbka płótna. Zleca porównanie dwóch dostaw.
- Rytm T · S07A → T08A · Zjazd kupców. Kontakt N06. U rzeczoznawczyni może zakwestionować wynik jednej partii.

**N06 · Rzeczoznawczyni** — Ciemna tunika, szkło w oprawce. Ustawia szale / zapisuje wynik.

- Dociekliwa. Przy rozbieżności prosi o próbkę. Potwierdza wartość. Odważnik wzorcowy. Wystawia poświadczenie bez wypłaty.
- Rytm U · T08A → S07A · Aukcja. Kontakt N05. Oddziela interes kupca od własnego protokołu.

### Rzemiosło

**N07 · Złotniczka** — Skórzany fartuch, poczerniałe palce. Ogląda detal / obraca próbnik.

- Precyzyjna. Odróżnia próbkę od gotowego wyrobu. Porównuje znak mistrza. Forma jubilerska. Uwierzytelnia przedmiot.
- Rytm R · B04A → S07A · Aukcja. Kontakt N08. Rozpoznaje oprawy introligatora po znaku warsztatu.

**N08 · Introligator** — Lniana kamizela, ślady kleju. Prasuje oprawę / zszywa składkę.

- Cierpliwy. Po przerwaniu wraca do tej samej księgi. Oprawia księgi. Próbnik skóry. Rozpoznaje pochodzenie oprawy.
- Rytm R · B04B → B07A · Zjazd kupców. Kontakt N16. Dla kronikarza odtwarza kolejność kart, ale nie treść brakującej strony.

**N09 · Cieśla** — Wełniany kubrak, drewniana miara. Mierzy deskę / liczy sztuki.

- Praktyczny. W deszczu przenosi pracę pod dach. Odbiera deski. Miara z nacięciami. Potwierdza zgodność partii.
- Rytm R · B04A → B06B · Święto plonów. Kontakt N02. Od tragarza odbiera dostawę według numeru, nie według wyglądu.

### Dom i służba

**N10 · Karczmarz** — Poplamiony fartuch, ręcznik na ramieniu. Wyciera ladę / odkłada żeton.

- Towarzyski. Przy tłoku tworzy kolejkę zamówień. Przyjmuje depozyty. Połowa żetonu. Wydaje powierzoną rzecz właścicielowi.
- Rytm W · E01A → S01A · Festyn. Kontakt N11. Z kucharką synchronizuje przyjęcie zamówienia i wydanie posiłku.

**N11 · Kucharka** — Chusta przyprószona mąką, lniany fartuch. Miesza potrawę / nakrywa tacę.

- Stanowcza. Nie wydaje drugi raz tej samej tacy. Przygotowuje zamówienia. Wykaz porcji. Potwierdza tożsamość odbiorcy.
- Rytm D · B01A → S01A · Święto plonów. Kontakt N10. Przekazuje karczmarzowi numer gotowej porcji. Nie zużywa tej samej porcji dwa razy.

**N12 · Ochmistrz** — Czarna wełna, emblemat domu. Poprawia mankiet / rozwija listę.

- Powściągliwy. Przenosi audiencję po zmianie gospodarza. Sprawdza zaproszenia. Lista nazwisk. Ustala, kto jest zaproszony.
- Rytm W · S08A → S06A · Bal maskowy. Kontakt N13. Uzgadnia z dziedziczką przyjęcie gości. Nie potwierdza jej zgody na ugodę.

### Dwór

**N13 · Dziedziczka** — Wyblakły brokat, srebrna brosza. Ogląda sygnet / składa podpis.

- Dumna. Przy sporze oczekuje obu stron. Zatwierdza dokumenty. Monogram. Podpisuje ugodę jako pierwsza strona.
- Rytm U · T02A → S05A · Bal maskowy. Kontakt N14. Wymaga wypowiedzi rajcy lub wskazanej w ofercie osobnej sesji.

**N14 · Rajca** — Ciemny aksamit, sygnet na łańcuszku. Czyta odpis / parafuje arkusz.

- Formalny. Odkłada decyzję do okazania dokumentu. Rozpatruje wnioski. Odpis uchwały. Podpisuje tę samą ugodę we własnym imieniu.
- Rytm U · T04A → S05A · Dzień założyciela. Kontakt N13. Podpis dziedziczki pozostaje ważny w drugiej sesji S05B.

**N15 · Dworzanin** — Przetarty jedwab, maska przy pasie. Poprawia maskę / pokazuje miniaturę.

- Próżny. Zmienia temat po publicznej sprzeczce. Przedstawia gości. Miniatura. Rozpoznaje osobę z portretu.
- Rytm W · S08A → S06A · Bal maskowy. Kontakt N12. Ochmistrz zna jego zaproszenie. Jedynie gość rozpoznaje osobę z miniatury.

### Świątynia

**N16 · Kronikarz** — Szorstki habit, palce w atramencie. Rozkłada księgę / porównuje daty.

- Dokładny. Rozdziela pogłoskę od zapisu źródłowego. Porównuje kroniki. Karta z datą. Potwierdza autora wpisu.
- Rytm U · L06A → T01B · Dzień założyciela. Kontakt N08. Z introligatorem ustala wiek egzemplarza. Data i oprawa to osobne fakty.

**N17 · Opiekunka kaplicy** — Szara narzuta, wosk na mankietach. Porządkuje świece / wskazuje inskrypcję.

- Uważna. Przerywa rozmowę na czas obrzędu. Rejestruje dary. Znak fundatora. Poświadcza przekazanie daru.
- Rytm R · T06B → S04A · Święto plonów. Kontakt N18. Czeka na zakończenie próby kantora przed spotkaniem w kaplicy.

**N18 · Kantor chóru** — Prosta szata, skórzana teczka. Odmierza rytm / zamyka teczkę.

- Zdyscyplinowany. Zwołuje śpiewaków na próbę. Prowadzi próbę. Lista śpiewaków. Potwierdza udział w obrzędzie.
- Rytm R · S04A → L06A · Dzień założyciela. Kontakt N17. Uzgadnia obecność chóru z opiekunką. Próbę można przenieść poza obrzęd.

### Urząd

**N19 · Pisarz miejski** — Rękawy spięte tasiemką, kałamarz. Moczy pióro / suszy kartę.

- Pomocny. Przy błędzie poprawia tylko wskazany wpis. Rejestruje podania. Numer wniosku. Łączy kopię z oryginałem.
- Rytm U · B07A → T04A · Dzień założyciela. Kontakt N03. Woźny nadaje kolejność. Dopiero pisarz potwierdza przyjęcie wniosku.

**N20 · Archiwistka** — Płócienny czepek, pęk zakładek. Sortuje teczki / wskazuje indeks.

- Metodyczna. Wymaga pełnej sygnatury. Porządkuje teczki. Indeks serii. Wskazuje poprawny dokument.
- Rytm U · T01B → B07A · Zjazd kupców. Kontakt N19. Prosi pisarza o numer sprawy. Pokazuje właściwą serię, nie cały katalog.

**N21 · Herold** — Spłowiały tabard, skórzana tuba. Rozwija zwój / odczytuje listę.

- Doniosły głos. Powtarza ogłoszenie bez nowej nagrody. Czyta obwieszczenia. Zwój z datą. Ogłasza termin wydarzenia.
- Rytm D · L04B → P02A · Turniej. Kontakt N36. Z organizatorką potwierdza termin. Zmiana godziny wymaga nowej wersji ogłoszenia.

### Straż miejska

**N22 · Strażnik miejski** — Gruby płaszcz, matowa odznaka. Przyjmuje pismo / wskazuje urząd.

- Spokojny. W sporze odsyła do urzędu. Przyjmuje zgłoszenia. Tabliczka sprawy. Poświadcza zgłoszenie właściciela.
- Rytm D · P04A → S02A · Dzień założyciela. Kontakt N03. Woźny potwierdza przekazanie sprawy. Jeden dokument zachowuje jeden numer.

**N23 · Dozorczyni bramy** — Woskowany kaptur, znak miasta. Porównuje wpisy / wita przyjezdnych.

- Konkretna. Wskazuje właściwy punkt obsługi przyjezdnych. Wita podróżnych. Wykaz przyjazdów. Rozpoznaje nazwę karawany.
- Rytm R · E02B → P04A · Zjazd kupców. Kontakt N28. Potwierdza przybycie woźnicy po zdarzeniu, nie na podstawie planu.

**N24 · Starszy strażnik** — Wypłowiały płaszcz, naszywka stażu. Przegląda protokół / odkłada odpis.

- Lakoniczny. Weryfikuje treść relacji przed wpisem. Przekazuje protokoły. Odpis zeznania. Potwierdza przyjęcie dokumentu.
- Rytm U · S02A → T04A · Dzień założyciela. Kontakt N19. Rozróżnia własną relację od odpisu przekazanego przez pisarza.

### Obóz

**N25 · Kwatermistrz** — Ciężki kaftan, sznur rachunkowy. Liczy pakunki / zatwierdza odbiór.

- Oszczędny. Odrzuca niezgodną ilość. Kwituje zaopatrzenie. Lista przewozowa. Rozlicza dostawę obozu.
- Rytm R · P05A → P06B · Święto plonów. Kontakt N26. Pisarz obozowy otrzymuje potwierdzenie dopiero po zdaniu rzeczy.

**N26 · Pisarz obozowy** — Krótka peleryna, poplamiony futerał. Przepisuje wykaz / odciska znak.

- Dokładny. Wymaga numeru dostawy. Przepisuje wykazy. Kopia zamówienia. Wskazuje rozbieżny wpis.
- Rytm D · P05A → B07A · Turniej. Kontakt N25. Łączy potwierdzenie kwatermistrza z konkretną pozycją listy.

**N27 · Goniec** — Podróżna opończa, ubłocone buty. Zdejmuje tubę / wręcza pismo.

- Niecierpliwy. Przy opóźnieniu prosi o pokwitowanie. Przekazuje wiadomości. Tuba z listem. Potwierdza odbiór pisma.
- Rytm D · E04B → P05A · Turniej. Kontakt N26. Dokument dla pisarza może przekazać tylko raz. Przy odmowie pozostaje jego posiadaczem.

### Podróżni

**N28 · Woźnica** — Przemoczony kożuch, filcowa czapka. Rozprostowuje płaszcz / podaje żeton.

- Gadatliwy. Przy zmianie pogody pyta o nocleg. Zdaje tabor. Żeton postoju. Potwierdza przyjazd wozu.
- Rytm R · E04A → B03A · Zjazd kupców. Kontakt N23. Dozorczyni potwierdza datę przyjazdu. Opóźnienie zmienia termin postoju.

**N29 · Pątniczka** — Szary kaptur, naszyta muszla. Poprawia torbę / ogląda medalion.

- Uprzejma. Odkłada rozmowę do końca obrzędu. Odwiedza świątynię. Medalion. Rozpoznaje zwracaną własność.
- Rytm D · S04A → B08A · Święto plonów. Kontakt N17. Opiekunka kaplicy kojarzy właścicielkę, ale nie odbiera rzeczy za nią.

**N30 · Muzykant** — Łatana kamizelka, futerał z płótna. Stroi instrument / kłania się.

- Żywiołowy. Po występie potwierdza obecność gościa. Gra dla publiczności. Karta repertuaru. Potwierdza kolejność występów.
- Rytm W · P02A → S06B · Festyn. Kontakt N21. Po ogłoszeniu herolda potwierdza swoją kolejność w programie.

### Półświatek

**N31 · Paser** — Wytarty kołnierz, dyskretna sakiewka. Ogląda towar / wystawia kwit.

- Powściągliwy. Wycenę oddziela od zakupu. Ocenia dozwolony towar. Kwit sprzedaży. Odrzuca własność klienta.
- Rytm N · S07A → L05A · Aukcja. Kontakt N32. Pyta informatorkę o pochodzenie. Sama wycena nie uruchamia sprzedaży.

**N32 · Informatorka** — Oliwkowa chusta, haftowany mankiet. Robi notatkę / porównuje relacje.

- Ostrożna. Wyraźnie zaznacza niepewność pogłoski. Zbiera relacje. Woskowa notatka. Dostarcza fakt lub oznaczoną pogłoskę.
- Rytm N · S01A → L05A · Noc Księżyca. Kontakt N33. Informacja od pośrednika to jedno źródło niezależnie od liczby powtórzeń.

**N33 · Pośrednik** — Ciemna opończa, futerał na pisma. Porównuje żetony / zamyka futerał.

- Rzeczowy. Po odmowie nie narzuca kolejnego zadania. Przyjmuje pokwitowania. Żeton klienta. Potwierdza złożenie depozytu.
- Rytm W · E01A → S01A · Aukcja. Kontakt N32. Kieruje do informatorki. Przekazanie wiadomości nie przyjmuje nowej umowy.

### Specjaliści

**N34 · Zielarka** — Zielonobrązowy szal, płócienne woreczki. Rozciera liść / wiąże woreczek.

- Dociekliwa. Rozpoznaje susz po próbce. Porównuje składniki. Woreczek z etykietą. Wskazuje serię składnika.
- Rytm N · P01A → B04B · Noc Księżyca. Kontakt N35. Daje alchemikowi oznaczoną próbkę. Nie powiela materiału przy powtórnym dialogu.

**N35 · Alchemik** — Wypalony brzeg fartucha, szklany próbnik. Porównuje fiolki / wpisuje wynik.

- Skupiony. Przy niezgodności prosi o drugi wzorzec. Ocenia próbki. Fiolka porównawcza. Potwierdza zgodność materiału.
- Rytm N · B04A → T08B · Noc Księżyca. Kontakt N34. Potwierdza serię zielarki na podstawie próbki, nie samej nazwy.

**N36 · Organizatorka turnieju** — Skórzany notes, wypłowiały proporzec. Odnotowuje wpis / wręcza numer.

- Energiczna. Rozdziela zapisy od występu. Przyjmuje zgłoszenia. Numer uczestnika. Potwierdza wpis na listę.
- Rytm T · P05B → P02B · Turniej. Kontakt N21. Przekazuje heroldowi zatwierdzoną listę. Zgłoszenie i udział to dwa osobne stany.

### 4. Dobór obsady dla 12 rodzin lokacji

Poniższe pary są przykładową obsadą do sprawdzenia w odpowiednich porach. Przypisz do konkretnych stanowisk wyłącznie osoby potrzebne w danej wersji. Gość w tle nie może zająć pola aktora zadaniowego.

| Lokacja | Obsada i cel | Sprawdzenie |
|---|---|---|
| Tawerna | N10 gospodarz, N01 i N02 świadkowie | W S01A niezależne I22 na pierwszym i trzecim polu. Gospodarz obsługuje E01A. |
| Dom kupca | N05 nabywca, N13 właścicielka | Zweryfikuj wspólne okno w T02A i dostępność oryginału. |
| Warsztat | N07 mistrzyni, N08 introligator | W B04 wybierz typ rzemiosła i właściwy próbnik I30. |
| Targowisko | N04 sprzedawczyni, N21 herold, N36 organizatorka | P01A dla handlu. P02A dla festynu albo P02B dla turnieju. |
| Gospoda i szlak | N28 woźnica, N23 przyjazd, N27 posłaniec | E04A dla taboru lub odrębne E04B dla wiadomości. Uzgodnij czas przejazdu. |
| Magazyn | N02 tragarz, N05 kupiec, N09 odbiorca | Powiąż przekazanie z jedną partią I10 i jej dokumentem I11. |
| Dom cechowy i świątynia | N16, N17, N18 | Uzgodnij obrzęd w S04A i późniejsze potwierdzenie w T06B. |
| Dwór | N12, N13, N15 | Oddziel sprawdzenie zaproszenia od audiencji u gospodyni. |
| Ratusz | N03, N19, N13 i N14 | Rezerwacja w S05A obejmuje obie strony. W S05B możliwe są osobne sesje. |
| Kantor | N05 i N06 | T08A obsługuje rzeczoznawczyni. Kupiec nie wycenia własnej partii jako drugi ekspert. |
| Pałac | N12, N15, N30 | W S06A wymagana obecność gospodarza. Próba muzyków w S06B nie zalicza balu. |
| Zamek i obóz | N24, N25, N26, N27 | W wersji obozowej P05A przechowuje jeden numer dostawy. Rozdziel przyjęcie i potwierdzenie. |

Najpierw zapewnij minimalną obsadę zadania, potem osoby potrzebne do świata i dopiero statystów. Proponowane liczby cywilów w jednej aktywnej instancji dla pięciu pasm K wynoszą 2–4, 3–6, 4–8, 5–10 oraz 6–12. Obniż liczbę tła przy braku miejsca. Nie zmieniaj budżetu innych aktorów z LL-041, nie dubluj N22–N24 w dwóch licznikach. Wydarzenie nie może pozbawić zlecenia darmowej drogi ani wymuszać pochodzenia postaci.

### 5. Generator harmonogramów w grze

**Dane wejściowe.** Pobierz wersję danych i generatora, ziarno świata, dzień, ID instancji mapy, graf i kafle, rzeczywiste czasy przejść, listę osób i ich dostępność, zlecenie wraz z etapami, kalendarz, pogodę, stan po wizytach, zarezerwowane usługi i zdarzenia. Wczytaj faktyczne ID obiektów LL-055, ograniczenia interakcji oraz godziny ważności faktów. Dla każdej osoby sprawdzaj jeden kalendarz także przy kilku oddzielnych rolach.

**Powtarzalność.** Plan bazowy osoby wyprowadź z wersjonowanego hash(world_seed, day, actor_id, schedule_version). Instancje gości dostają trwałe ID powiązane z umową. Użyj osobnych strumieni PCG32 dla doboru osób, zachowań opcjonalnych, pogody i odchylenia wizyty. Posortuj dane po stabilnych ID. Odświeżenie tablicy, zmiana języka i otwarcie notatnika nie przemieszczają osób. Kandydat oferty rezerwuje zasoby w kopii kalendarza. Dopiero przyjęcie zatwierdza rezerwację w zapisie.

1. Wylicz dni, których dotyczy umowa, z poprzednią i następną dobą dla przejść przez świt. Widok gracza pokazuje siedem dni. Dla umowy do dziesięciu dób waliduj pełny termin.
2. Zbuduj listę potrzeb z etapów. Każda potrzeba ma rolę, liczbę różnych osób, dozwolone miejsce, przedział czasowy, minimalny czas trwania czynności, identyfikator wspólnego spotkania i warunki poprzedzające. Najpierw obsadzaj role o najmniejszej liczbie pasujących osób. Wyklucz sprzeczne funkcje, np. tej samej osoby po obu stronach ugody.
3. Nałóż nieprzesuwalne fakty świata, wcześniejsze zobowiązania, czas odpoczynku i godziny dostępu. Wyznacz część wspólną okien aktora, pomieszczenia, obiektu, wydarzenia i etapu. Od obu końców odejmij czas niezbędny na dotarcie i dalsze zobowiązania. Dla grupy sprawdź obecność wszystkich osób przez cały wymagany czas, nie tylko minutę rozpoczęcia.
4. Wybierz deterministycznie pierwszy wykonalny wariant po uporządkowaniu według stałej osoby, preferowanej profesji, miejsca, kosztu dodatkowego przejścia i ID. Remis równorzędnych wariantów może rozstrzygać strumień aktora. Rezerwuj osoby, stanowiska i obiekt w jednej operacji. Dla wspólnego dokumentu rezerwuj osobne podpisy, zapisy serializuj.
5. Uzupełnij obowiązki i przerwy. Wstaw osobny blok ruchu z route_id i czasem wynikającym z rzeczywistej trasy, tempa i czynności przejścia. Nie wolno skracać marszu, przenosić postaci między pokojami ani przydzielać stanowiska na przejściu. Przy braku drogi wybierz inną zgodną instancję. Po zmianie geometrii przelicz koszty zależnych bloków.
6. Zapełnij wolne przedziały jedzeniem, odpoczynkiem, odwiedzinami i czynnościami zawodowymi. Proponowane minimum dla krótkiej rozmowy tła to 5 minut, dla posiłku 20, dla pracy 15. Krótszą lukę wykorzystaj na bezczynność w aktualnym miejscu. Nie dodawaj nowej wymaganej informacji wyłącznie w losowym bloku.
7. Dodaj odchylenie zależne od ziarna wizyty, aktora i ID bloku. Domyślne ±2 min, dla weterana ±1 min, dla oznaczonego wyjątku nieregularnej zmiany ±6 min zgodnie z §9.1. Spotkanie z ustaloną godziną ma nieprzesuwalny początek. Przesuwaj całe elastyczne bloki w granicach wolnego czasu. Powiązane osoby korzystają z jednego czasu spotkania. Zachowaj pełny czas rozmowy i dojścia. Jeśli przesunięcie nie mieści się w marginesie, ogranicz je, zamiast przesuwać kolejne zobowiązania.
8. Przy kolizji usuń czynność tła, następnie przesuń elastyczne zajęcia. Dla rutynowej usługi poszukaj zastępcy. Przed przyjęciem dopuszczaj alternatywne godziny lub inną osobę zgodnej roli i sprawdzaj ponownie wszystkie zależności. Obiecanego imiennie NPC nie wymieniaj po przyjęciu. Przy braku rozwiązania odrzuć kandydata. Obowiązuje wspólny limit ośmiu prób na pozycję z LL-041.
9. Sprawdź każdy dzień i granice dób. Uruchom walidację pełnego planu z LL-029. Na telefonie korzystaj z podpisanego banku i kontroluj bieżący stan zgodnie z LL-042. Zapisz podstawową rutynę, zatwierdzone bloki wykonania i przyczyny zmian oddzielnie od widoku gracza.

### 6. Wydarzenia, pogoda i zastępstwa

Pierwszy termin wypada w dniu równym okresowi. Warunek kalendarza to dzień modulo okres = 0. Godziny dotyczą dnia gry, również po północy.

| Wydarzenie | Co ile dni | Okno | Przykład zmiany |
|---|---:|---|---|
| Festyn | 7 | 12–21 | N30 występuje na P02A, N10 może obsłużyć stoisko. |
| Turniej | 10 | 08–17 | N36 prowadzi zapisy, N21 ogłasza rozpoczęcie. |
| Bal maskowy | 12 | 18–02 | N12 weryfikuje listę, N15 spotyka gości. |
| Noc Księżyca | 14 | 21–05 | N34 dostarcza próbkę, N35 ją potwierdza. |
| Aukcja | 15 | 17–21 | N06 prowadzi wycenę, N07 potwierdza autorstwo. |
| Zjazd kupców | 18 | 08–17 | N05 rozlicza dostawę, N20 potwierdza wpis. |
| Święto plonów | 20 | 08–17 | N04 zmienia asortyment, N11 przygotowuje posiłki. |
| Dzień założyciela | 30 | 05–05 | N14 uczestniczy w ceremonii, N19 dyżuruje rotacyjnie. |

Wydarzenie zmienia tylko przypisane bloki. W dniu 30 trwają turniej, aukcja i Dzień założyciela. Rozdziel wydarzenia według instancji miejsca i czasu. Gdy nastąpi konflikt, zachowaj obowiązkową część zaakceptowanego kontraktu i usuń opcjonalny udział. Jeśli to samo wydarzenie jest warunkiem kontraktu, musi pozostać częścią spotkania. Nie kasuj wspólnego wpisu kalendarza wszystkim mieszkańcom.

Deszcz może przenieść opcjonalną rozmowę z placu pod podcienia. Przy braku zgodnego miejsca wydarzenie opcjonalne może się nie odbyć. Zmiana pogody nie może po cichu przenieść obiecanego spotkania w niedostępne miejsce. Zastępcy obsługują podstawowe zakupy, sprzedaż i zwykłą tablicę. Nie dziedziczą osobistych zadań, uprawnień, cen związanych z zaufaniem ani podpisów. Dzień targowy po pięciu rozegranych kontraktach pozostaje osobnym zdarzeniem. Nie losuj go na podstawie daty.

### 7. Zachowanie i pamięć

- **Rutyna → przejście → zajęcie → rozmowa → wznowienie** to podstawowy przebieg cywila. Reakcja na wydarzenie ma określony początek, źródło i warunek zakończenia. Po przerwaniu wróć do bieżącego wykonalnego bloku. Nie odgrywaj wszystkich pominiętych zajęć z opóźnieniem.
- Przy rozpoczętej rozmowie zapisz jej uczestników, ID etapu i stan decyzji. Nie rozpoczynaj działania, które nie mieści się w dostępnym czasie. Jeśli dialog jest bezczasowy według reguł miasta, sam odczyt tekstu nie przesuwa zegara. Czas operacji pochodzi z wykonywanej czynności.
- Dla konfliktu dwóch osób przechowuj osobno ich wiedzę i zaufanie. Postać zna zdarzenie przez własne uczestnictwo, obserwację lub otrzymaną relację. Kopia pogłoski zachowuje to samo źródło. Dwie osoby powtarzające tę samą relację nie tworzą niezależnego dowodu. Niezależność potwierdza origin_id.
- Odmowa i niedotrzymana obietnica zmieniają relację wyłącznie zgodnie z regułą konkretnej decyzji. Nie odejmuj zaufania za samo przesunięcie kalendarza. Dekoracyjny rekwizyt nie podlega sprzedaży. Nagród nie przyznawaj za powtarzane kliknięcie.
- Przy zmianie dnia podmień przedawnione bloki, zachowaj tożsamość osoby, podjęte decyzje, zobowiązania i przedmioty. Zmiana terminu unieważnia wyłącznie zależny fakt. Po awarii danych nie obciążaj gracza karą. Użyj ostatniego spójnego zapisu i raportu diagnostycznego.

### 8. Dane, podgląd i testy

Zachowaj zgodność z schedules.json w §8.2. Dla każdego actor_id zapisz archetype_id, shift, blocks, event_overrides i wersję. Blok ma ID, from, to, do, at albo route, anim, wymagane ID obiektu i wariantu, źródło, priorytet, dopuszczalny rozrzut, ID spotkania i listę zależnych faktów. W zapisie przechowuj indeks dnia oraz absolutne minuty dla przedziałów przekraczających świt. Przy przewijaniu wybierz blok zawierający czas i oblicz postęp na trasie według skumulowanych sekund. Powtórka czyta zapisany ślad, nie losuje kolejnego dnia.

Widok projektanta pokazuje pełny plan, zajętość stanowisk, konflikty i przyczyny odrzucenia. Widok gracza pokazuje tylko publiczny kalendarz i poznane fakty. Pora przybliżona ma oznaczony zakres, potwierdzona źródło, nieaktualna datę ostatniej weryfikacji. Zamiast nieznanego harmonogramu wyświetl „Brak informacji”. Wskazanie zastępcy nie ujawnia prywatnej lokalizacji osoby.

**Przykład z demonstratora.** Dzień 7, ziarno 41, dojście 8 minut, rezerwacja spotkań włączona. Praczka N01 pojawia się o 07.52, zaczyna pracę o 08.00, odpoczywa od 10.45 do 11.15. O 12.52 wychodzi z P04A. Od 13.00 do 14.00 spotyka tragarza N02 w S01A. O 14.08 wraca na dziedziniec. O 16.02 kończy obowiązki i o 16.10 opuszcza scenę. W tej wersji obie osoby pomijają opcjonalny udział w festynie. Wyłączenie rezerwacji skieruje je na wydarzenie. Zmiana nie przelosowuje innych osób.

| Test | Oczekiwany wynik |
|---|---|
| 04.59, 05.00, 23.59 i 00.00 | Jeden aktywny blok. Nowy dzień tylko o 05.00. |
| Dzień 7 i zarezerwowani świadkowie | Dwa różne ID, dwa pola I22, wspólne 60 minut. |
| Jeden aktor zapisany jako obie strony S05A | Odrzucenie mimo zgodności godzin. |
| S05B po podpisie pierwszej strony | Wznowienie zachowuje podpis i termin drugiej strony. |
| Opóźnienie przejścia o minutę poza termin | Nowy wariant albo odrzucenie przed publikacją. |
| Brak przedmiotu lub stanowiska | Nie generuj fikcyjnej osoby ani kopii przedmiotu. |
| Zmiana języka, kolejności ID, ponowne wczytanie | Ten sam plan i stan. Zmiana dekoracji nie wpływa na czas. |
| Dwie mapy z różną nieznaną rutyną | Ten sam widok gracza do chwili zdobycia wiedzy. |
| Próby pełnego planu | Każde liczone podejście osobno spełnia próg 23/32 z LL-029, czas i koszt wiedzy. |

Kody diagnostyczne obejmują MISSING_ACTOR, ROLE_COLLISION, NO_SHARED_WINDOW, STATION_BUSY, UNREACHABLE, REST_CONFLICT, EVENT_CONFLICT i SEARCH_LIMIT. Raport wskazuje aktora, dzień, blok, stanowisko oraz kolidujący przedział. Nie łącz wyczerpania limitu obliczeń z dowodem braku rozwiązania.

### 9. Zakres atlasu HTML

Atlas ilustruje 36 odrębnych przykładów. Dwa wspólne spotkania to N01 z N02 oraz N13 z N14. Pozostałe osoby mają odrębne przykładowe instancje. Nie należy traktować całej listy jako obsady jednej mapy. Sterowanie obejmuje dzień, ziarno, czas przejścia 1–15 min, godzinę podglądu i włączenie rezerwacji obu par. Dane eksportowane są w minutach od 05.00. Typy bloków 0–4 oznaczają kolejno czas poza sceną, ruch, pracę, przerwę i spotkanie.

W demonstratorze osoba w dniu przypisanego wydarzenia dostaje skrócony plan. Zachowaj zwykłą godzinę spotkania, ograniczając ją do okna wydarzenia pomniejszonego o 60 minut. Przygotowanie rozpoczyna się 120 minut przed spotkaniem, zamknięcie spraw kończy 120 minut po jego początku. Przerwa trwa 15 minut. Rozrzut dotyczy początku pracy, przerwy i końca pracy. Zarezerwowane pary utrzymują zwykły rytm. Osoby przebywające już w docelowym pomieszczeniu nie dostają dodatkowego marszu.

Prototyp używa prostego losowania całkowitoliczbowego i jednej podanej długości drogi. Nie symuluje grafu kafli, pełnego tygodnia odpoczynku, pogody, dostępności usług, konfliktów całej obsady, osobistej wiedzy ani pełnego stanu gry. JSON demonstratora jest formatem poglądowym. Implementacja, walidacja w Godocie i kalibracja należą do otwartych zgłoszeń.
