# ADR 0027 · Obieg kluczy w symulacji

## Kontekst

Pierwsza część [LL-039](https://github.com/shivetay/ll/issues/39) dotyczy A15–A18 z [katalogu kart](../solo/Lockpick-Lords-karty-akcji.md). Zgodnie z [zakresem 1.0](0002-zakres-solo.md) grywalna talia pozostaje przy A01–A14.

## Decyzja

- [Scenariusz](../../game/sim/visit/key_visit.gd) dostaje przygotowany stan miejsca, profil i ziarno. Pracuje na kopii. Kolejna wizyta przejmuje stan przedmiotów, torby, zamków, wzorów i czujności w pamięci. Reakcje, alarm, harmonogram kontroli i próby dotyczą jednej wizyty. Format zapisu profilu pozostaje bez zmian.
- Przedmiot ma jednego bieżącego posiadacza. Przeniesienie do torby zapamiętuje źródło zwrotu. Masa i slot zmieniają się razem z posiadaczem na końcu akcji. Kontrola w tej samej sekundzie następuje po transferze. Wykrycie braku daje +30 czujności raz na epizod. Zwrot wykrytego braku daje −10 raz.
- A17 przy haczyku nie wymaga rzutu. W kieszeni stosujemy test dostępu jak w A15. W obu wariantach oryginał pozostaje na miejscu. W scenariuszu przyjmujemy po jednej jednostce masy za porcję wosku i wzór. Wosk schodzi na początku, wzór powstaje po ukończeniu. Zmiana wersji zamka wyklucza użycie klucza i zamówienie kopii. Zakup u kowala pozostaje poza scenariuszem.
- Plan B korzysta z kolejności reguł i rejestru decyzji LL-018. Symulacja wykonuje ograniczone ponowienia, zaznacza odwrót lub zwraca wybraną akcję do dalszej obsługi. Nie uruchamia planera ani ruchu M1.
- Na początku wizyty kontrola w sekundzie zero poprzedza pierwszą kartę. W trakcie karty symulacja sprawdza kontakt co sekundę. Harmonogram aktualizuje pozycję lub dostępność aktora między wywołaniami `advance_to`. Szansa jest stała od początku, a dopiero ukończenie akcji pobiera los. Po utracie celu plan B pomija ponowienie. Konfiguracja przekraczająca limity profilu prowadzi przy błędzie do odwrotu.
- Przeterminowany odcisk można zastąpić w jego slocie. Przerwanie zachowuje stary wzór i koszt wosku.

## Kontrola

[Próby kieszonkowe](../../game/tests/gut/test_key_pocket.gd), [transfer i czujność](../../game/tests/gut/test_key_visit.gd) oraz [odciski](../../game/tests/gut/test_key_imprint.gd) obejmują obie gałęzie, przerwania i zmianę stanu między wizytami. [Regresje](../../game/tests/gut/test_key_regressions.gd) sprawdzają też przerwania i limity planu B. Test schematu sprawdza odrzucenie każdej z czterech kart przez M1.
