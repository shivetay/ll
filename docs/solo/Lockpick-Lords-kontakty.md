# Priorytet 3 • kontakty i życie Ravengradu • widoki 19–27

Projekt interfejsu solo po jednym zadaniu szkoleniowym. Od kryjówki gracz sam wybiera sprawy, może pominąć kontakty i nadal brać zwykłe zlecenia. Brak kampanii, PvP, serwera poczty i czasu telefonu. Punkt odniesienia stanowią [relacje](https://github.com/shivetay/ll/issues/33#issuecomment-7694287505), [miasto](https://github.com/shivetay/ll/issues/36#issuecomment-7693933855) i [czas świata](Lockpick-Lords-czas-solo.md). Terminy przykładu, ceny dowodów, konsekwencje obietnic i parametry próbne poniżej są propozycją do kalibracji.

Pobierz [samodzielną makietę HTML](Lockpick-Lords-kontakty.html) i otwórz lokalnie. Menu przenosi stan między ekranami. Osobne adresy z numerem dają niezależne przykłady startowe. Reset przywraca dzień 6 o 09:00 i księgę. Zapis działa tylko w sesji karty, jeśli przeglądarka na to pozwala.

| Widok | Co można sprawdzić | Obraz 1280 × 720 |
|---|---|---|
| [19 · Księga kontaktów](Lockpick-Lords-kontakty.html#19) | Znajdź osobę i oznacz gwiazdką | [PNG](Lockpick-Lords-kontakty-19.png) |
| [20 · Profil NPC](Lockpick-Lords-kontakty.html#20) | Sprawdź cenę i powód zmiany | [PNG](Lockpick-Lords-kontakty-20.png) |
| [21 · Rozmowa z NPC](Lockpick-Lords-kontakty.html#21) | Porównaj trzy próby | [PNG](Lockpick-Lords-kontakty-21.png) |
| [22 · Wręczanie prezentów](Lockpick-Lords-kontakty.html#22) | Oceń koszt kolejnego daru | [PNG](Lockpick-Lords-kontakty-22.png) |
| [23 · Zadania osobiste](Lockpick-Lords-kontakty.html#23) | Wybierz zakończenie | [PNG](Lockpick-Lords-kontakty-23.png) |
| [24 · Przysługi i zobowiązania](Lockpick-Lords-kontakty.html#24) | Wymień przysługę lub podejmij zobowiązanie | [PNG](Lockpick-Lords-kontakty-24.png) |
| [25 · Poczta i korespondencja](Lockpick-Lords-kontakty.html#25) | Zachowaj list i odbierz dekorację | [PNG](Lockpick-Lords-kontakty-25.png) |
| [26 · Wydarzenia miejskie](Lockpick-Lords-kontakty.html#26) | Sprawdź najbliższe okno | [PNG](Lockpick-Lords-kontakty-26.png) |
| [27 · Gazeta i ogłoszenia](Lockpick-Lords-kontakty.html#27) | Oddziel pogłoskę od wiadomości | [PNG](Lockpick-Lords-kontakty-27.png) |

### Wspólna obsługa

Poziomy ekran. U góry czas, złoto, XP. Po lewej nawigacja, pośrodku kontekst osoby lub miejsca, po prawej przewijana lista ze stałą strefą decyzji. Przy wąskim ekranie menu przesuwa się poziomo. Sadza na kamieniu, zgaszona czerwień pieczęci, przetarte drewno, mosiądz i światło świec. Portrety i rekwizyty w siatce pikseli ze skalowaniem nearest. Status ma ikonę oraz tekst. Pole dotykowe minimum 48, fokus wraca do wybranej pozycji. Wersja gry wymaga kluczy PL/EN i testu z dłuższymi nazwami. Przykładowe etykiety to „Wręcz prezent” / “Give gift”, „Odbierz” / “Claim”, „Nieaktualne” / “Expired”.

Przeglądanie, rozmowa, prezent, przyjęcie, opracowanie dokumentu i odczyt zajmują 0 minut. Przy czekaniu i noclegu pokaż początek, koniec i każdą zagrożoną sprawę. Domyślne „Wróć” niczego nie zużywa. Doba zaczyna się o 05:00. Najpierw rozlicz ukończone cele, potem wygaśnięcia, odnowienia i nowe wydarzenia. Nigdy nie przesuwaj czasu po powrocie z tła.

## 19. Księga kontaktów

Wejście z miasta, kryjówki lub wiadomości. Wiersz pokazuje portret, imię, fach, dzielnicę, relację i najpilniejszą akcję. Pilny termin wyprzedza prezent. Gwiazdka nie zmienia zaufania. Szukaj po poznanych nazwach i zawodach. Filtry gry obejmują znajomość, przedział zaufania, nauczycieli, zadania, gotowe przysługi i ulubionych. W obrębie filtra sortuj po terminie, gwiazdce, nazwie i trwałym ID. Po powrocie odtwórz filtr, pozycję i fokus.

Przed spotkaniem pokaż wyłącznie poznaną wskazówkę, np. „Ktoś w tawernie”. Wyszukiwarka nie odgaduje tożsamości z ukrytej nagrody. Pusta księga prowadzi do mapy, brak wyników pozwala wyczyścić filtr. Niedostępny kontakt zachowuje historię i podaje najbliższe znane okno wizyty. Usługi podstawowe prowadzi zastępca.

Makieta daje od razu 60 profili do przeglądu. Wyszukaj „Helena”, otwórz profil, zaznacz gwiazdkę i wróć do ulubionych. „Zmiany” wybierają kontakty z wpisem w tej sesji.

## 20. Profil NPC

Portret, miejsce, dwie cechy, nastrój i ostatnie spotkanie wyjaśniają zachowanie. Zaufanie T jest indywidualne, niezależne od reputacji miasta i czujności. Pasek ma zakres −100…100. Obok pokaż dystans do kolejnej korzyści, np. „55 • brakuje 5 do prywatnych spotkań”. Szczegóły ujawniaj przez rozmowy i wiarygodne źródła. Nieznane upodobanie ma znak zapytania. Dziennik przechowuje czas, źródło, zmianę przed i po limitach oraz powód odmowy.

| T | Stan | Usługi objęte relacją |
|---|---|---|
| −100…−70 | Wróg | Odmowa prywatnych usług |
| −69…−40 | Wrogi | +20% |
| −39…−1 | Nieufny | +10% |
| 0…19 / 20…39 | Nieznajomy / Znajomy | Cena bazowa |
| 40…59 / 60…79 | Zaufany / Przyjaciel | −5% / −8% |
| 80…99 / 100 | Powiernik / Lojalny sojusznik | −10% / −15% |

Pierwsze spotkanie +5 raz. Rutyna maksymalnie +10 dziennie na osobę, handel w tym do +2. Sufity źródeł to rozmowy 20, handel 40, prezenty 60, powtarzalne zlecenia 75, wydarzenia i pomoc 90, decyzje osobiste 100. Dodatni przyrost to minimum z wartości po premiach, wolnego limitu i odległości do sufitu, co najmniej zero. Ujemne skutki liczymy osobno. Łączna premia przyrostu do +40%, rabat przy zakupie do 20%, premia sprzedaży wyposażenia do 25%, skup łupu do 80% wartości. Spadek zawiesza korzyść. Powrót nie wydaje kolejnej pamiątki.

## 21. Rozmowa z NPC

Dymek NPC pozostaje na ekranie podczas czytania opcji. Odpowiedź zawiera intencję, wymaganie, ryzyko, szansę i znany koszt. Otwórz szczegóły przed zatwierdzeniem. Neutralna droga to zakończenie rozmowy i zebranie dokumentów. W grze zwykła istotna rozmowa może dać +1 raz dziennie. Próba w konkretnej sprawie pozostaje zużyta również po świcie. Cofnięcie przed decyzją nie losuje.

Szansa w procentach to baza 85/70/50/35/20/10 od najłatwiejszej trudności, +5 punktów procentowych za stopień do +30, relacja, nastrój i wiedza. Ogranicz do 5…95. Dla przedziałów T z profilu w rosnącej kolejności stosuj następujące korekty.

| Próba | Wróg → Sojusznik | Tekst i skutek w sprawie |
|---|---|---|
| Charyzma IV | −30, −20, −10, 0, 3, 5, 10, 15, 20 | „Ręczę za twoje słowo.” Sukces odblokowuje B. |
| Inteligencja III | −10, −5, 0, 0, 2, 3, 5, 5, 10 | „Porównajmy daty w księdze.” Porażka kosztuje 2 T, można kupić dowody. |
| Przebiegłość II | −20, −15, −10, 0, 3, 5, 5, 0, −5 | „Powiedzmy, że znam już odpowiedź.” Ostatnia kara dotyczy osobistego blefu. |

Pogłoska +3, fakt +10, dowód +15. Dla tej samej informacji wybierz najsilniejszy wariant. Przykład bez dowodu to 50 + 20 + 10 − 5 za zmartwienie = 75%. Los całkowity 0…999 musi być mniejszy niż 750. Skrajne 0…49 oraz 950…999 dają odpowiednio krytyczny sukces i krytyczną porażkę. Makieta ma stałe przykłady 400, 800 i 20, uwzględnia tylko potwierdzony dokument. Gra zapisuje ziarno, ID sprawy, węzeł, opcję, składniki próby, wynik i skutek jako jedną decyzję. Odczyt historii odtwarza tę samą kwestię.

## 22. Wręczanie prezentów

Pokaż posiadane sztuki, wartość porównawczą, znaną preferencję, osłabienie tygodniowe i prognozę. W grze ukryta preferencja daje zakres. W makiecie wartości są jawne do kontroli. Cena w tabeli nie jest dodatkową opłatą. Odrzuć rzeczy założone, zarezerwowane lub przeznaczone dla innej osoby. Przy odmowie pozostaw przedmiot i limit. Przy przyjęciu odejmij sztukę i oznacz dzień nawet przy zerowym zysku.

| Dar | Złoto lub źródło | Przykładowi odbiorcy |
|---|---:|---|
| Bochenek świeżego chleba | 5 | Borys, Henryk |
| Bukiet polnych kwiatów | 10 | Flora, Klara |
| Miód | 15 | Greta, Brat Mateusz, Borys |
| Suszone zioła | 20 | Eliza, Matka Piołun |
| Rzadkie nasiona | 40 | Flora, Tymon |
| Dobra tkanina | 50 | Edmund, Isabella |
| Zdobiony kufel | 60 | Borys, Wielki Bruno |
| Stara księga | 80 | Helena, Archiwista |
| Mechaniczna zabawka | 100 | Trybik, Konrad |
| Srebrna broszka | 150 | Madame Rosa, Aurora |
| Kolekcjonerska moneta | 200 | Otto, Ludwik |
| Jedwabny szal | 250 | Lady Violetta, Eleonora |
| Antyczna mapa | 350 | Samuel, Baltazar |
| Zapomniany manuskrypt | 500 | Archiwista, Sofia |
| Rodowa pamiątka | Zadanie | Właściwy NPC |

Nietrafiony −3, neutralny +1, lubiany +3, ulubiony +5, specjalny +8, pamiątka +10. Jeden przyjęty dar na osobę na dobę. Dla pary osoba–typ prezentu w tygodniu stosuj 100%, 50%, 25%, potem 0% dodatniej wartości. Zaokrąglaj w dół po premiach, następnie stosuj limity. Kufel od T10 przez cztery dni daje 15, 17, 18, 18. D8 od 05:00 znów +5. Broszka dla Borysa ilustruje ryzyko −3. Nie ma cofnięcia po reakcji.

## 23. Zadania osobiste

Karta pokazuje próg, poprzedni etap, cel, pozostały czas, dowody, skutki dla innych osób i warunki każdego zakończenia. Stan przechodzi od ukrytego przez dostępny i przyjęty do rozliczonego albo wygasłego. Spadek T po przyjęciu nie kasuje postępu. Przy wielu sprawach prowadź osobne terminy. Nie pobieraj ceny zablokowanego wariantu.

15 głównych postaci po trzy sprawy, 9 nauczycieli i 36 mieszkańców po jednej dają 90 kart. Typowe widełki dla I przy 20 to 50–150 złota, 50–100 XP, +10 T. Dla II przy 60 to 200–450, 150–300 XP, +15 T. Dla III przy 90 to 500–1000, 350–600 XP i osiągnięcie 100. Finał szczególny zastępuje zwykły pakiet. Przy pojedynczym zadaniu od 60 proponujemy po wykonaniu i osiągnięciu 90 jednorazową decyzję lojalnościową do 100, np. zwrot odnalezionej pamiątki zamiast sprzedaży. Bez blokowania próby mistrzowskiej.

**Borys.** „Zaginiony przepis” został już zwrócony. Po osiągnięciu 60 przyjmij „Długi ojca”. Kupiec Rudolf powołuje się na weksel. W ciągu pięciu dób wybierz jedną drogę. Wpis u Heleny kosztuje 100 lub jej przysługę, kwit u Ottona 75. Każdy jest trwały w tej sprawie. Dwa odczyty tego samego dokumentu nie wystarczą. Kupiec ma tymczasowo osobny identyfikator od barona Rudolfa z księgi.

| Wynik | Warunek | Borys / kupiec | Bilans przed wydatkami na dokumenty |
|---|---|---|---|
| A · Prawda | Wpis i kwit | +15 / −15 | +450 złota, 300 XP |
| B · Kupiec ustępuje | Udana Charyzma w sprawie | +15 / −5 | +350, 250 XP |
| C · Ugoda | Inteligencja III i Charyzma III | +15 / +5 | +300, 300 XP |
| D · Spłata | Dostępne 1000 | +15 / 0 | −1000, 300 XP, rodzinna pamiątka i zapis długu |
| E · Termin | Brak decyzji na czas | −5 / 0 | Brak wypłaty, jednorazowy odpis za 50, przywraca 5 T i otwiera pięć dób |

Zwrot w D pozostaje roszczeniem. Nie doliczaj go do gotówki. Po A–D oraz T90 w „Ostatniej nocy tawerny” odzyskaj akt własności i przekaż go Borysowi. Makieta skraca odzyskanie aktu do potwierdzenia, pokazuje T100 i jedną dekorację w liście. Pełne wykonanie wizyty i standardowe wypłaty III pozostają do wdrożenia.

## 24. Przysługi i zobowiązania

Rozdziel „Co mogę dostać”, „Co obiecałem” i „Co ktoś jest mi winien”. Każdy wpis ma strony umowy, termin lub licznik, źródło, koszt, skutki niedotrzymania i przejście do miejsca realizacji. Przysługa przy T60 ma jeden ładunek. Po wykorzystaniu odliczaj faktycznie rozegrane i zamknięte zlecenia raz po całym kontrakcie. Czekanie, próba, porzucenie i wznowienie nie odnawiają. Poniżej 60 zawieś odbiór. Nie można sprzedać próbki ani wypożyczenia.

| Kontakt | Efekt | Liczba zleceń |
|---|---|---:|
| Borys | Darmowy nocleg | 3 |
| Miedzianek | Rezerwacja oferty bez opłaty | 3 |
| Maurycy | Zachowanie jednej oferty podczas odświeżenia | 5 |
| Wiktor | Darmowa pogłoska | 3 |
| Madame Rosa | Preferencje prezentowe innego NPC | 4 |
| Gunnar | Rabat na jedną usługę warsztatową | 4 |
| Eliza | Próbka podstawowej mikstury | 5 |
| Edmund | Wypożyczenie podstawowego stroju | 5 |
| Helena | Dostęp do dodatkowego opracowania | 4 |
| Henryk | Rabat na transport | 4 |
| Otto | Bezpłatna wycena kosztowności | 3 |
| Eleonora | Zaproszenie na wydarzenie | 5 |
| Brat Mateusz | Pakiet podstawowych ziół | 5 |
| Baltazar | Bezpłatna identyfikacja reliktu | 5 |

Makieta realizuje nocleg Borysa do świtu zamiast wydatku 25 oraz wpis Heleny do aktywnej sprawy. Pozostałe efekty i odnowienie są opisane katalogowo. Dla Borysa można obiecać tkaninę na trzy doby (+5 za przekazanie jednej sztuki, −5 za brak) oraz pomoc przy stoisku na pięć dób (+10 lub −10). Sukcesy do 90. Nie przyjmuj pomocy, jeśli nie ma osiągalnego festynu. Wymaga 30 minut przed zamknięciem. Wizyta bez obietnicy nie daje punktów. Przekroczenie terminu zamyka wpis dokładnie raz. W grze kolejne okazje pomocy powinny pozostać dostępne przy następnej edycji, aby zła decyzja nie odcięła drogi do 90.

## 25. Poczta i korespondencja

Nagłówek zawiera nadawcę, dzień, temat, pieczęć, ważność i znaczek załącznika. Wybór wiadomości oznacza odczyt. W makiecie początkowy podgląd pozostaje nowy do kliknięcia. Archiwizacja tylko przenosi wpis. Pusty stan odsyła do księgi. Filtry gry obejmują nieprzeczytane, terminy, załączniki i archiwum.

| Rodzaj | Akcja | Po czasie |
|---|---|---|
| Prośba, pojednanie | Otwórz warunki i świadomie przyjmij | Nieprzyjęta znika z aktywnych bez kary |
| Zaproszenie | Pokaż konkretną edycję i okno | Pokaż archiwum i osobno kolejny termin |
| Oferta lub ostrzeżenie | Przejdź do oferty lub źródła | Wyłącz przyjęcie, zachowaj tekst |
| Podziękowanie, gratulacje | Odbierz przypisany przedmiot | Przyznana nagroda czeka bezterminowo |

Wzorzec listu po III brzmi „Akt jest w moich rękach. Przyjmij Złoty Kufel Borysa do kryjówki.” Finał zapisuje prawo do dekoracji. List pobiera to samo prawo. Przy braku miejsca zachowaj załącznik i skieruj do magazynu. Po odbiorze wszystkie wejścia pokazują „Odebrano”. Zmiana T i ponowne wejście nie cofają odbioru. Makieta ma stałe zaproszenie do kalendarza i list finałowy.

## 26. Wydarzenia miejskie

Domyślnie pokaż siedem najbliższych dni z równoległymi pasmami. Lista w makiecie pokazuje najbliższą edycję każdego typu również poza tygodniem. Po wybraniu widać daty, miejsce, koszt czasu, powiązane obietnice i dostępne okazje. Pierwsza edycja wypada w dniu równym okresowi. Czas wydarzenia to przedział od otwarcia włącznie do zamknięcia wyłącznie. Start przy zamknięciu jest niedozwolony. Czynność może skończyć się dokładnie o zamknięciu.

| Wydarzenie | Co ile dni | Okno | Okazja |
|---|---:|---|---|
| Festyn | 7 | 12–21 | Stoisko Borysa, zadania społeczne |
| Turniej | 10 | 08–17 | Goście i oferty turniejowe |
| Bal maskowy | 12 | 18–02 | Spotkanie z hrabiną |
| Noc Księżyca | 14 | 21–05 | Alchemia i ogród |
| Aukcja | 15 | 17–21 | Wycena rzadkich przedmiotów |
| Zjazd kupców | 18 | 08–17 | Zlecenia handlowe |
| Święto plonów | 20 | 08–17 | Tańsze składniki |
| Dzień założyciela | 30 | 05–05 | Opcjonalne zlecenia miejskie |

Dzień targowy zapowiadaj od następnego świtu po pięciu rozegranych kontraktach na jedną dobę. Przy kolizji w jednym miejscu wybierz inną godzinę albo pokaż alternatywną ofertę. Dwie imprezy o równym początku mają osobne identyfikatory. Przykład D12 23:50 → D12 00:20 nadal należy do tego samego balu. W makiecie „Odwiedź” obejmuje oczekiwanie i 30 minut, każda edycja raz. Tylko festyn rozlicza obietnicę. Ewentualny skok wymaga odrębnego planu oraz pełnego bloku wizyty.

## 27. Gazeta i ogłoszenia

Po lewej wydanie miejskie, po prawej ogłoszenia. Każda pozycja ma źródło, publikację, zasięg, ważność i odsyłacz. Ratusz potwierdza kalendarz. Przekupka daje trop o księdze od D6 09:00 przez 720 minut. O 21:00 wpis szarzeje, traci przypięcie i premię, tekst pozostaje. Prywatna wiadomość nie staje się publiczna. Po finale gazeta informuje tylko o zachowaniu tawerny, bez dokumentów i relacji kupca.

W grze filtrowanie po dzielnicy, dacie i wiarygodności działa wyłącznie na ujawnionych tekstach. „Przypnij” dodaje odnośnik do notatnika. „Sprawdź” prowadzi do źródła. „Zobacz ofertę” otwiera tę samą ofertę co tablica. Potwierdzenie podmienia poziom wiedzy, sprzeczność pokazuje oba źródła i datę. Powielony druk nie jest drugim świadkiem. Puste wydanie pokazuje następny świt. Wznowienie nie tworzy nowej puli. Makieta prezentuje jedną pogłoskę i komunikat publiczny.

## Zapis i odbiór

- W grze użyj trwałych ID osoby, etapu, wyboru, edycji wydarzenia, wiadomości i przyznanej nagrody. W profilu zapisz T, źródła zmian, odkrycia, liczniki darów i przysług, terminy w minutach, historię prób i odbiorów. Waliduj referencje oraz osiągalność progu 90 przed publikacją katalogu.
- Przy potwierdzeniu ponownie sprawdź stan i koszt. Zapisz decyzję, zmianę zasobów, wpis w historii i zlecone wiadomości atomowo z jednym ID operacji. Po przerwaniu odczytaj wynik. Nie rozliczaj ponownie przez raport ani list. Zapis makiety nie zastępuje testu przerwania zapisu gry.
- Ścieżka kontrolna od resetu. W 22 wręcz kufel (55 → 60), w 23 przyjmij sprawę, kup dwa dowody, anuluj i zatwierdź A. Zostaje 1200 − 100 − 75 + 450 = 1475 złota, 300 XP i T75. W 24 dostarcz obiecaną tkaninę, potem obiecaj pomoc. W 26 odwiedź festyn D7, T90. W 23 przekaż akt, w 25 odbierz kufel i odśwież. Jeden odbiór, T100. W 27 sprawdź nowy nagłówek.
- Uruchom HTML z końcówką `?qa` w oddzielnej sesji. Sprawdza karty, warianty A–E, anulowanie, brak ponowienia, dar tygodniowy, karę, wygasanie pogłoski, świt, granicę obietnicy i przysługę Heleny. Wersja demonstracyjna jest po polsku, ze wspólnymi ilustracjami zastępczymi i przykładowymi danymi. Otwarte pozostają pełne sceny i integracja Godota, lokalizacja, telefon, bilans oraz indywidualne dialogi i wykonanie pozostałych spraw.
