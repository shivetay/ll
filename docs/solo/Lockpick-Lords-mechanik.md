# Pracownia mechanika • solo offline • projekt widoku v1

Gracz wraca z targu z dwoma kandydatami na łup. Ma jedno wolne miejsce w torbie. Może wydać 80 złota na wagę, poświęcić materiały warte 46 i dopłacić 12 za montaż albo zachować miejsce dla łupu i polegać na dotychczasowym rozpoznaniu. Waga pozwoli porównać znane przedmioty przed wyborem. Nie ujawni zawartości zamkniętego pojemnika.

**Podstawa projektu.** [Rozwój pomieszczeń](https://github.com/shivetay/ll/issues/34#issuecomment-7693220624), [ekwipunek](https://github.com/shivetay/ll/issues/34#issuecomment-7692356131), [ekonomia](https://github.com/shivetay/ll/issues/34#issuecomment-7692920805), [warsztat i magazyn](https://github.com/shivetay/ll/issues/35), [karty](https://github.com/shivetay/ll/issues/39). Zachowujemy ID produktów, ceny bazowe, budżet pomieszczenia, progi premii i cztery typy prototypu. Receptury MK, ścieżki zdobycia, nakłady, kalibracja, przykładowy test cechowy i wartości prototypów to propozycje do kalibracji. Pracownia jest dobrowolna. Po samouczku działa w niezależnych zleceniach bez kampanii i PvP.

## 1. Od wejścia do powrotu do planu

- W kryjówce wybierz stół z wiszącą wagą. Magazyn otwiera kartę egzemplarza, biblioteka konkretny schemat, planer brakujący produkt wraz z wariantem A lub B. Zachowaj źródło, filtr i zaznaczenie. Otwarcie nie zmienia czasu, torby ani planu.
- Poziomo 1280 × 720. Nagłówek pokazuje poziom siedziby i stołu, efektywne premie oraz złoto. Lewa kolumna zawiera osiem kart z ikoną, poziomem i stanem znajomości. Pośrodku duży rysunek techniczny na ciemnej, przetartej karcie z siatką pomiarową. Prawa kolumna pokazuje wycenę, materiały przed i po, przyczynę blokady lub potwierdzenie. Na dole wynik, dostęp do magazynu i powrót do planu.
- **Montaż** zestawia własne zasoby z ceną zakupu. **Mechanizmy** rozwijają koszt podzespołów. **Schematy** pokazują źródła wiedzy i zwrot. **Kalibracja** porównuje maksimum wybranego egzemplarza. **Prototyp** wybiera efekt i zgodną kartę. **Rozbudowa** porównuje stopnie, kolejkę i liczbę pozostałych zleceń.
- W wersji docelowej filtry „Do planu”, „Mogę wykonać”, „Brak planu” i „Do naprawy”. Sortowanie po potrzebie, oszczędności lub nazwie z remisem po ID. Kliknięcie materiału pokazuje dostępne źródła, ilości zarezerwowane i powód ochrony. Przy braku wyboru narzędzia pokaż trzy początkowe plany i przejście do dostawcy.
- Oprawa w ciemnym drewnie, spatynowanej miedzi i oliwkowym szkle. Światło pada z lewej. Na poziomach dochodzą szuflady, imadło, półka optyczna, precyzyjny licznik i zegar. Po udanym zapisie szale wracają do równowagi przez 350 ms, słychać cichy stuk mosiądzu. Ograniczony ruch zastępuje efekt statycznym znakiem. Dźwięki interfejsu nie generują zdarzeń skoku.
- Telefon pionowo prowadzi przez listę, kartę i potwierdzenie. Cele 48 dp, przerwy 8 dp, tekst PL/EN, nazwy przy ikonach, czytnik odczytuje „Mosiądz, potrzeba 2, masz 12, zostanie 10”. Duża czcionka przewija kartę. Anulowanie przywraca fokus. Wszystkie funkcje dostępne bez przeciągania.

## 2. Mechanizmy i materiały

Podzespół to grupa pozycji w kosztorysie jednej sztuki. Nie trafia osobno do plecaka, handlu ani odzysku. Rozwinięcie receptury sumuje ilości według ID, uwzględnia powtórzenia i pokazuje pełny wykaz przed opłatą.

| Kod | Wygląd i rola | Zawartość | Wartość |
|---|---|---|---:|
| A • Rama | Dębowa listwa z miedzianym narożnikiem. Podstawa narzędzia | 2 drewna + 1 miedź | 18 |
| B • Optyka | Zielonkawe szkło w mosiężnej oprawie. Odczyt wskazań | 2 szkła + 1 mosiądz | 18 |
| C • Regulator | Ciemne koło z jasnym indeksem. Powtarzalny ruch | 1 stal + 2 mosiądze | 34 |

| ID | Materiał | Baza | Przykładowe zastosowanie |
|---|---|---:|---|
| 177 | Len | 6 | Zestaw krawiecki i kalibracja I |
| 179 | Skóra | 12 | Kalibracja II |
| 181 | Drewno | 5 | Rama i rezerwa |
| 184 | Szkło | 4 | Optyka i precyzja |
| 185 | Miedź | 8 | Rama i osłona |
| 186 | Mosiądz | 10 | Optyka, regulator i tempo |
| 187 | Stal | 14 | Regulator i cyrkiel |
| 188 | Atrament | 9 | Przybornik |
| 189 | Pergamin | 6 | Przybornik i szkicownik |
| 192 | Srebro | 30 | Cyrkiel |
| 193 | Kryształ | 35 | Luneta |

Drewno, miedź, len i pozostałe podstawy pochodzą z dostępnych ofert miasta, nagród i demontażu. Dla srebra oraz kryształu przewidzieć odnawialną nagrodę cechową solo niezależną od Kruczej Giełdy. Pokaż wyłącznie dostępne źródła z aktywnego katalogu. Zasoby o cenie bazowej zero nie mogą zastępować innego materiału. Warsztat i laboratorium korzystają z tych samych stanów magazynowych.

## 3. Księga ośmiu schematów

MK01–08 to osobny zbiór wiedzy. Nie nadpisuje 30 planów 201–230 ani 250 istniejących ID. Każdy montaż tworzy jeden egzemplarz +0 przy pełnym stanie, bez losowania jakości, bez dodatkowej porcji, za 0 minut i 0 zmęczenia. Cena planu jest jednorazowa. Zwrot w sztukach zaokrąglamy w górę przy cenach bazowych. Zero oznacza plan startowy.

| Plan → ID | Urządzenie | Stół | Skład | Materiały + opłata | Sklep / oszczędność | Plan / zwrot |
|---|---|---|---|---:|---:|---:|
| MK01 → 124 | Przenośna waga | I | AB + 1×Mosiądz | 46 + 12 = 58 | 80 / 22 | 0 / 0 |
| MK02 → 119 | Lupa | I | B + 1×Drewno, 1×Miedź | 31 + 14 = 45 | 65 / 20 | 0 / 0 |
| MK03 → 121 | Szkicownik | I | A + 2×Pergamin | 30 + 6 = 36 | 50 / 14 | 0 / 0 |
| MK04 → 120 | Zestaw krawiecki | II | AC + 2×Len | 64 + 12 = 76 | 105 / 29 | 90 / 4 |
| MK05 → 126 | Przybornik pisarza | II | AC + 2×Atrament, 3×Pergamin | 88 + 28 = 116 | 165 / 49 | 140 / 3 |
| MK06 → 123 | Zestaw techniczny | III | ACC + 2×Miedź | 102 + 24 = 126 | 180 / 54 | 160 / 3 |
| MK07 → 127 | Cyrkiel kartografa | III | BC + 1×Stal, 2×Srebro | 126 + 30 = 156 | 220 / 64 | 190 / 3 |
| MK08 → 125 | Luneta kupiecka | IV | ABC + 3×Szkło, 2×Mosiądz, 1×Kryształ | 137 + 40 = 177 | 250 / 73 | 220 / 4 |

**Przykład.** MK01 zawiera 2 drewna, 2 szkła, miedź i 2 mosiądze. Przy 12 sztukach każdego materiału zostaje odpowiednio 10, 10, 11 i 10. Saldo 8350 spada do 8338. MK08 wymaga pięciu szkieł i pięciu mosiądzów. Przy bazie 250 i koszcie 177 plan za 220 zwraca się przy czwartej lunecie, bo trzy oszczędzają 219.

**Źródła.** I wpisuje do księgi MK01–03 raz. Od II dostawca cechu oferuje MK04–05, od III MK06–07, od IV MK08. Alternatywą jest darmowy wybór jednego nieznanego planu dostępnego poziomu po trzech zakończonych sukcesem zleceniach z tagiem cechu. Licznik zeruje się przy odbiorze, zatrzymuje na 3 i nie przepada przy braku planu. Krucza Giełda może oferować te same plany po swoim odblokowaniu. Biblioteka pokazuje posiadane i brakujące wpisy. Zakup, nagroda i odczyt tego samego ID dają jeden wpis. Sprawdź duplikat ponownie przed opłatą. Odczytanie znalezionego schematu wcześniej jest dozwolone, montaż czeka na właściwy stół.

## 4. Urządzenia w grze

- **MK01 • Przenośna waga • A13 · Zabierz łup.** Porównuje masę dwóch znanych łupów i pokazuje zapas udźwigu po wyborze jednego z nich. Przed akceptacją pokaż oba wyniki i ostrzeżenie o przeciążeniu. Cofnięcie podglądu nie zmienia łupu.
- **MK02 • Lupa • A27 · Porównaj wzór.** Powiększa jawny znak. Pozwala zestawić go ze wzorem z holu bez zmiany premii karty. Wytarta rękojeść i pęcherzyk szkła. A27 dalej zajmuje 10 minut i daje jedną premię +20 pp dla tej teczki.
- **MK03 • Szkicownik • A32 · Obserwuj zdarzenie.** Przypina do mapy jeden poznany fakt z datą wygaśnięcia i źródłem. Notes w skórze. Usunięcie pinezki nie usuwa wiedzy. Obserwacja daje najwyżej trzy fakty.
- **MK04 • Zestaw krawiecki • A19 · Przebierz się.** Pozwala zapisać wariant barwy dla posiadanego stroju w podglądzie planu. Rola pozostaje ta sama. Szpula w kasetce. Stałe barwienie pozostaje usługą garderoby. Obowiązują warunki A19.
- **MK05 • Przybornik pisarza • A31 · Wykonaj odpis.** Oznacza odpis nazwą teczki i spina go z wpisem w raporcie. Wciąż wymaga arkusza i zgody. Pióro i kałamarz. Odpis nie zastępuje oryginału, czas bazowy 12 minut.
- **MK06 • Zestaw techniczny • Test cechowy · Mechanizmy.** Na oznaczonym stanowisku cechu umożliwia opcjonalny test dopasowania kół modelu zegara. Dwa znaczniki na tarczy. Na dobrowolnym stanowisku pokazowym wydaj 60 s i jedno z dwóch użyć na wizytę, wykonaj test 60% + 3 pp za stopień Mechanizmów, maks. 95%. Sukces dodaje podpisany szkic dekoracyjny do kroniki raz na model. Porażka daje wskazówkę. Próba wymaga kolejnego użycia. Zero złota i XP za powtórki.
- **MK07 • Cyrkiel kartografa • A34 · Przeczytaj plan.** Porównuje długości dwóch odkrytych tras na planie. Luki w pomiarze pozostają oznaczone. Mosiężne ramiona. Odczyt planu trwa 30 minut. Pomiar nie odsłania nowych przejść.
- **MK08 • Luneta kupiecka • A32 · Obserwuj zdarzenie.** Na oznaczonym punkcie widokowym pozwala wybrać dalszy, już znany temat obserwacji. Zielone soczewki i skórzana tuleja. Zachowaj okna 30–180 minut co 15 minut, ten sam limit faktów i wymagany punkt obserwacji.

Karta korzysta z narzędzia po jawnym wyborze. Zwykła czynność zachowuje dotychczasowy koszt i wymagania. Waga, lupa, przybornik i cyrkiel zużywają odpowiednio 2, 2, 3 i 2 punkty za rozliczoną czynność. Szkicownik i luneta po 2 za zakończoną obserwację, zestaw techniczny 4 za próbę. Podgląd krawiecki jest darmowy, zastosowanie wariantu przy wykonaniu A19 kosztuje 2. Przy braku rozliczenia nie zużywaj nic. Dla A32 wybierz jeden dodatek. Narzędzie zajmuje jedno miejsce. Wymagany przedmiot scenariusza musi mieć bezpłatną drogę zdobycia lub równoważny wariant bez pracowni.

## 5. Kalibracja, trwałość i serwis

Narzędzia 119–121 i 123–127 nie mają katalogowej rzadkości sprzętu. Proponujemy osobne pole kalibracji 0–2. Kalibracja dotyczy jednej sztuki. Nie zwiększa parametrów karty, liczby miejsc ani ceny skupu. Nie łączy się z drzewkiem +1…+10 ubrań. Obce, wynajęte, zablokowane i niesprawne egzemplarze są wyłączone. Stan 0 kieruje do naprawy.

| Krok | Pracownia | Materiały | Złoto | Razem | Efekt łączny |
|---|---|---|---:|---:|---|
| 0 → 1 | II | 1 len | 40 | 46 | +5 pp do maksymalnej trwałości |
| 1 → 2 | III | 2 skóry | 80 | 104 | +10 pp do maksymalnej trwałości |

- Baza 100. Dodaj do siebie premię pracowni, kalibracji i aktywnych bonusów wyposażenia z kompletem Zegarmistrza. Górna granica +60%. Pracownia IV i kalibracja 2 dają 130. Zmiana maksimum zachowuje dokładną proporcję stanu. Przechowuj ułamek w postaci wymiernej, zaokrąglaj w dół tylko na ekranie, przy dodatnim stanie pokaż minimum 1. Stan 60/120 przechodzi w 65/130. Wielokrotne zdejmowanie pasa nie naprawia rzeczy.
- Od 1 do 25% oznacz ostrzeżenie. Osłabienie premii liczbowych obsługuje wspólny system sprzętu. Funkcja narzędzia pozostaje do 0. Jeżeli pozostał 1 punkt, wolno zakończyć jedną rozpoczętą czynność, potem stan wynosi 0. Pierwszą bezpłatną interakcję techniczną kompletu rozlicz przed osłoną.
- Naprawę prowadzi zwykły warsztat. Cena do pełna to sufit z iloczynu bazy sklepowej, 20%, brakującej części stanu i mnożnika warsztatu. Waga 65/130 przy warsztacie IV kosztuje 6 złota. Kalibracja pozostaje. Premia napraw i zniżka warsztatu V na ulepszenia sprzętu nie zmieniają opłaty mechanika.
- Przy demontażu w warsztacie III+ użyj rozwiniętej receptury bez dodatków z kalibracji i prototypu. Odzysk 40% + premia pracowni + aktywny Pas rzemieślnika, maks. 60%. Zaokrąglaj w dół osobno dla każdego materiału i sztuki. Waga przy 45% nie daje nic, więc zablokuj demontaż. Przy 50% daje 1 drewno, 1 szkło i 1 mosiądz. Brak zwrotu opłat.
- Skup narzędzia według LL-035 wynosi 30% bazy × udział stanu × uprawnione premie. Zaokrąglij w dół. Produkcja własna ma dodatkowy limit 40% faktycznie poniesionych kosztów wejść i montażu w dół. Przy pełnej wadze bez premii, kupionych materiałach za 46 i opłacie 12 limit to 23, przy znalezionych materiałach i samej opłacie 12 limit to 4. Dziedzicz koszt pochodzenia partii, wyklucz darmowy obrót.

## 6. Prototyp zegarmistrza

Pracownia V pozwala przygotować jeden efekt na jedną własną sprawną sztukę na najbliższy skok. Pokaż kartę, stan przed i po, wariant A/B i koszt. Szacunek jest darmowy. Potwierdzenie pobiera składniki i opłatę, przypisuje efekt do ID sztuki. Przed startem pozwól zrezygnować z pełnym zwrotem oryginalnych partii i opłaty w jednej transakcji. Zablokuj sprzedaż i demontaż do odpięcia. W razie braku miejsca zachowaj rezerwację do czasu zwolnienia miejsca. Nie pozwól wystartować bez przypisanego narzędzia, dopóki gracz nie zdecyduje o odpięciu.

| Tryb | Wejście + opłata | Zgodność i działanie |
|---|---|---|
| Osłona | 1 miedź + 6 = 14 | Wszystkie osiem. Pula 10 punktów przyjmuje zużycie przed narzędziem. Nie zwiększa maksimum, wartości ani stanu po powrocie. |
| Tempo | 1 mosiądz + 8 = 18 | Lupa, przybornik, zestaw techniczny i cyrkiel. Pierwsza zgodna akcja krótsza o 10%. A31 z 720 do 648 s. Łączna redukcja maks. 40%, zaokrąglenie w górę do sekundy. |
| Precyzja | 2 szkła + 10 = 18 | Zestaw techniczny, pierwszy rzeczywisty rzut cechowy +5 pp. Przy III wzrost z 69 do 74%. Nie nadaje rzutu czynności automatycznej. |
| Rezerwa | 2 drewna + 8 = 18 | Zestaw techniczny otrzymuje trzecią próbę w ramach twardego limitu 3 na wizytę. Przy istniejących 3 odrzuć zakup. Próba nadal zużywa trwałość. |

Po starcie oba warianty korzystają z jednej puli. Przejście na B nie odnawia premii. Zakończenie wizyty, także niepowodzenie, usuwa resztę bez zwrotu. Następny etap kontraktu to odrębna wizyta. Podgląd, zapis, wznowienie, próba i powtórka nie wykonują operacji ekonomicznej. W raporcie pokaż źródło premii, numer zdarzenia, wykorzystane punkty i koszt ewentualnej naprawy. Gdy prognoza osiągnęła limit, pokaż zmianę 0 i zablokuj zakup bez efektu.

## 7. Rozbudowa i integracje

| Poziom | Koszt / suma | Zlecenia | Trwałość / odzysk | Odblokowanie |
|---|---:|---:|---|---|
| I Stół konstruktora | 350 / 350 | 0 | 0 / 0 | MK01–03 |
| II Pracownia czeladnika | 700 / 1050 | 0 | +10% / 0 | MK04–05, pierwsza kalibracja |
| III Pracownia inżyniera | 1600 / 2650 | 1 | +10% / +5 pp | MK06–07, druga kalibracja |
| IV Warsztat precyzyjny | 3500 / 6150 | 2 | +20% / +5 pp | MK08, podgląd porównawczy |
| V Pracownia zegarmistrza | 7000 / 13 150 | 3 | +30% / +10 pp | Jeden prototyp |

Od siedziby III, maksymalnie do poziomu siedziby. Kupuj po jednym kroku. Wymagaj wolnego miejsca w kolejce dla prac czasowych. Płatność raz na początku, podczas prac obowiązuje poprzedni stopień. Premie czytaj wprost z nowego wiersza. Zamknięcie rozegranego kontraktu daje jeden postęp także przy porażce. Przejście dnia, sam etap, porzucenie bez rozegrania i upływ terminu nie dają postępu.

**Zapis.** Wersjonuj katalog MK, poznane ID, licznik cechu, egzemplarz, kalibrację, stan, pochodzenie składników, rezerwację prototypu, kolejkę oraz rozliczone identyfikatory operacji. Po potwierdzeniu ponownie sprawdź wersję wyceny, wiedzę, poziom, wolne ilości, złoto, blokady oraz miejsce na wynik. Zużyj najstarsze zwolnione partie z remisem po ID. Jednym zapisem rozlicz wejścia, wynik, saldo i pokwitowanie, potem animację. Powtórzenie ID oddaje pokwitowanie. Przy awarii zachowaj pełny stan sprzed lub po transakcji. W migracji nie zmieniaj ID produktów ani znanych planów 201–230. Starszym sztukom bez kalibracji przypisz 0 i zachowaj procent sprawności. Wycofaną definicję zabezpiecz do odzyskania.

## 8. Odbiór

| ID | Oczekiwany wynik |
|---|---|
| MK-T01 | Osiem unikalnych planów i zgodnych cen. Rozwinięcie ACC liczy regulator dwukrotnie. |
| MK-T02 | MK01 pobiera 12 i odpowiednie materiały. Brak jednego mosiądzu, pełny magazyn i anulowanie zachowują stan. |
| MK-T03 | Wiedza z biblioteki blokuje ponowną opłatę. Wcześniejsza nauka MK08 wymaga IV do produkcji. |
| MK-T04 | Weryfikacja 219/220, limitów skupu 23/4 i odzysku wagi przy 45/50%. |
| MK-T05 | 60/120 → 65/130, zmiana ekwipunku w obie strony bez zysku, kontrola stanu 0 i pułapu +60%. |
| MK-T06 | Przejście na B, wznowienie i powtórka nie dublują premii prototypu. Odpięcie przed startem zwraca raz. |
| MK-T07 | Test czterech trybów, osłony po premii kompletu, 648 s, 74% i limitu 3. |
| MK-T08 | Obserwacja nie wyświetla niepoznanych faktów. Karta bez dodatku zachowuje koszt i czas. |
| MK-T09 | Rozbudowa od III siedziby, 13 150 złota, 6 zamknięć, bez przyspieszenia przez etapy i próby. |
| MK-T10 | Awaria przed i po zapisie, brak podwójnego pobrania, zachowanie danych po migracji. |
| MK-T11 | Na telefonie sprawdź PL/EN, duży tekst, obsługę czytnikiem, fokus i ograniczenie ruchu. |

**Granice demonstratora.** HTML uruchamia profil z siedzibą V, pracownią IV, 8350 złota, sześcioma poznanymi schematami i dwiema sztukami narzędzi. Można kupować plany, montować, kalibrować pierwszy egzemplarz typu, rozbudować stół do V i przypisać prototyp. Przycisk testowy symuluje koniec wizyty i kontraktu równocześnie. Odświeżenie resetuje profil. Docelowe filtry, odpinanie z refundacją, wybór kopii, efekty w symulacji, handel, rzeczywiste limity magazynu, trwały zapis, integracja Godot i testy na fizycznym telefonie pozostają do implementacji. MK-T01–11 są kryteriami odbioru gry.
