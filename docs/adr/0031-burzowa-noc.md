# ADR 0031 · Pomoc po serii porażek

Druga część [LL-040](https://github.com/shivetay/ll/issues/40) rozwija [rozliczenia](0030-rozliczenie.md) zgodnie z [zasadami solo](../solo/Lockpick-Lords-reputacja-solo.md). Do LL-041 używamy obecnych układów zamku i dziedzińca.

## Dostęp

| Kolejne przegrane umowy | Pomoc |
|---|---|
| 1 | Raport pokazuje do trzech przyczyn wizyty. |
| 2 | Raport dodaje wskazówkę wynikającą z jawnego przebiegu. |
| 3 | W kryjówce i ofertach poczty pojawia się „Burzowa noc”. |
| 4 | Przy pakowaniu narzędzia gracz korzysta z zestawu szkoleniowego. Daje +3 pp do A08 i A11. Zastępuje własny wytrych tylko na wizytę, podlega kosztom użycia w torbie i nie trafia do skrzyni. |
| 5 i więcej | Na karcie oferty Borys bezpłatnie podaje kolejność działań. |

Przy zmęczeniu w kryjówce można odpocząć 12 h za darmo, również bez serii porażek. Odpoczynek nie obniża rozgłosu. K4 zachowuje własny zegar i blokuje odpoczynek w trakcie umowy. Dostęp do miasta i K4 pozostaje zależny od szkolenia LL-053.

## Warunki umowy

- Kryjówka udostępnia wybór obu układów przy zwykłym terminie 48 h. Pomoc nie zajmuje dodatkowej umowy głównej. Można pozostać przy zwykłym zleceniu. Zmiana pogody w szkicu zachowuje dotychczasowe wydatki, czas i plan. Podczas wizyty i jej kontynuacji układ pozostaje ustalony.
- Poziom pomocy i właściciel są zapisywani z wyborem. Raport zachowuje serię z chwili porażki. Odczyt i wznowienie nie naliczają pomocy drugi raz. Porzucenie oferty jest bezpłatne, wcześniejsze skutki wizyty pozostają. Sukces zeruje serię. Pomoc nie wypłaca gotówki.
- Obie stałe mapy mają K1. Burza obniża złoto z nagrody o 10% przed końcowym zaokrągleniem. Nie obniża XP i reputacji. Przykładowy pełny sukces w zamku na pierwszym poziomie bez zwiadu daje 64 złota, 48 XP i 9 reputacji. Dla przyszłego generatora obowiązuje min(limit rangi, max(1, L−3)). LL-041 podłączy tę regułę, rezerwację pierwszego miejsca przy odświeżaniu losowej tablicy i ochronę trzech pierwszych losowych umów.
- Próbki prognozy i wykonanie skracają zasięg wzroku warty o 40%, także podczas pościgu. Bazowy próg słuchu z tłem miejsca rośnie o 50%, czyli z 250 do 375 przy braku innych szumów. Deszcz usuwa trop zapachowy. Pies wciąż widzi gracza z bliska. Brak danych o wietrze w prognozie nie ujawnia psa.

## Odbiór

[Reguły](../../game/tests/gut/test_storm_rules.gd), [wizyty i zapis](../../game/tests/gut/test_storm_visit.gd) oraz [kryjówka PL/EN](../../game/tests/gut/test_storm_ui.gd) obejmują progi, pogodę, salda, wznowienie, ochronę profilu i rezygnację.

Na Androidzie utwórz postać. Wybierz zwykły dziedziniec, wykonaj jeden zwiad od południa i wyślij domyślny plan. Powtórz do trzech końcowych porażek. Otwórz kryjówkę, wybierz „Burzową noc” i zamek. Wznów grę przed startem i sprawdź nazwę oferty. Po udanym domyślnym planie sprawdź bilans i zniknięcie oferty. Przy czterech porażkach sprawdź potwierdzenie pakowania z wytrychem i jego stan w warsztacie. Przy pięciu sprawdź poradę Borysa.
