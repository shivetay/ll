# 25. Spójność świata i rozwiązywanie konfliktów

[Indeks](README.md) · [Zapis i wznowienie](../start/04-zapis.md) · [Czas świata](../solo/Lockpick-Lords-czas-solo.md) · [Symulacja](../solo/Lockpick-Lords-symulacja-skoku.md) · LL-006, 007, 009, 010, 015, 023, 024, 025, 034, 035, 036, 038, 040, 052, 054, 066

**Zasada.** Gra może utrudnić kontrakt w granicach jawnych reguł. Opcjonalne zdarzenie świata nie może bez ostrzeżenia odebrać jedynego sposobu wykonania już przyjętego zobowiązania. Błąd danych nie jest porażką gracza.

## Własność stanu

| Rejestr | Właściciel prawdy | Warunek przed publikacją |
|---|---|---|
| Bohater i środki | Profil i dziennik operacji | Jedna bieżąca generacja, saldo ≥ suma aktywnych rezerwacji ≥ 0 |
| Umowa | Zamrożona oferta, jej etapy i wizyty | Najwyżej jedna główna umowa. W gałęzi ANY wykonana alternatywa blokuje ponowne zaliczenie tej samej wagi. |
| Przedmiot | Rejestr instancji | Jeden właściciel prawny, jedno miejsce przechowania, ilość dodatnia, suma przydziałów nie przekracza partii |
| Osoba | NPC o trwałym ID | W danej minucie jeden stan obecności. Budynki odczytują ten sam grafik i zaufanie. |
| Zdarzenie | Kalendarz | Jedna instancja na edycję i jeden skutek dla każdego odbiorcy |
| Fakt | Wiedza profilu | To samo źródło pierwotne nie potwierdza samo siebie przez przedruk. Po wygaśnięciu pozostaje historia. |
| Nagroda | Prawo do odbioru | Jedna wypłata na prawo i składnik. Powiadomienia i raport tylko wskazują ID. |

Każda komenda niesie profil, generację, op_id, oczekiwane rewizje, skrót treści i wersje reguł. Sprawdź najpierw powtórzenie ID, następnie aktualność rewizji, warunki oraz pojemność. Zastosuj zmiany na kopii. Dopiero po kontroli całej kopii podmień manifest. W razie konfliktu pokaż odświeżone warunki i ponów świadomą decyzję. Odczyt przy nieznanym stanie zapisu poprzedza ponowienie.

## Jedna minuta graniczna

Przy przesunięciu z m do n weź wszystkie zdarzenia w (m,n], w porządku rosnącym. Dla tej samej minuty kolejność według #88 jest następująca.

1. Zaliczenia celu i wymaganego zwrotu na podstawie skutków ukończonego działania. Zwrot w terminie zwalnia kaucję. Dodatkowe cele zmieniają tylko własną premię.
2. Wygaśnięcia pozostałych umów, rezerwacji i uprawnień. Gdy kontrakt już zamknięty w pierwszej fazie, zdarzenie wygaśnięcia nie nakłada kary. Fakty z końcem ważności t nie wspierają nowych decyzji od t.
3. Świt o 05.00. Rozlicz granicę dnia, dostępność usług i limit odświeżeń. Północ zmienia datę zegarową bez ponownego resetu.
4. Na początku nowego tygodnia obsłuż tygodniowe rozliczenia i zmianę puli.
5. Ustal klimat oraz jedną pogodę dnia, potem dostosuj grafiki.
6. Zdarzenia miasta, ich początki, końce i zastępstwa, następnie przeliczenie zależnych ofert. Przedziały [od,do) rozpatruj tak, by miejsce zwolnione o 12.00 nie miało dwóch gospodarzy.

**Propozycja techniczna.** W obrębie fazy sortuj po priorytecie definicji, ID encji i ID zdarzenia. Wymuś unikalny klucz (edycja, faza, odbiorca, skutek). Nie dopisuj zdarzenia do zamkniętej fazy tej samej minuty. Cykl definicji zgłoś w edytorze. Przy błędzie zatrzymaj publikację całej komendy, bez częściowego przesunięcia czasu.

Przykład D7 → D8. W minucie 10 080 gracz oddaje atlas, kończy umowę i rozpoczyna nowy tydzień. Kaucja wraca raz, termin nie zamyka tej samej sprawy ponownie. Potem następują świt, tydzień, klimat i wydarzenia. Przy zwrocie minutę później przepada kaucja zgodnie z umową. Wewnętrzny czas skoku używa osobnych siedmiu faz. Wyjście dokładnie na końcu okna jest za późne, choć granica terminu umowy jest włącznie.

## Niedostępny NPC i zmieniona lokalizacja

Przyjmując umowę, utrwal jej obowiązkowe zależności, dozwolone alternatywy, jawny koszt oraz najpóźniejszy legalny termin. Przed zmianą grafiku zbadaj wszystkie dotknięte aktywne sprawy, także zwroty, odbiór i sprawy osobiste.

| Sytuacja | Rozstrzygnięcie | Informacja dla gracza |
|---|---|---|
| Zwykła przerwa w pracy | Pokaż następne osiągalne okno z kosztem oczekiwania | „Wróć o 14.00” oraz wpływ na termin przed zgodą |
| Zmiana miejsca tej samej osoby | Przenieś spotkanie tylko do dostępnej lokalizacji, zachowaj ID i relację | Zaktualizuj notatnik, punkt i kalendarz razem |
| Zastępstwo usługowe | Wymagaj jawnej zgody definicji. Przekaż obsługę, zachowaj osobiste zaufanie właściwej osoby. | Wskaż nazwę usługi i zastępcę, jeżeli jest znany |
| Osobista obietnica | Zastępca nie przyjmuje prezentu ani rozmowy w imieniu innej osoby bez reguły | Pokaż legalny termin lub utrzymaj dotychczasowe spotkanie |
| Remont usuwa jedyne dojście | Sprawdź inne dojście razem z czasem i kosztami. Gdy brak alternatywy, pomiń opcjonalny remont. | Nie aktualizuj celu na nieosiągalny |
| Zmiana po podglądzie | Unieważnij prognozę i wycenę dotkniętej czynności | Pokaż zmieniony warunek przed ponownym startem |
| Utrwalony zamiar lub wynik | Obliczenie w wersji migawki. Nie wprowadzaj nowego wydarzenia do zapisanej wizyty. | Przy braku zgodnej wersji diagnostyka 54 i odzyskanie danych |

Zdarzenia stałe mają pierwszeństwo przed opcjonalnymi. Według projektu #88 do jednego zdarzenia opcjonalnego dziennie na dzielnicę, propozycja 25% i dwa dni przerwy dla tego samego typu. Zapisuj również wynik braku zdarzenia. Wydarzenie nie może po wznowieniu ponownie losować pogody. Solver z wynikiem SEARCH_LIMIT nie potwierdza bezpiecznej zmiany. Przy braku dowodu zachowaj poprzedni zgodny wariant.

## Przedmiot wymagany w kilku miejscach

- Rezerwacja jest związana z konkretnym egzemplarzem lub ilością partii. Przy 5 sztukach i rezerwacji 3 wolne są 2. Próba wydania 3 przez rzemiosło nie zabiera dwóch częściowo. Dla przedmiotu unikalnego odrzuć drugi wyłączny przydział i wskaż istniejącą sprawę.
- Oddziel warunek pokazania od oddania. Udokumentowanie wolnej rzeczy może zachować egzemplarz, o ile nie zabrania tego umowa. Sprzedaż, prezent, przekazanie do kolekcji, demontaż i transmutacja korzystają z jednego sprawdzenia. Własność klienta nie może trafić do skupu.
- Dla alternatyw tej samej wizyty rezerwuj największy koszt jednej wykonalnej drogi, wliczając ponowienia. Dla równoległych zobowiązań sumuj odrębne przydziały. Przy saldzie 200 i alternatywach 10/20 wolne 180, po wydaniu 10 i rozwiązaniu rezerwacji wolne 190.
- Pełny magazyn pozostawia prawo do dostawy. Po wypłacie części pieniężnej zachowaj osobne potwierdzenie. Po zwolnieniu miejsca odbierz wyłącznie brakującą rzecz. Zamknięcie i wznowienie nie tworzą kopii egzemplarza.

## Konflikt techniczny i odzyskanie

Proponowana procedura dla aktywnej umowy bez zgodnego źródła po aktualizacji. Najpierw odtwórz wersję treści lub jawne mapowanie ID. Potem sprawdź dozwoloną alternatywę z zachowaniem terminu, nagrody i ceny. Jeśli nie ma rozwiązania, oznacz sprawę jako wymagającą naprawy. Nie zastępuj jej ukradkiem nowym losowaniem. Przy braku zatwierdzonej wizyty proponujemy udostępnić osobne potwierdzenie technicznego zamknięcia. Zwolnij rezerwacje i zwróć niewykorzystane depozyty według dziennika. Zachowaj dokonane zakupy i wcześniejsze wypłaty. Nie przyznawaj XP, sukcesu, kary ani postępu budowy. Przy zapisanym zamiarze najpierw odzyskaj zgodny stan. Brak wersji blokuje ponowne wykonanie i drugie obciążenie.

## Testy integracyjne

Wykonaj identyczny przeskok czasu jednym poleceniem i szeregiem mniejszych bez działań pośrednich. Porównaj stan domeny, wystąpienia zdarzeń i pozycje strumieni, pomijając różne numery techniczne zapisów. Przy rozegranym zamknięciu postęp pomieszczeń licz raz. Co 3 takie umowy rotacja dostawy, co 5 dzień targowy od następnego świtu. Pięć sukcesów to odrębna oferta Giełdy. Przy czterech sukcesach i jednej porażce przysługuje dzień targowy, bez oferty Giełdy.

Wstrzyknij awarię przed i po podmianie manifestu. Po odczycie wymagaj pełnej poprzedniej albo nowej rewizji. Porównaj środki, obiekty, wiedzę, listy, aktualną tablicę, serię porażek i dowody wyzwań. Powtórzenie tej samej komendy nie zmienia żadnego z tych pól. Zmiana wyłącznie ukrytej przyczyny odmowy nie może zmieniać publicznego komunikatu.
