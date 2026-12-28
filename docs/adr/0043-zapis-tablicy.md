# ADR 0043 · Trwała tablica i przyjęcie losowej umowy

## Kontekst

W części 12 [LL-041](https://github.com/shivetay/ll/issues/41) utrwalamy [sesję tablicy](0042-odswiezanie-tablicy.md) w [zapisie offline v2](0004-zapis-offline.md). Generator i próby bota są dostępne w edytorze i testach. Gracz ma jedno miejsce na umowę główną. Zadanie Hugona pozostaje niezależne.

## Decyzja

Opcjonalne pole `state.board` ma własny format 1 i właściciela. Odczyt istniejącego zapisu v2 bez pola nie zmienia rewizji ani liczników. Profil v1 przechodzi zwykłą migrację. Zapis tablicy wymaga utworzonej postaci i szkolenia. Wtyczka używa osobnego profilu technicznego w `user://ll_levels/offer_preview/v2`. Nie czyta plików v1 gracza.

1. [Repozytorium tablicy](../../game/solver/board_vault.gd) korzysta z bieżącej rewizji profilu. Przed zapisem ponownie wczytuje stan. Wyniki sprzed zmiany profilu lub podmiany slotu tracą ważność.
2. Dla oferty zapisujemy rolę, rodzinę, K, metodę, skutki pomocy, wycenę, pierwotną generację, ziarno zadania, numer próby i podpis układu. Dla tablicy zapisujemy także wersje, odcisk katalogu, czas, limit, zamknięcia i historię dziesięciu publikacji. Numery generacji są tekstem dziesiętnym ze względu na ograniczenie czytnika do dziesięciu cyfr.
3. Po odczycie sprawdzamy zapisane układy dla aktualnego profilu. Po przekroczeniu progu 75 rozgłosu zachowujemy trzy wspólne oferty. Przy spadku poniżej 75 wyznaczamy dodatkowe pozycje z tej samej generacji. Aktualizujemy układy w ostatnim wpisie historii bez zmiany daty, opłaty i limitu. Odmowa lub zmiana wersji generatora nie losuje innej oferty ani nie pobiera opłaty. Przy ponowieniu po utracie odpowiedzi obowiązuje stan opublikowanego manifestu. Ręczna zmiana wymaga zgodności numeru generacji i rewizji sesji. Anulowanie lub zewnętrzne odtworzenie sesji unieważnia operację bez wpisu w dzienniku.
4. Przyjęcie zamraża ofertę, etap, termin od chwili podpisania, chwilę wejścia oraz świat wizyty z mapą, obiektami, obsadą, trasami i faktami. Świat przechowujemy jako Variant Godota w Base64 bez serializacji obiektów. Odczyt zachowuje typy współrzędnych i kluczy. Sprawdzamy sumę danych oraz powiązanie mapy z ofertą. Aktywna umowa nie potrzebuje ponownego generowania. Sama zmiana wersji generatora nie modyfikuje przyjętych warunków.
5. Przyjęcie oraz zwiększenie `billing.accepted_random` są jedną operacją. Przed czwartą umową działa ochrona. Odczyt, odświeżenie i zamknięcie nie zużywają jej. Aktywna K4 i zajęty slot M1 blokują przyjęcie. Tak samo traktujemy brak indeksu przy istniejących profilach M1. Losowa umowa blokuje podpisanie K4 i rzeczywisty skok M1.
6. Symulowane zamknięcie po ID nie wypłaca nagrody. Nowy zestaw i zamknięcie trafiają do jednej rewizji. Błąd pozostawia aktywną umowę. Przy maksymalnej generacji blokujemy podpis. Starszą umowę na tej granicy można zamknąć w tej samej generacji, aktualizując ostatni wpis historii.

## Rozważane opcje

Zapis samych ziaren uzależnia przyjętą ofertę od przyszłych zmian generatora. Pełny zapis wszystkich prób i map zwiększa rozmiar i koszt walidacji każdej rewizji. Wybraliśmy zwarte dane kart i pełny świat tylko dla przyjętej umowy. Limit dokumentu v2 pozostaje równy 8 MiB.

## Odbiór i konsekwencje

W edytorze wybierz **LL M1 → Generator map → Tablica zleceń**. Przelicz tablicę, odśwież ją i wybierz **Zapisz próbę**. Zmień parametry, wczytaj próbę i porównaj stan portfela, generację, licznik oraz mapy. Zaznacz kartę i wybierz **Przyjmij i zapisz**. Po ponownym otwarciu edytora wybierz **Wczytaj próbę**. Sprawdź tę samą mapę, nagrodę, termin i ochronę. Przycisk **Zamknij próbną umowę** publikuje kolejny zestaw. Zmiany formularza autora są eksperymentami do chwili jawnego zapisu.

Testy obejmują [wersje i przyjmowanie](../../game/tests/gut/test_board_storage.gd), [migrację i przerwania](../../game/tests/gut/test_board_interruptions.gd), [zajętość](../../game/tests/gut/test_board_occupancy.gd) i [panel PL/EN](../../game/tests/gut/test_board_archive_preview.gd). Pozostają do zrobienia grywalna tablica na Androidzie, rozliczenie wykonanej losowej umowy, podmiana pojedynczych nieaktualnych ofert oraz bank rezerwowy LL-042. Testy przerwań dotyczą granic zapisu w programie, nie zaniku zasilania urządzenia.
