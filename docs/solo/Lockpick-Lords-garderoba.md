# Garderoba i przebrania • projekt widoku solo offline v1

Gracz wybiera rolę pod konkretną scenę zlecenia. Na balu może wystąpić jako Szlachcic, ale jego strój sam w sobie nie jest zaproszeniem. W garderobie sprawdza, co potwierdza przygotowaną rolę, co rozmówca może zakwestionować i jak zmieni się prognoza po założeniu maski. Każdy wybór dotyczący skoku trafia do planera przed startem. Bez kampanii i PvP.

**Podstawa** • [katalog i limity](https://github.com/shivetay/ll/issues/34#issuecomment-7692356131), [ekonomia](https://github.com/shivetay/ll/issues/34#issuecomment-7692920805), [pomieszczenia](https://github.com/shivetay/ll/issues/34#issuecomment-7693220624), [miasto](https://github.com/shivetay/ll/issues/34#issuecomment-7693935823), [relacje](https://github.com/shivetay/ll/issues/34#issuecomment-7694288128), [dialogi](https://github.com/shivetay/ll/issues/34#issuecomment-7694729911), [karty](https://github.com/shivetay/ll/issues/17), [reputacja](https://github.com/shivetay/ll/issues/40).

Zachowujemy 15 strojów, slot Twarz, jeden aktywny slot przebrania, Przebiegłość III/V/VI, limity postaci i rozwój garderoby. **Propozycje v1 do balansu** obejmują progi Gońca i Czeladnika, opisy wizualne, zestaw dokumentów gry, obsługę drugiej roli, liczby testu społecznego, krótkie okna wydarzeń, rabat Edmunda i specjalne kroje. Dokumenty to wyłącznie fikcyjne karty zasobów świata gry.

## 1. Układ i przepływ

- Wejście z kryjówki, miejsca Twarz na karcie postaci, stroju w magazynie, wydarzenia w mieście, planera lub zakładu krawieckiego. Zachowaj ID umowy, instancję wizyty, rolę, filtr, przewinięcie i wskazaną kartę. Powrót odświeża koszt, dostępność A19 i prognozę. Zapis stroju nie przestawia automatycznie działań na osi.
- Poziomo 1280 × 720. Nagłówek z dniem, reputacją, stopniem Przebiegłości i saldem. Zakładki Stroje, Maski, Tożsamość, Dokumenty, Wygląd i Rozbudowa. Po lewej przewijana lista 30%, pośrodku 34% na sylwetkę, po prawej 36% na kartę i wycenę. Dół pokazuje role A/B i czas zmiany. Na telefonie w pionie lista → przymierzalnia → potwierdzenie. Przywracaj fokus po anulowaniu.
- Ciemny kamień, wytarty aksamit, stare lustro z mosiężnym brzegiem, światło łojówek. Każdy strój ma czytelną sylwetkę, krój, odmienny kołnierz i charakterystyczny detal. Po przymierzeniu krótki ruch fałd, po zapisaniu cichy szelest i symbol zapisu. Brak animacji nie opóźnia stanu. Próbna zmiana koloru nie pobiera złota.
- Filtry „Do zlecenia”, „Posiadane”, „Wypożyczone”, „Zablokowane”, typ sceny, reputacja i dostępność. Sortuj według zgodności z wybraną sceną, nazwy, ceny lub pozostałego czasu blokady, remisy po ID. Nie podpowiadaj ukrytych stref lub niepoznanych NPC. Stan roli, blokada i kolor mają tekst oraz ikonę. Cele min. 48 dp, przerwy 8 dp, duży tekst PL/EN i alternatywa dla gestów.
- Przymiarka i zwykła obsługa w kryjówce kosztują 0 minut świata i 0 F. Przycisk transakcji pokazuje cenę, co zostanie zastąpione, okres działania i saldo po operacji. Po potwierdzeniu wróć do tej samej karty. Wyjście z podglądu nie zmienia zapisanej konfiguracji.

## 2. Kolekcja 15 strojów

Każdy wiersz wskazuje kontekst zgodności, przykładowego rozmówcę i proponowany rekwizyt. Generator wybiera tylko role pasujące do istniejącej sceny. Rekwizyt staje się obowiązkowy wyłącznie wtedy, gdy jest to jawny warunek wydarzenia. Ceny bazowe bez H i rabatów. Najem zaokrąglony w górę, skup pełnej trwałości w dół.

| ID i strój | Wygląd | Scena • rozmówca | Dokument gry | R | Kupno / najem / skup |
|---|---|---|---|---:|---:|
| 162 Pomocnik kucharza | Fartuch z grubego lnu, wiązany czepek | Kuchnia • Kucharka | Karta uczty | 100 | 55 / 17 / 16 |
| 163 Stajenny | Brązowa kamizela i niski kaptur | Stajnia • Woźnica | Żeton stajni | 100 | 75 / 23 / 22 |
| 164 Tragarz | Krótka wełniana tunika, szeroki pas | Skład • Tragarz | Spis skrzyń | 100 | 90 / 27 / 27 |
| 165 Pielgrzym | Szara opończa z muszlą na ramieniu | Krużganki • Opiekunka kaplicy | Znak pielgrzyma | 100 | 100 / 30 / 30 |
| 166 Służący | Dwubarwna liberia i biały kołnierz | Zaplecze dworu • Ochmistrz | Lista służby | 100 | 120 / 36 / 36 |
| 167 Kupiec | Obszyty futrem kaftan i sakwa | Kantor • Kupiec hurtowy | Wpis cechu | 300 | 160 / 48 / 48 |
| 168 Muzyk | Przetarte rękawy i czapka z piórem | Festyn • Muzykant | Program występu | 100 | 150 / 45 / 45 |
| 169 Goniec | Peleryna i przewieszona torba | Poczta • Goniec | Karta posłańca | 100* | 145 / 44 / 43 |
| 170 Skryba | Atramentowy kaftan i spięte rękawy | Kancelaria • Pisarz miejski | Zlecenie odpisu | 300 | 180 / 54 / 54 |
| 171 Czeladnik | Skórzany fartuch z naszywką cechu | Pracownia • Introligator | Znak warsztatu | 300* | 175 / 53 / 52 |
| 172 Strażnik | Wełniany płaszcz z miejskim godłem | Scena służbowa • Kwatermistrz | Wpis służbowy | 700 | 280 / 84 / 84 |
| 173 Urzędnik | Ciemna toga i łańcuch urzędu | Archiwum • Archiwistka | Zgoda kancelarii | 700 | 320 / 96 / 96 |
| 174 Herold | Haftowany tabard w barwach rodu | Pawilon turniejowy • Herold | Porządek turnieju | 700 | 350 / 105 / 105 |
| 175 Szlachcic | Aksamitny płaszcz i złota zapona | Bal • Dworzanin | Zaproszenie dworskie | 1500 | 480 / 144 / 144 |
| 176 Poseł książęcy | Purpurowa szata z futrzanym brzegiem | Audiencja • Rajca | List poselski | 3000 | 650 / 195 / 195 |

Goniec 100 i Czeladnik 300 to proponowane uzupełnienia otwartych progów LL-055. W grze sprawdzaj efektywną rangę z progami utrzymania LL-040. Próg dotyczy pozyskania nowej sztuki. Utrata rangi nie kasuje własności i nie odbiera już zatwierdzonej roli w aktywnej umowie. Zwykła odzież jest dostępna od początku.

### Zakup, wypożyczenie i trwałość

- „Srebrna Igła” sprzedaje na własność. Cena = sufit z iloczynu bazy, pozostałej części po zsumowaniu rabatów do 20% i jednego mnożnika H. H 0/25/50/75 daje ×1/1,10/1,20/1,30. Garderoba od II daje 5%, Edmund przy zaufaniu 40 proponowane kolejne 5%. Skryba za 180 przy obu rabatach kosztuje 162 przy H0 oraz 195 przy H50. Rozgłos nie podnosi ceny skupu.
- Teatr wypożycza na jeden wskazany kontrakt za 30% ceny bazowej w górę. W v1 to osobna opłata usługowa. Przykład Gońca 145 × 0,30 daje 44. Wypożyczenie wygasa przy zamknięciu, porzuceniu lub wygaśnięciu umowy, po ostatnim etapie. Nie można go sprzedać, rozebrać, barwić trwale ani użyć jako dawcy wyglądu. Po wygaśnięciu pokaż brak w zapisanym zestawie. Gdy kontrakt wymaga konkretnej roli, musi istnieć dostępny wariant bezpłatny albo równorzędna droga bez przebrania.
- Zwykły skup u Miedzianka to 30% bazy × udział trwałości × dopuszczalne premie według LL-035. Najpierw zaokrąglij w dół na sztukę. Egzemplarz w użyciu, chroniony lub zarezerwowany dla zatwierdzonej wizyty nie podlega obrotowi. Nie doliczaj ceny koloru lub kroju.
- Dla strojów z trwałością proponujemy standard wyposażenia LL-035, 2 punkty za rzeczywistą wizytę, w której użyto egzemplarza, najwyżej raz na sztukę. A19 nie pobiera drugiej opłaty. Przy 1–25% stosuj osłabienie skalowalnych cech egzemplarza. Przy 0 zablokuj użycie i pokaż naprawę. Wygląd pozostaje w historii. Naprawa standardowa według [warsztatu](https://github.com/shivetay/ll/issues/35#issuecomment-7712302192). Próba, przymiarka i powtórka nie zużywają stroju.

## 3. Maski i miejsca wyposażenia

Twarz jest jednym z 12 miejsc wyposażenia. Maska, chusta, okulary i monokl wykluczają się na tym samym miejscu. Zakładka Maski pokazuje wszystkie zgodne przedmioty z magazynu i pozwala zdjąć dodatek. Osobno pozostaje slot przebrania zlecenia. Zmiana stroju nie tworzy drugiego miejsca Twarz ani drugiego kompletu statystyk.

| Pozycja | Wygląd i cena | Efekt |
|---|---|---|
| Odkryta twarz | Brak przedmiotu | Bez premii i kary domyślnej |
| 2 Chusta podróżna P | Spłowiały len, 65 | Przebranie +2 pp |
| 14 Półmaska kuglarza N | Skóra z lamówką, 180 | Wymówki +4 pp, nie podnosi bazowej wiarygodności |
| 38 Maska milczenia R | Matowa czerń, 780 | Przyrost podejrzliwości −5% względnie według LL-020, bez drugiego bonusu w teście roli |
| 48 Maska Lisa L | Rdzawy profil, nagroda mistrzowska | Przebranie +10 pp, wymówki +4 pp, czas roli +5%, dodatkowa wypowiedź przy pytaniu o rolę |

Maska kosmetyczna z zadania Lisa „Prawdziwa twarz” jest odrębnym wyglądem. Nie przyznaje statystyk Maski Lisa. Wybór okularów 26/68/79, monokla 60 albo soczewki 97 pokazuje utracone efekty poprzedniej maski i zmianę progów kompletu. Komplet Lisa daje przy 2 częściach +5 pp do wymówek, przy 4 częściach +20% czasu roli, przy 6 częściach ponowienie pierwszej nieudanej wymówki. Policz korzyść raz na właściwe zdarzenie. Limity Przebiegłości to +35 pp przebrania, +30 pp wymówki, +50% czasu roli i +40% jakości falsyfikatu.

## 4. Tożsamość w planie

Rola zawiera ID stroju i egzemplarza, nazwę sceniczną wybraną z puli świata, kontekst, powiązany dokument, zakres zgód, okres ważności i historię wypowiedzi. Gracz może zapisać zestaw bez aktywnego zlecenia, ale konkretne zaproszenia i zgody wymagają ponownego przypisania. Nie wpisuje danych rzeczywistych osób.

- Przebiegłość 0–II pozwala oglądać i kolekcjonować. Od III można zaplanować jedną tożsamość A. V otwiera fikcyjny wariant dokumentu. VI „Mistrz mistyfikacji” udostępnia drugą tożsamość B. Obie mają własne deklaracje i mogą korzystać wyłącznie z dostępnych zasobów. Dwie różne nazwy tego samego kostiumu nie tworzą dwóch ról.
- Jeden aktywny slot oznacza jeden strój na postaci. B to odwołanie planera do drugiego egzemplarza dostępnego w danej scenie. W v1 dodatkowy własny strój zajmuje jedno miejsce torby albo wymaga potwierdzonego lokalnego źródła. Nie przenoś go automatycznie z magazynu. Przy braku miejsca wskaż konflikt. Przed startem zarezerwuj obie sztuki. Strój zdjęty przy zamianie zajmuje zwolnione miejsce, a powierzony pozostaje w przypisanym zasobie sceny.
- Przygotowana rola może obowiązywać na wejściu tylko w wariancie startowym dopuszczonym przez zlecenie. W trakcie skoku A19 „Przebierz się” kosztuje 60 s, hałas 0, bez rzutu i kary F. Zmiana obowiązuje od końca kroku. Przed i po sprawdź dostępność i lokalne ograniczenia. Brak warunku przed startem pozostawia poprzedni stan. Przerwanie nie aktywuje drugiej roli ani nie duplikuje ekwipunku.
- Domyślnie rola trwa do zmiany, końca wizyty albo unieważnienia. Przy rolach czasowych licz od chwili aktywacji do wyłącznego końca. Premie wydłużają tylko miękkie okno. Przykład 20 min z +20% daje 24 min, lecz koniec wydarzenia po 18 min kończy rolę po 18 min. Tożsamość nie przedłuża audiencji, kontraktu ani terminu dokumentu.
- Przebudowa ścieżki poniżej VI zachowuje szkic B jako niespełniony. Poniżej III blokuje aktywowanie stroju. Nie usuwaj rzeczy. Planer wymaga ponownego potwierdzenia po zmianie warunków. Zatwierdzony skok używa własnej niezmiennej migawki.

## 5. Wiarygodność i rozpoznawanie przez NPC

Wiarygodność oznacza szansę przyjęcia przedstawionej roli w jednej konkretnej rozmowie. Nie jest ogólną szansą zaliczenia zlecenia, premią do wszystkich testów ani gwarancją dostępu. Najpierw sprawdź reguły sceny. Wymóg właściwego oryginału, nieobecny rozmówca, brak uprawnienia, wygaśnięcie lub jawna sprzeczność z pewnym faktem prowadzą do odpowiedniego węzła bez losowania. W przypadku nieznanego warunku pokaż „Brak danych” i możliwe źródło potwierdzenia zamiast deklarować odmowę.

**Propozycja obliczeń dla rozmowy „Udawaj”.** Licz z dokładnością do tysięcznych, a na końcu ogranicz zwykły test do 5–95%. Zaczynaj od 50%. Dodaj następujące składniki w punktach procentowych.

| Źródło | Wartość i warunek |
|---|---|
| Scena | +15 dla zgodnej roli, 0 w neutralnej, −20 przy niepasującej, jeśli dialog w ogóle dopuszcza próbę |
| Dokument | +10 za właściwy aktualny oryginał lub +5 za dopuszczony rekwizyt bazowy. Bez pasującego dokumentu 0 |
| Premie przebrania | Garderoba, Idealna kreacja, przedmioty i inne jawnie oznaczone premie, łącznie najwyżej +35 pp |
| Rozmówca | 30 − 100 × współczynnik rozpoznania NPC × mnożnik H. Proponowane profile 0,15 gość, 0,30 gospodarz, 0,50 znawca roli. Mnożnik 1 do H49, 1,25 od H50, stosowany raz |
| Pamięć | −15 za znaną nierozstrzygniętą niespójność w tej samej sprawie, raz na rozmowę. Potwierdzone wykluczenie roli rozpatrz przed rzutem |
| Pozostałe źródła | Dodaj raz aktywną formę dla uprawnionego testu i jawne modyfikatory konkretnego węzła. Bez ponownej kary H za samą ocenę roli i bez równoległego naliczania dawnego Sprytu za tę samą cechę |

Przykład Szlachcica na balu z oryginalnym zaproszeniem, garderobą V, Półmaską kuglarza i gospodarzem przy H0. Wynik 50 + 15 + 10 + 5 + 0 = **80%**. Przy H50 spada do 72,5%. Przy H0 i zapisanej sprzeczności wynosi 65%. Wymiana półmaski na Maskę Lisa daje 90% w pierwotnej sytuacji. Z Idealną kreacją 95%. Jeśli znany jest tylko przedział profilu 0,15–0,50, pokaż 60–95% przy H0 zamiast ujawniać ukryty parametr NPC.

### Przebieg spotkania

1. **Brak wspólnej historii.** Gra sprawdza, czy rozmowa potrzebuje oceny roli. Nie wykonuj nowego testu co sekundę. Klucz to osoba, wizyta, rola, sprawa i wersja istotnych dowodów. Pamięć o miejscu i pamięć o konkretnej postaci pozostają rozdzielone.
2. **Przyjęcie roli.** Pokaż „Dworzanin przyjął zaproszenie”. Zgoda obejmuje wskazaną rozmowę lub czynność. Nie odblokowuj automatycznie kolejnych scen. Ponowny odczyt zachowuje wynik.
3. **Wątpliwość.** NPC zadaje pytanie, np. „W zapisie figurujesz jako muzyk. Kogo mam zapowiedzieć?”. Plan może zawierać dozwoloną wymówkę A25, argument A26, pokazanie oryginału lub zakończenie rozmowy. Wybór pochodzi z planu, reguły B albo odruchu. Nie zatrzymuj symulacji na ręczną decyzję.
4. **Rozstrzygnięcie.** Wymówka A25 wymaga Przebiegłości II, trwa 30 s, ma bazę 50% i jedną okazję w rozmowie. Sukces zamyka tę kwestię, porażka daje odmowę i −2 zaufania raz. A26 wymaga Charyzmy III i argumentu, trwa 120 s, baza 55%, sukces +2 raz na cel, odmowa −1 raz na cel. Obie bez kary F. Dodatkowa wypowiedź Lisa nie omija wymogu oryginału. Ponowienie kompletu nie pobiera dwukrotnie tej samej kary.
5. **Rozpoznanie.** Odmowa i rozpoznanie są osobnymi wynikami. Przy potwierdzonej tożsamości zapisz zdarzenie dla konkretnego NPC i przekaż je do istniejącej symulacji LL-020. Nie uruchamiaj drugiego równoległego wskaźnika podejrzenia. Zachowaj historię obu ról. Zmiana ubrania, koloru, fryzury lub imienia nie usuwa pamięci.

Zapis pamięci niesie actor_id, ID rozmowy i sprawy, rolę, treść ustalenia, stopień pewności, źródło, czas i termin. Kopie mają ten sam origin_id. Druga osoba poznaje wiadomość dopiero po odnotowaniu przekazania. Dwaj aktorzy o tym samym archetypie nie dzielą automatycznie wiedzy. W raporcie pokaż znane przyczyny, zgody i niespójności oraz moment utraty roli, bez dopisywania graczowi ukrytych informacji.

**Konsekwencja LL-040.** Naruszenie obowiązkowego „bez śladów” przy czujności lokacji co najmniej 75 blokuje użyte przebranie w tej lokacji na 4320 minut świata. Pokaż datę wygaśnięcia i zostaw rzecz w kolekcji. Dla A/B przypisz skutek do stroju zapisanego przy zdarzeniu, bez karania nieużywanego wariantu. Stosuj raz karę 40% bazowej reputacji i +10 rozgłosu zgodnie z rozliczeniem kontraktu. Samo odrzucenie zaproszenia nie uruchamia tej kary.

## 6. Dokumenty i falsyfikaty w grze

W „Dokumentach” wybierz rolę, a następnie kartę powiązaną z kontraktem. Karta pokazuje fikcyjną nazwę, ID źródła, ikonę frakcji, rodzaj, kontekst sceny, termin i znane zastosowania. Proponowane nazwy dokumentów w tabeli strojów są typami kart kontraktu. Nie twórz 15 nowych przedmiotów handlowych. Zaproszenie dworskie zachowuje katalogowe ID 138 i bazę 100, a Przybornik pisarza 126 pozostaje narzędziem akcji dokumentowej.

| Typ | Pozyskanie | Zastosowanie |
|---|---|---|
| Oryginał | Przedmiot powierzony, jawna oferta lub nagroda sceny | Zgodny z rolą i wersją może spełnić warunek oryginału i dać +10 pp przy teście, jeśli ten jest nadal wymagany |
| Odpis | Odczyt lub dozwolona karta A31 | Informacja o zapisie. Nie daje praw właściciela ani nowego niezależnego źródła |
| Falsyfikat gry | Przebiegłość V i karta roli dopuszczona przez kontrakt | Umowny rekwizyt oznaczony jako nieoryginalny. +5 pp tylko w scenach dopuszczających ten typ |
| Nieważny | Minął termin, zmieniła się wersja albo zakończono umowę | Wpis do archiwum, bez aktywnej premii. Brak automatycznej zamiany na aktualny |

**Przygotowanie.** Gracz wybiera z zamkniętego katalogu fikcyjnych kart, np. „Zlecenie odpisu”. Przed potwierdzeniem widzi koszt jednej jednostki Atramentu 188 i jednego Pergaminu 189 o łącznej bazie 15, zgodną rolę, termin oraz przewidywany efekt. Wariant podstawowy kosztuje 0 dodatkowego złota. Po zapisaniu gry otrzymuje wirtualny znacznik przypisany do roli i kontraktu. Jeden czynny dokument na rolę, bez sprzedaży, odzysku, kopiowania premii lub podmiany wymaganej nagrody. Nie wykorzystuj prawdziwych danych osobowych ani plików dokumentów.

Dla rekwizytu proponujemy wartość 5 pp × (1 + premia jakości do 40%), zatem maksymalnie 7 pp. Dwustronny dublet 94 z +8% daje 5,4 pp. Nie dodawaj jednocześnie oryginału i rekwizytu. Jakość nie zmienia rodzaju dokumentu. Ważność rekwizytu domyślnie do następnego świtu o 05.00 lub końca właściwej sceny, wersji albo umowy, zależnie od tego, co nastąpi wcześniej. Oryginał stosuje własny termin jawny na karcie. Ostrzeż, jeśli A19 skończy się po terminie. Nie odnawiaj przez odczyt, zmianę stroju ani ponowne otwarcie makiety. Gdy kontrakt wymaga prawdziwego dowodu, generator zapewnia osiągalne źródło bez Przebiegłości V.

## 7. Personalizacja i pracownia krawiecka

- Od I dostępne są przymierzalnia, paleta posiadanych barw, podgląd maski i zapis wyglądu w istniejących konfiguracjach postaci. Kolory startowe w makiecie to karmin, patyna, indygo, ochra, śliwka i popiół. Docelowo oddziel kolor tkaniny, obszycie i wzór. Utrzymaj różnicę między portretem bazowym, warstwą kosmetyczną i sylwetką wynikającą z roli.
- Pola farbuje za 25, Isabella zmienia wygląd za 100. Wzory kosmetyczne kosztują 150–500, zamówienia specjalne 250–1000. Podgląd bezpłatny. Wybór już zapisanego wyglądu nie pobiera pieniędzy. Przy zatwierdzeniu pokaż wersję przed i po, dokładny koszt oraz przywilej, który zostanie zużyty. Jeśli bezpłatna przysługa jest dostępna, proponuj jej użycie z potwierdzeniem.
- Przenoszenie wyglądu wyłącznie między zgodnymi typami posiadanych przedmiotów. Maska → maska, płaszcz → płaszcz, przebranie → przebranie. Zachowaj ID i statystyki odbiorcy, trwałość, wymagania, blokady, cenę skupu, skład kompletu, rolę i pamięć NPC. Na przykład Skryba w kroju Szlachcica pozostaje Skrybą. Wyświetl obok siebie „Strój • Skryba” oraz „Krój • Szlachcic”. Nie kopiuj uprawnień, unikalnych odpowiedzi ani premii dawcy.
- Zapis wyglądu przechowuje identyfikatory warstw, odcienie oraz wzór, bez kopiowania egzemplarzy. Wykorzystaj 5 podstawowych konfiguracji, do 10 według rozwoju kryjówki, bez drugiego równoległego limitu. Brakująca rzecz zostawia wskazaną lukę. Wycofanie przed zakupem cofa próbne kolory. Zapisany wygląd pozostaje do następnej zaakceptowanej zmiany.
- Edmund przy 20 zaufania udostępnia barwy, 40 zniżkę, 60 specjalne kroje, 80 jedną darmową zmianę koloru na dzień, 100 wyglądy ekskluzywne. Zadania „Kolor doskonały”, „Skradzione wzory” i „Królewski pokaz” pojawiają się przy 20/60/90. Strój Nocnego Arystokraty to nagroda kosmetyczna. Nie zastępuje wymagań Szlachcica lub Posła.

### Specjalne kroje od IV

Proponowana pierwsza pula to trzy projekty wytwarzane na własnym stroju bazowym. Nie zmieniają jego roli ani rzadkości i nie tworzą drugiej sztuki handlowej. Wymagają poznanego wzoru u Isabelli lub Edmunda. Raz poznany i uszyty wariant można ponownie wybrać jako własny wygląd. Zasoby pobieraj zgodnie z magazynem i warsztatem, bez wydawania chronionych materiałów.

| Projekt | Podstawa | Dodatki | Opłata / koszt z materiałami | Rezultat |
|---|---|---|---:|---|
| Muzyk wieczornego festynu | Muzyk | 2 Len, 1 Barwnik indygo | 40 / 64 | Kontrastowy rękaw i ozdobna wstęga |
| Archiwista z Ravengradu | Urzędnik | 2 Aksamit, 1 Srebro | 90 / 170 | Haft na mankiecie i łańcuch |
| Gość Nocy Księżyca | Szlachcic | 3 Jedwab, 1 Złota nić, 1 Nić cieni | 150 / 301 | Księżycowe obszycie peleryny |

Kwoty nie obejmują pozyskania bazowego stroju i wzoru. Zwykłe zamówienie w mieście ma oddzielną wycenę. Zachowaj podstawowe 30 planów z LL-055, a kroje oznacz osobnymi kluczami rozszerzenia.

## 8. Rozbudowa garderoby

| Poziom | Koszt kroku / suma | Budowa w zleceniach | Premia i wygląd |
|---|---:|---:|---|
| I Wieszak z ubraniami | 300 / 300 | 0 | Organizacja kolekcji, drewniany wieszak i lustro |
| II Szafa aktora | 650 / 950 | 0 | −5% do zakupu przebrań, zamykane skrzynie |
| III Garderoba dworska | 1400 / 2350 | 1 | +3 pp przebrania, podest i druga kotara |
| IV Pracownia krawiecka | 3000 / 5350 | 2 | Specjalne kroje, stół i zestaw próbek, zachowuje +3 pp |
| V Teatr tysiąca twarzy | 6000 / 11 350 | 3 | +5 pp zamiast +3, gablota masek, Idealna kreacja |

Garderoba od siedziby III. Poziom nie może przekroczyć siedziby. Zakup następnego stopnia wymaga salda i dla budowy czasowej wolnego miejsca w kolejce. W trakcie prac dotychczasowe stanowiska działają. Zamknięcie rzeczywiście rozegranego kontraktu daje jeden krok, także przy porażce. Przejście dnia, podgląd i etap pośredni nie przesuwają prac. Jeden zakup nie zamawia kolejnych poziomów. Brak pomieszczenia nie odbiera podstawowej obsługi stroju w magazynie ani darmowej roli wymaganej przez scenę.

**Idealna kreacja.** Od V raz na dzień świata wybierz dostępny strój i aktywny kontrakt. +5 pp do wiarygodności społecznej tej roli w granicach limitu +35 pp, przez wskazane zlecenie, również na jego kolejnych etapach. Zapisuj ID kontraktu, egzemplarz i dzień przygotowania. Po świcie nie powielaj już aktywnego przygotowania. W v1 najwyżej jedno aktywne przygotowanie na profil. Zakończenie, anulowanie, wygaśnięcie zlecenia albo utrata dostępu do stroju kończy efekt. Nie przywracaj użycia tego samego dnia przy rezygnacji. Premia nie zmienia terminu dokumentu, ważności zaproszenia ani pamięci.

## 9. Zapis i sprawdzenie gry

Zapisuj oddzielnie ID katalogu, egzemplarz, własność, termin najmu, trwałość, warstwy wyglądu, twarz, obie role, stan dokumentów, bieżącą tożsamość, zegar zmiany, historię rozmów, wynik testu, lokalne blokady i przywileje. Przed zakupem, przygotowaniem, zmianą wyglądu i startem wizyty porównaj rewizje salda, stroju, terminu, relacji i umowy. Po zmianie warunków pokaż różnicę oraz wymagaj ponownej zgody. Operacje zapisuj raz z identyfikatorem i paragonem. Migracja dawnego pojedynczego stroju tworzy rolę A i pustą B. Nie usuwaj niedostępnych rzeczy.

| Test | Oczekiwany wynik |
|---|---|
| GD01 | 15 unikalnych strojów, ceny, rangi, zakup i najem. Brak domyślnej blokady wymaganego kontraktu. |
| GD02 | Maski zastępują inne dodatki twarzy. Wygląd maski kosmetycznej nie przyznaje statystyk 48. |
| GD03 | Przebiegłość II/III/V/VI rozdziela podgląd, pierwszą rolę, rekwizyt i drugą rolę. Jeden aktywny slot i poprawne miejsce stroju B. |
| GD04 | A19 przed 60. sekundą nie zmienia roli, na końcu aktywuje ją raz. Sprawdź przerwanie i utratę ważności. |
| GD05 | Bal z oryginałem daje 80%. H50 daje 72,5%, sprzeczność przy H0 daje 65%. W pełni wzmocniony wariant nie przekracza 95%. |
| GD06 | Ta sama rozmowa nie losuje się ponownie. Zmiana stroju nie kasuje pamięci. Dwóch NPC tego samego typu nie dzieli automatycznie ustaleń. |
| GD07 | Fałszywy dokument nie spełnia wymogu oryginału. Po świcie znika jego premia. Próba i anulowanie nie pobierają składników. |
| GD08 | Przefarbowanie i zmiana kroju zachowują rolę i cenę. Darmowa usługa Edmunda odnawia się o 05.00. |
| GD09 | Przy obowiązkowym „bez śladów” i czujności 74/75 sprawdź próg blokady, zakres lokacji, czas 4320 minut i pozostawienie egzemplarza. |
| GD10 | Idealna kreacja raz dziennie i na jedno zlecenie. Etapy, wznowienie i powtórka nie dublują premii. |
| GD11 | Koszt rozwoju 11 350. W trakcie prac zachowaj poprzedni poziom. Awaria zapisu nie podwaja transakcji, najmu, opłat ani materiałów. |
| GD12 | Telefon poziomo, duży tekst PL/EN, nazwy kolorów, czytnik, przywracanie fokusu, podgląd bez ruchu i obsługa bez przeciągania. |

**Zakres makiety.** Profil testowy ma reputację 1600, zniżki garderoby i Edmunda, dostępną przysługę Poli i przykładową scenę balu z dokumentem do świtu. Wszystkie cztery maski są dostępne do przymiarki. Wybierz zakładkę Tożsamość i zmień scenę, profil rozmówcy albo wpis o sprzeczności. Próba dialogu używa stałego rzutu 72. Podgląd A/B nie wykonuje skoku. Dolne przyciski testowe pozwalają zmieniać H, stopień ścieżki, dzień i symulować budowę IV → V. Makieta upraszcza wygląd części strojów, zasoby, własność masek, kalendarz i stan NPC. Brak trwałego zapisu, wykonania A19, pełnej produkcji krawieckiej, integracji z Godot i testu fizycznego telefonu. Odświeżenie resetuje profil. GD01–12 to kryteria przyszłego odbioru.
