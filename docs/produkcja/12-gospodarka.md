# 12. Bilans gospodarki

[Plan produkcji](README.md) · [GDD 3.0](../start/01-gdd.md)

LL-035, 038, 040, 068. Zmierzyć przepływ złota, dostęp do następnego kontraktu oraz koszt złej decyzji. Prowadzić osobne dzienniki gotówki, własności i czasu. Cena katalogowa łupu nie zwiększa portfela. Rezerwacja ogranicza kwotę dostępną, bez wydatku do chwili rozliczenia.

## Księga operacji

Każdy wpis przechowuje profile_id, op_id, right_id jeśli dotyczy, dzień, źródło, ilość, cenę z chwili transakcji, zmianę gotówki, rezerwację, stan partii przed i po. Łącz wpływy z zadania i sprzedaży po identyfikatorze umowy. Koszt wytworzenia obejmuje zużyte materiały według kosztu nabycia oraz opłatę. W raporcie gotówkowym zakup materiałów księguj przy zakupie, bez drugiego obciążenia przy zużyciu.

| Przykład kontrolny | Saldo | Rezerwacja | Wolne |
|---|---:|---:|---:|
| Start | 100 | 0 | 100 |
| Odłożenie 20 na wizytę | 100 | 20 | 80 |
| Zakup informacji za 10 | 90 | 20 | 70 |
| Wydano 12, zwrócono pozostałe 8 | 78 | 0 | 78 |
| Zamknięcie z prawem do 99, jeszcze bez odbioru | 78 | 0 | 78 |
| Odbiór i ponowne otwarcie listu | 177 | 0 | 177 |
| Sprzedaż partii za 23 i naprawa za 15 | 185 | 0 | 185 |

Kwoty w przykładzie są wektorem testowym. W realnej grze zamroź ceny i typ kontraktu przy przyjęciu. Przy zmianie oferty sklepu przed potwierdzeniem pokaż nową kwotę. Odrzuć transakcję przekraczającą wolne środki. Dla kupna, demontażu, naprawy, transmutacji i sprzedaży wykryj cykl bez czasu, ryzyka ani zużycia zasobu, który daje nieskończone złoto. Sprawdź również kombinacje rabatu, skupu i produkcji wielosztukowej.

## Model odniesienia i stres

[Kontrola liczb](sprawdz.py) odtwarza uproszczony wariant #88. Po szkoleniu L2, postęp poziomu 0, R0. K = min(L,limit). Zwykła umowa za dwie sakiewki bez premii zachowania daje 40+25K złota, 30+12K XP i 6+2K R. Przy K≤L−4 odpowiednio 60/50/50%. Limit rangi nie daje dodatkowej premii. L10, limit 5, K5 → 99 złota, 45 XP, 8 R.

Zasymuluj porażkę co piąte albo co trzecie zamknięcie. W porażce połowa celu daje 1/8 podstawy XP w dół, strata połowy podstawowego R, przez trzy pierwsze umowy połowa tej straty. Po każdej zmianie przelicz rangę z ochroną 85%. W 1.0 oczekuj 125 zamknięć do L30 bez strat, 156 przy porażce co piątą i 244 co trzecią. Wariant z premią pozostaje wyłącznie porównaniem. Liczby nie obejmują wydatków, decyzji ekwipunkowych i rzeczywistych dni.

## Próba w pełnej grze

Porównaj 30, 90 i 180 dni świata przy tych samych ofertach dla stylu oszczędnego, inwestora w warsztat i gracza kupującego informacje. Wybieraj najtańszą osiągalną ofertę, następnie odpowiednio zatrzymaj nadwyżkę, kup pierwsze dostępne ulepszenie albo jedną nową wskazówkę. Każdy zakup pozostawia koszt kolejnej dostępnej umowy. Zapisuj medianę i p90 salda, udział obowiązkowych zakupów, czas do pierwszej rozbudowy i najdłuższy okres bez wypłaty. Przy zerze obserwacji raportuj brak prób.

Próba skrajna zaczyna się przy L10, limicie 5, F100, H100, pustym portfelu i zużytym sprzęcie. Po darmowym odpoczynku musi pozostać wykonalna oferta bez zakupu. Po trzech porażkach dostępna „Burzowa noc”, po czterech sprzęt tymczasowy, po pięciu bezpłatna wskazówka. Pomoc sama nie daje złota. Brak drogi wyjścia, ujemna gotówka lub dwukrotna wypłata blokują odbiór. Roboczy cel dla strat co piątą umowę to 140–165 zamknięć. Inne odchylenia wymagają analizy struktury wydatków.

## Porównanie startu LL-003

**Wybrany wariant testowy** — 55 przy tworzeniu i 65 za [szkolenie](../solo/Lockpick-Lords-systemy.md). Warianty 120 i 160 przy tworzeniu służą porównaniu. Pomijamy premię 10 za sen kota, dodatkowe 35 potomka kupca i zakupy w trakcie szkolenia.

Przyjmujemy trzy różne chronione umowy K2, po jednej wizycie na umowę. Za każdym razem te same ceny, H poniżej 25, bez rabatów, łupu, konfiskaty, reklam i zakupów za pieniądze. To próba wpływu salda przy stałych cenach. W pełnym przebiegu ponowne wizyty i wzrost rozgłosu mogą zmienić wynik.

- [Kalkulator](../solo/Lockpick-Lords-ekonomia-solo.html) dla dwóch sakiewek daje 40 + 25 × 2 = 90 złota. Informacja kosztuje 18, zapasy 18, serwis 5 po zaokrągleniu. Razem 41. Sukces daje 49 netto.
- Przy schwytaniu od salda odejmij 41. Od reszty W pobierz grzywnę według [ochrony pierwszych umów](../solo/Lockpick-Lords-kontrakt.md), czyli zaokrąglij w dół połowę mniejszej z kwot 45 i 15% W. Kalkulator ogólny pomija tę ochronę.
- Sukces i seria schwytanych wizyt to osobne przebiegi od tego samego stanu po szkoleniu. Przerywamy serię, gdy nie można pokryć pełnych 41.

| Przy tworzeniu | Po szkoleniu | Po jednym sukcesie | Po 1. schwytaniu | Po 2. | Po 3. |
|---:|---:|---:|---:|---:|---:|
| 55 | 120 | 169 | 74 | 31 | Brak 10 na próbę |
| 120 | 185 | 234 | 134 | 87 | 43 |
| 160 | 225 | 274 | 171 | 121 | 74 |

**Test po dwóch schwytaniach.** Zostaje 31. Do pełnego zestawu brakuje 10, do zestawu z plotką za 9 brakuje 1. Zamiast zakupu informacji gracz może przeprowadzić własny zwiad. Przy kosztach 23 zostaje 8 przed rozliczeniem wyniku. Sprawdź wykonalność tej ścieżki bez reklamy, zanim odblokuje się pomoc po trzeciej porażce. Przy pustym portfelu nadal wymagana jest oferta bez zakupów.

**Wpływ plotki.** Przy 120 po szkoleniu zastąpienie informacji za 18 plotką za 9 zmniejsza koszt do 32. Sukces daje saldo 178, schwytanie 82. Przy darmowej plotce koszt wynosi 23, a salda odpowiednio 187 i 90. Oszczędność przy zakupie wynosi 9, po schwytaniu różnica maleje do 8 przez wyższą grzywnę. Nie zakładamy poprawy skuteczności. W LL-068 porównaj te same oferty bez reklam, z każdą nagrodą osobno i ze wszystkimi trzema. Rejestruj faktyczną oszczędność na serwisie i premię od sprzedanego łupu.
