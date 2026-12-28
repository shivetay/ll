# ADR 0041 · Wycena losowych ofert

## Kontekst

W dziesiątej części [LL-041](https://github.com/shivetay/ll/issues/41) podgląd [tablicy](0040-sklad-tablicy.md) ma pokazywać, ile daje wykonanie umowy za dwie sakiewki i co grozi po schwytaniu. [ADR 0002](0002-zakres-solo.md) i pierwotna symulacja balansu przewidywały redukcję XP i reputacji także na limicie rangi.

## Opcje i decyzja

Dla L10, limitu K5 i zwykłej kradzieży rozważaliśmy 99 złota, 45 XP i 8 R albo 99 złota, 90 XP i 20 R. Właściciel wybrał drugi wariant. Decyzja zastępuje punkt ADR 0002 o braku premii wyłącznie w wycenie losowych umów.

- Gdy L przekracza limit rangi i K jest równe limitowi, stosujemy 100% XP i 125% R po uwzględnieniu typu. Dotyczy to każdej takiej karty.
- Przy K ≤ L−4 zawsze zostaje 60% złota. Poza powyższym wyjątkiem zostaje wtedy 50% XP i R.
- [Kalkulator](../../game/solver/offer_pricing.gd) stosuje [stawki 14 typów](../../game/data/maps/offer_rates.gd) do podstaw 40 + 25K, 30 + 12K i 6 + 2K. Pilność, Pośpiech lub Burzowa noc mnożą tylko złoto odpowiednio przez 115%, 120% lub 90%. Wybieramy najwyżej jeden z tych wariantów. Każdy wynik zaokrąglamy raz, połówki w górę.

## Konsekwencje

Generator wycenia wyłącznie sprawdzoną kradzież przedmiotu, zwykłą lub z pomocą. Nadal potwierdza jedną wizytę. Kalkulator nie dobiera terminu, pogody ani zleceniodawcy. Nie przyznaje nagród. Stałe M1, K4 i zapis pozostają bez zmian.

W edytorze portfel i liczba wcześniej przyjętych losowych umów są parametrami próby. Brak licznika oznacza zero. Przy 0–2 przyjęciach każda karta pokazuje ochronę następnej umowy. Od trzech przyjęć ochrona wygasa. Oglądanie kart nie zwiększa licznika. Grzywna zależy od portfela, a utrata R i wzrost H to górne wartości z [LL-040](0030-rozliczenie.md) przed ograniczeniem sald. Pomoc zwalnia z kary za porzucenie.

## Kontrola

[Testy wyceny](../../game/tests/gut/test_offer_pricing.gd) sprawdzają stawki, progi i zaokrąglenia. [Testy tablicy](../../game/tests/gut/test_board_pricing.gd) sprawdzają także portfel i ochronę przy zmianie danych w trakcie generowania. [Podgląd](../../game/tests/gut/test_board_preview.gd) sprawdzamy w obu językach.
