# ADR 0002 • Zawartość i finansowanie solo 1.0

## Kontekst

[ADR 0001](0001-solo.md) ustala pętlę offline. [LL-003](https://github.com/shivetay/ll/issues/3) oddziela zawartość na premierę od pełnego katalogu projektowego. Zakres poniżej zatwierdził właściciel 15 grudnia 2026.

## Decyzja

- Jedno szkolenie, 10–12 lokalizacji, około 30 niezależnych zleceń, dwa sprawdzone podejścia na lokalizację i co najmniej 40 prefabów.
- Wersja 1.0 obejmuje [akcje A01–A14](../solo/Lockpick-Lords-karty-akcji.md). A15–A26 z LL-039 oraz A27–A40 zostają na później.
- Na potrzeby balansu zwykła postać dostaje 55 złota przy tworzeniu i 65 za szkolenie. Premia za sen kota wynosi 10, pochodzenie kupieckie dodaje 35 przy tworzeniu. Przy braku wydatków daje to 120 lub 130 dla zwykłej postaci i 155 lub 165 dla potomka kupca.
- W 1.0 gra jest bezpłatna. Jedynym źródłem przychodów są reklamy z nagrodą. Plotka, naprawa i premia u pasera mają trzy niezależne limity, po jednym odbiorze dziennie. Gracz poznaje korzyść przed każdą reklamą i sam ją uruchamia. Mikropłatności za kosmetykę i przedmioty pozostają planem po premierze.

## Rozwój i mechaniki

- Obowiązuje [tabela poziomów](../solo/Lockpick-Lords-progresja-solo.md). Do L30 potrzeba 28 204 XP. Z awansów pochodzi 29 PU, z co piątego poziomu 6 PU, z pierwszego zdobycia wyższych rang gildii 5 PU. Maksimum wynosi 40 PU.
- Progi reputacji to 0, 100, 300, 700, 1500 i 3000. Ranga spada dopiero poniżej 85% progu. Utrata rangi zachowuje PU, ponowne zdobycie ich nie powiela. Niska ranga nie daje premii. Przy K ≤ L−4 pozostaje 60% złota, 50% XP i reputacji także na limicie ofert. Nadal można odpocząć i przyjąć osiągalne zlecenie bez wydatków.
- Dziewięć ścieżek ma po sześć stopni w cenach 1, 1, 2, 2, 3 i 4 PU. Stopień V otwiera bezpłatną próbę danej ścieżki. Dopiero jej zaliczenie pozwala wydać 4 PU na VI. Wszystkie dziewięć prób jest w 1.0. Trzy pełne specjalizacje kosztują 39 PU.
- Trening jest opcjonalny. Daje „W formie” i [limitowane XP](../solo/Lockpick-Lords-trening.md). Naprawy dotyczą narzędzi wielorazowych. Gildia jest dostępna przez miasto, pocztę i tawernę.
- Planer punktowy, neutralne odliczanie 30–180 s bez pomijania i opcjonalna powtórka. Wynik utrwalamy przed odliczaniem. Wznowienie nie uruchamia kolejnej symulacji ani wypłaty.
- Do bety wchodzą psy, wiatr i cywile, audio, biblioteka, „Poufne sprawy” i lokalne wznowienie. Przebrania pozostają poza 1.0.

## Rozważane warianty

Dawna dopłata 40 × stopień² kosztowałaby 3640 złota za całą ścieżkę. Wybrano wyłącznie PU i próbę na VI. Wariant z premią na limicie rangi przyspiesza awanse, ale uzależnia wynagrodzenie za ten sam kontrakt od ograniczeń dostępu do ofert.

Mniejsza pula 5–6 lokalizacji ogranicza różnorodność zleceń. Pełne 40 kart rozszerza zakres testów generatora i balansu. Jednorazowy zakup gry oraz wariant bez przychodów nie realizują wybranego modelu.

## Konsekwencje i odbiór

- LL-068 mierzy cel 140–165 zamkniętych kontraktów od L2 do L30. [Kontrola deterministyczna](../produkcja/19-testy.md) daje 156 przy porażce co piąty raz i 244 co trzeci. [Kalkulator](../solo/Lockpick-Lords-progresja-solo.html) przy 75% sukcesów, premii XP 10% i dwóch sakiewkach daje medianę 183 w 501 przebiegach. Przekroczenie celu o 18 umów wymaga kalibracji. To dwa różne scenariusze.
- LL-033 i LL-054 muszą wykazać użyteczny skutek każdego kupowanego stopnia oraz wykonalność dziewięciu prób w ramach A01–A14. Efekty wymagające kart po premierze potrzebują wariantu zastępczego przed udostępnieniem stopnia.

- LL-041, 042 i 054 sprawdzają oba podejścia przy dostępności wyłącznie A01–A14. Odrzuć ofertę, której rozwiązanie wymaga odłożonej karty. Sprawdź również opisy zdolności, przedmioty i szkolenie. Przykład K4 z A28, A30 i A31 nie może trafić do puli 1.0 w tej postaci.
- LL-061 wchodzi do odbioru bety. LL-043, 060 i 075 pozostają odłożone. PvP, ligi i obowiązkowe konto pozostają poza zakresem. M0 działa bez SDK.
- W trybie samolotowym oraz po odmowie reklamy gracz może kontynuować grę. Sprawdź niedostępność usługi, przerwanie i dwukrotny sygnał przyznania nagrody. Powtórzenie nie daje drugiej wypłaty.
- [Porównanie ekonomii](../produkcja/12-gospodarka.md#porównanie-startu-ll-003) uzasadnia test dostępności tańszych ofert. [Plan monetyzacji](../wydanie/37-monetyzacja.md) określa zakres integracji i testów.
