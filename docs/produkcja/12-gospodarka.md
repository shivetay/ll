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

[Kontrola liczb](sprawdz.py) odtwarza uproszczony wariant #88. Po szkoleniu L2, postęp poziomu 0, R0. K = min(L,limit). Zwykła umowa za dwie sakiewki bez premii zachowania daje 40+25K złota, 30+12K XP i 6+2K R. Przy K≤L−4 odpowiednio 60/50/50%. Gdy L przekracza limit i K jest na limicie, pomoc zachowuje pełne XP i mnoży podstawowe R przez 1,25. Obniżka złota zostaje. L10, limit 5, K5 → 99 złota, 90 XP, 20 R.

Zasymuluj porażkę co piąte albo co trzecie zamknięcie. W porażce połowa celu daje 1/8 podstawy XP w dół, strata połowy podstawowego R, przez trzy pierwsze umowy połowa tej straty. Po każdej zmianie przelicz rangę z ochroną 85%. Oczekiwane liczby zamknięć do L30 z pomocą wynoszą 125 bez strat, 153 co piątą, 182 co trzecią. Bez pomocy odpowiednio 125, 156, 244. Liczby nie obejmują wydatków, decyzji ekwipunkowych i rzeczywistych dni.

## Próba w pełnej grze

Porównaj 30, 90 i 180 dni świata przy tych samych ofertach dla stylu oszczędnego, inwestora w warsztat i gracza kupującego informacje. Wybieraj najtańszą osiągalną ofertę, następnie odpowiednio zatrzymaj nadwyżkę, kup pierwsze dostępne ulepszenie albo jedną nową wskazówkę. Każdy zakup pozostawia koszt kolejnej dostępnej umowy. Zapisuj medianę i p90 salda, udział obowiązkowych zakupów, czas do pierwszej rozbudowy i najdłuższy okres bez wypłaty. Przy zerze obserwacji raportuj brak prób.

Próba skrajna zaczyna się przy L10, limicie 5, F100, H100, pustym portfelu i zużytym sprzęcie. Po darmowym odpoczynku musi pozostać wykonalna oferta bez zakupu. Po trzech porażkach dostępna „Burzowa noc”, po czterech sprzęt tymczasowy, po pięciu bezpłatna wskazówka. Pomoc sama nie daje złota. Brak drogi wyjścia, ujemna gotówka lub dwukrotna wypłata blokują odbiór. Roboczy cel dla strat co piątą umowę to 140–165 zamknięć. Inne odchylenia wymagają analizy struktury wydatków.
