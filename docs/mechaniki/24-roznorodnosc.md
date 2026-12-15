# 24. Różnorodność kontraktów, map i nagród

[Indeks](README.md) · [Generator ofert](../solo/Lockpick-Lords-generator-zlecen.md) · [Kwalifikacja map](../produkcja/14-generatory.md) · LL-007, 029, 030, 038, 041, 042, 054, 055, 068

Gracz powinien umieć wyjaśnić, co zmienia wybór drugiej karty. Zmiana imienia klienta, tytułu albo dekoracji nie wystarcza, jeśli plan, koszt i cel pozostają identyczne.

## Historia publikacji

Zachowaj trzy uporządkowane okna dla profilu. Ostatnie 5 celów, 10 układów i 20 tytułów liczymy według opublikowanych ofert. Każdy nowy wpis ma board_revision, slot_id, replacement_no, offer_id, goal_key, layout_key i title_key. Dodatkowo rejestr rozegranych wizyt do analizy różnorodności. Nie mieszaj go z historią publikacji.

- **Propozycja klucza celu.** Rodzaj czynności, typ obiektu i warunek dostarczenia. Dwie kopie tego samego wzorca pod różnymi ID egzemplarzy pozostają podobnym celem.
- **Układ.** Skrót kanonicznego grafu istotnych punktów, wejść, zależności i przejść. Wyklucz kolor, pogodę kosmetyczną i seed dekoracji. Obrót czysto wizualny zachowuje klucz. Zmiana dostępności połączenia może zmienić klucz.
- **Tytuł.** Klucz szablonu przed tłumaczeniem. Wstawienie innego nazwiska i zmiana PL/EN nie zerują historii.
- **Wariant.** Typ, cel, miejsce, układ, obowiązkowe warunki, zestaw wymaganych metod i etapy. Sortuj zbiory po trwałych ID. Sama zmiana zapłaty albo pory prezentacji nie tworzy nowego wariantu.

## Kolejność budowy

1. Zamroź wejście i aktualną tablicę. Zarezerwuj ważną ofertę pomocy, gwarantowaną drogę bez zakupu i odrębną ofertę na limicie przy L powyżej dostępnego K. Pomoc może spełnić pierwszy warunek. Przy H≥75 zostają trzy pozycje i brak nowych pilnych.
2. Dla każdej pozycji pobierz kandydatów według wag typów, dostępności, K i stanu świata. Wspólny budżet mapy i zlecenia to osiem kandydatów na pozycję. Przypisz każdemu raz deterministyczną kolejność losowania i zapamiętaj powód wykluczenia.
3. Bezwzględnie odrzuć powtórzony wariant na tej samej tablicy, trzecią kartę typu, trzecią kartę klienta, niedostępny cel, nielegalny zwrot, brak środków na obowiązkowej drodze lub konflikt modyfikatorów. Sprawdź też wymagania łączne dodatków. H, seria porażek i ochrona nie zmieniają progów solvera.
4. Najpierw szukaj różnych miejsc i typów poza wszystkimi oknami historii. Potem przywracaj kolejno tytuły, układy, cele, a na końcu dopuszczaj powtórzenie miejsca i typu w ramach twardych limitów. Stosuj te same zbadane propozycje przy każdej zmianie progu. Brak kolejnego losowania za poluzowanie.
5. Przy równym poziomie odstępstwa proponujemy preferować nową rodzinę metody, potem inną obsadę NPC i kategorię dodatkowej nagrody, następnie zapisaną kolejność losowania i stabilne ID. Nie modyfikuj kwoty po wycenie. Nie dokładaj premii za samą rzadkość tytułu.
6. Sprawdź cały zestaw. Gdy wybór pierwszej pozycji blokuje pozostałe, wróć do alternatyw z istniejącej puli. Przy braku rozwiązania skorzystaj z lokalnego banku i puli ratunkowej według 14. Bez dziewiątej próby. Opublikuj atomowo po sprawdzeniu wersji profilu.

## Przykład selekcji ostatniej karty

Na tablicy jest już dostawa dla Marty i wycena u Ottona. Każdy wiersz poniżej rozpatruj po usunięciu wcześniejszych lepszych kandydatów. Ostatnia kolumna to najwcześniejszy dopuszczalny etap.

| Kandydat | Cecha wspólna | Decyzja |
|---|---|---|
| A, odpis w ratuszu | Brak | 0, pełna różnorodność |
| B, rozmowa w gospodzie | Tytuł w ostatnich 20 | 1, tytuły |
| C, obserwacja na targu | Układ w ostatnich 10 | 2, układy |
| D, odbiór w kantorze | Cel w ostatnich 5 | 3, cele |
| E, druga dostawa | Ten sam typ, inna metoda i cel | 4, powtórzenie typu |
| F, kopia pierwszej dostawy | Identyczny wariant i inna nazwa | Zawsze odrzucona |

## Wydarzenia, odświeżanie i zapis

Na ofertę przypada 0–2 wykonalnych dodatków. „Burzowa noc” nie łączy się z utrudnieniem. Pilność wyklucza „Pośpiech”, a „Zmiana sali” i „Jarmark” nie mogą opisywać tego samego spotkania. Modyfikator musi zmieniać realny wybór. Wydarzenie wymaga zgodności daty i dostępności NPC. Propozycja do strojenia dla zwykłej tablicy to najwyżej jedna wyróżniona okazja wydarzeniowa na publikację. Brak okazji nie blokuje podstawowych kart.

Odświeżenie kosztuje 20 × L do trzech razy na dobę od 05.00. Przy T Maurycego ≥80 można zachować jedną nadal poprawną kartę, przy 100 pierwsza wymiana kosztuje 0 i zużywa użycie. Nie pozwól zachowanej karcie usunąć gwarancji. Przy L10 i saldzie 210 uwzględnij budżet po opłacie 200, czyli 10. Jeżeli warunki nie są spełnione, zachowaj poprzednią tablicę, saldo, historię oraz licznik.

Zamknięcie umowy obraca tablicę raz. Przy częściowej aktualizacji zmieniaj tylko nieważne pozycje, z zachowaniem ID pozostałych. Do okien dopisuj wyłącznie nowe opublikowane karty w kolejności slotów. Ponowiony zapis, otwarcie ekranu, zakup, zmiana języka i wczytanie nie dopisują wpisów. Zmiana torby odświeża ostrzeżenia.

## Odbiór

Dla każdego wspieranego przedziału K porównaj 100 kolejnych publikacji na profilach z ubogą i pełną wiedzą, w tym H74/75 oraz brak środków. Zbierz udział publikacji dla etapów 0–4, udział banku, liczbę różnych rodzin, klientów, typów nagród i metod w ostatnich 20 ofertach, maksymalną serię powtórzeń oraz udział zaakceptowanych kart. Różna kolejność wejściowego katalogu przy tym samym ziarnie nie zmienia wyniku. Twarde naruszenie limitu, podwójna opłata lub brak wykonalnej oferty blokują odbiór. Częste poluzowanie jest wskazówką do poszerzenia katalogu.
