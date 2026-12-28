# ADR 0044 · Aktualizacja pojedynczych ofert

## Kontekst

W części 13 [LL-041](https://github.com/shivetay/ll/issues/41) profil może się zmienić między publikacją [tablicy](0043-zapis-tablicy.md) i jej ponownym otwarciem. Odmowa całego odczytu po zmianie roli jednej karty blokowała również poprawne zlecenia. Ponowne losowanie wszystkich pozycji omijałoby [zasady odświeżania](0042-odswiezanie-tablicy.md).

## Decyzja

1. Przy odczycie niepodpisanej tablicy [generator](../../game/solver/map_board.gd) ustala role z bieżącego poziomu, utrzymanej rangi, rozgłosu i serii porażek. Rezerwuje rodziny nadal zgodnych kart przed doborem nowych. Dla tej samej roli i K sprawdza poprzedni układ z aktualnym sprzętem i czasem. Przelicza plan, wycenę i pomoc. Sama zmiana premii lub kosztu nie zmienia ziarna.
2. Przy zmianie roli lub K wymieniamy tylko daną pozycję. Gdy układ o zgodnym podpisie przestał być wykonalny, szukamy zamiennika w tej samej rodzinie i na tym samym K. Limit wynosi osiem prób po sprawdzeniu poprzedniego układu. Brak wyniku zwraca żądanie rezerwy LL-042. Zmiana katalogu, wersji lub błędne ziarno zatrzymują odczyt. Przyjętą umowę nadal odtwarzamy z zamrożonego świata.
3. Trzy opcjonalne pola w formacie 1 zachowują zgodność ze starszymi zapisami. `replacements` przechowuje sześć liczników według pierwotnych indeksów ziarna w generacji. Brak pola oznacza zera. Licznik dodatni rozszerza wejście do losowania układu. K wyzwania nadal wynika z pierwotnego ziarna. Nowa generacja zeruje liczniki poza zachowywanymi kartami. `office_origin` wskazuje indeks 4 lub 5 Gabinetu. W starszym zapisie z sześcioma ofertami jest to 5, w pozostałych 4. Awans dodający ofertę gildii może przesunąć Gabinet bez zmiany jego mapy.
4. [Zapis](../../game/solver/board_vault.gd) publikuje cały sprawdzony zestaw razem z licznikami i układami ostatniego wpisu historii. Numer generacji, chwila publikacji, złoto i liczba ręcznych odświeżeń pozostają bez zmian. Identyczny wynik nie tworzy rewizji. Po błędzie przed publikacją zostaje poprzedni zestaw, po utracie odpowiedzi ponowny odczyt nie nalicza kolejnej wymiany.

5. Pole `hidden` przechowuje niedostępne chwilowo karty wyzwania, gildii i Gabinetu w obrębie jednej generacji. Ukrytej karty nie można podpisać. Przy powrocie sprawdzamy pierwotne ziarno, poziom i wykonalność. Gdy widoczna karta zajęła tę samą rodzinę, pierwszeństwo ma widoczna oferta. Wymiana zwiększa odpowiedni licznik. Nowa generacja usuwa ukryte karty. W starszym zapisie bez tego pola nie można odtworzyć informacji wcześniej usuniętych przez grę.
6. Rola musi należeć do katalogu i pasować do pozycji z chwili publikacji. Uszkodzone dane nie uruchamiają wymiany. Wynik obliczeń, w tym prośbę o rezerwę, odrzucamy po zmianie rewizji profilu.

## Próba w edytorze

W **LL M1 → Generator map → Tablica zleceń** ustaw L2, rozgłos 75, 250 złota i zero porażek. Przelicz tablicę i wybierz **Zapisz próbę**. Ustaw trzy porażki i wybierz **Porównaj z zapisem**. Pierwszą kartę zastąpi „Burzowa noc” z licznikiem 1. Dwie kolejne pozostaną zachowane. **Wczytaj próbę** przywraca poprzedni stan. Żeby utrwalić wynik porównania, wybierz **Zapisz próbę**.

Porównanie korzysta z ziarna, generacji, czasu, terminu, Gabinetu i liczby przyjęć z próby autora. Pozostałe wartości bierze z formularza. Podpisana próba blokuje porównanie. Jeśli w międzyczasie inny panel zmieni zapis, ponownie wczytaj próbę lub porównaj ją przed zapisem i podpisaniem. Edytor i generator pozostają poza APK. Grywalna tablica, wydarzenia i bank rezerwowy są osobnymi etapami.

## Kontrole

[Testy profilu](../../game/tests/gut/test_board_repair_profiles.gd) obejmują zmianę rangi, poziomu i wyposażenia. [Testy zapisu](../../game/tests/gut/test_board_repair.gd) obejmują starszy format, awarie, ochronę umowy, odmowę rezerwy i walidację liczników. [Panel PL/EN](../../game/tests/gut/test_board_repair_preview.gd) sprawdza porównanie, jawny zapis i odczyt.
