# ADR 0030 · Rozliczenie wizyty i całej umowy

Pierwsza część [LL-040](https://github.com/shivetay/ll/issues/40) rozwija [profil](0018-profil.md) i [wizyty K4](0026-wizyty-k4.md). Obowiązują [reguły reputacji](../solo/Lockpick-Lords-reputacja-solo.md) i [progresji](../solo/Lockpick-Lords-progresja-solo.md) z decyzją [o limicie rangi](0002-zakres-solo.md).

## Decyzja

- Złoto postaci zaczyna się od 55 lub 90. Scenariusz M1 oraz K4 mają po 120 własnego złota. Wydatki i zwrot sakiewki pozostają w scenariuszu. Wypłata i grzywna dotyczą profilu. Łup w tych scenariuszach obejmuje księgę lub odpis i dowód uzyskania sygnatury. Oddanie przedmiotu zadaniowego nie tworzy dodatkowej sztuki na sprzedaż.
- Stawki K1 to 65 złota, 42 XP i 8 reputacji. K4.1 zachowuje 154, 86 i 17 z przyjętej karty. Typ uwzględnia już stawka. Roboczo sukces częściowy daje jedną sakiewkę, pełny dwie, nienaruszona pieczęć w K4 dodaje jedną. Dwa obowiązkowe etapy K4 mogą dać premię za pierwsze podejście. Zwrot klucza przy czujności poniżej 25 daje premię za zatarcie śladów. Zwiad dodaje 10 punktów procentowych XP raz. Wersja 2 rozliczenia M1 zapisuje 0, 720 lub 1440 minut zwiadu. Wersja 1 zachowuje 720 minut za ustawioną flagę. Limit wynosi 150%. Przy różnicy co najmniej czterech poziomów na korzyść gracza pozostaje 60% złota, 50% XP i reputacji.
- Kary stosujemy raz za wizytę. Przy schwytaniu liczy się bieżące złoto profilu. Rzut zależy od identyfikatora wizyty. Konfiskacie podlega tylko zabrany własny wytrych, jeśli zostanie inny sprawny wytrych (minimum 10 HP). K4 korzysta ze sprzętu scenariusza. Zachowany dowód daje częściowe XP dopiero po ostatecznej porażce. Porzucenie nie zwiększa serii. Rozgłos uwzględnia aktywne doby i resztę minut. W M1 zwiad uwzględniamy przy rozliczeniu pierwszej wizyty, w K4 przy wykonaniu zwiadu.
- Nowe zamiary M1 zamrażają wersję rozliczenia, poziom i zwiad. Stare raporty zachowują poprzedni mechanizm jednorazowej wypłaty. Odsłonięcie K4 zapisuje skutek razem z raportem. W M1 po odsłonięciu trwała historia pozwala ponowić niezakończony zapis profilu. Raport i poczta czekają na zapis profilu. Bilans pokazuje historyczne saldo po doliczeniu premii Hugona i wymienia tę premię osobno.
- Ochrona obejmie pierwsze trzy przyjęte losowe umowy z generatora LL-041. Obie stałe karty nie zużywają puli. Pomoc po serii porażek opisuje [ADR 0031](0031-burzowa-noc.md). Blokada szkolenia LL-053 pozostaje.

## Kontrola

[Reguły](../../game/tests/gut/test_settlement_rules.gd), [wznowienie M1](../../game/tests/gut/test_player_save.gd), [K4](../../game/tests/gut/test_signature_visit.gd) i [bilans PL/EN](../../game/tests/gut/test_report_screen.gd) sprawdzają rozliczenie. Na telefonie utwórz profil zwykłego pochodzenia i wykonaj bez zwiadu pierwszy domyślny plan zamku. Po odliczaniu otwórz Bilans. Oczekiwane saldo profilu to 127 złota, 48 XP i 9 reputacji. Ponowne otwarcie raportu z poczty i restart nie zmieniają kwot.
