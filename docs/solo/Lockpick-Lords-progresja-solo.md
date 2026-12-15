## Progresja solo • poziomy 1–30

Zakres gry offline obejmuje jedno zlecenie szkoleniowe, potem swobodny wybór działań w kryjówce. Bez kampanii i PvP. Dziewięć pochodzeń i dziewięć ścieżek rozwoju. Progi przyjęte w [LL-003](../adr/0002-zakres-solo.md) podlegają kontroli tempa w LL-068. Zmieniają tabelę XP z §13.3 i zastępują punkty zależne od rozdziałów.

### Poziom, ranga i umiejętności

Poziom zależy od XP, a ranga gildii od reputacji. Poziom nie spada po porażce. Stopnie w ścieżkach kupuje się osobno. Poziom 30 nie wymaga zdobycia rangi Legenda. Podstawowe działania i dostęp do tablicy pozostają dostępne przy zerowej reputacji.

- Start od poziomu 1, 0 XP, 0 PU, 0 reputacji i rozgłosu. Każde pochodzenie ma takie same progi. Samouczek daje 42 XP za zlecenie i jednorazowe 58 XP za naukę. Przy braku wcześniejszych premii gracz kończy z 100 XP łącznie, poziomem 2 i 0/162 XP do kolejnego awansu. Ewentualna nadwyżka zostaje.
- Koszt przejścia z poziomu L na L+1 wynosi 100 dla L=1. Dla L=2–5 to 3 × (30 + 12L), dla 6–15 mnożnik 4, dla 16–29 mnożnik 5. Na 30 pasek pokazuje MAX. Zachowaj sumę zdobytego XP dla statystyk. Nadwyżka nie daje kolejnych punktów, złota ani reputacji.
- Przenieś nadwyżkę przez wszystkie osiągnięte progi. Przykład kontrolny przy poziomie 2 i 150/162 XP. Wypłata 220 XP daje poziom 4, 10/234 XP i dwa punkty za awanse.
- 29 PU za przejścia między poziomami, po 1 dodatkowym PU na poziomach 5, 10, 15, 20, 25, 30 oraz po 1 za każde pierwsze zdobycie pięciu wyższych rang. Razem maksymalnie 40 PU. Bez Legendarnej rangi można wciąż osiągnąć poziom 30 i później zdobyć brakujące PU. Zmiana specjalizacji zwraca tylko faktycznie wydane PU.
- Koszty stopni I–VI to 1, 1, 2, 2, 3, 4 PU. Stopień V otwiera bezpłatną próbę mistrzowską danej ścieżki. Dopiero po jej zaliczeniu można kupić VI za 4 PU. Stopnie nie wymagają złota ani obowiązkowego treningu. Trzy pełne specjalizacje kosztują 39 PU. [Dziewięć ścieżek](https://github.com/shivetay/ll/issues/33#issuecomment-7691604819).

### Pełna tabela

PU w ostatniej kolumnie obejmują awanse i premie poziomowe przed wydatkami. Do tego dolicz 0–5 za rangi.

| Poziom | Łączne XP od | XP do awansu | PU bez rang |
|---:|---:|---:|---:|
| 1 | 0 | 100 | 0 |
| 2 | 100 | 162 | 1 |
| 3 | 262 | 198 | 2 |
| 4 | 460 | 234 | 3 |
| 5 | 694 | 270 | 5 |
| 6 | 964 | 408 | 6 |
| 7 | 1372 | 456 | 7 |
| 8 | 1828 | 504 | 8 |
| 9 | 2332 | 552 | 9 |
| 10 | 2884 | 600 | 11 |
| 11 | 3484 | 648 | 12 |
| 12 | 4132 | 696 | 13 |
| 13 | 4828 | 744 | 14 |
| 14 | 5572 | 792 | 15 |
| 15 | 6364 | 840 | 17 |
| 16 | 7204 | 1110 | 18 |
| 17 | 8314 | 1170 | 19 |
| 18 | 9484 | 1230 | 20 |
| 19 | 10714 | 1290 | 21 |
| 20 | 12004 | 1350 | 23 |
| 21 | 13354 | 1410 | 24 |
| 22 | 14764 | 1470 | 25 |
| 23 | 16234 | 1530 | 26 |
| 24 | 17764 | 1590 | 27 |
| 25 | 19354 | 1650 | 29 |
| 26 | 21004 | 1710 | 30 |
| 27 | 22714 | 1770 | 31 |
| 28 | 24484 | 1830 | 32 |
| 29 | 26314 | 1890 | 33 |
| 30 | 28204 | — | 35 |

### Rozliczenie kontraktu

- K to poziom zlecenia. Baza XP = 30 + 12K. Zastosuj mnożnik typu zgodnie z [ekonomią](https://github.com/shivetay/ll/issues/35#issuecomment-7692917570), następnie dodaj do mnożnika sakiewek 0,8 / 1 / 1,2 premie za zwiad 0,10, sukces za pierwszym podejściem 0,15 i zatarcie śladów 0,10. Łącznie najwyżej 1,50 po typie. Cele dodatkowe wpływają na ocenę tylko raz. Przy K=10, typie bazowym, dwóch sakiewkach i zwiadzie wynik to 165 XP.
- Dla K ≤ L−4 po premiach zostaje 50% XP i reputacji oraz 60% złota. Zaokrąglaj dodatnie wartości dopiero na końcu, połówki w górę. Samouczek ma stałą wypłatę.
- Porażka daje 25% bazowego XP po typie za faktycznie zaliczoną część obowiązkową, w dół. Udziały etapów sumują się do 100%. Brak zaliczonych etapów daje zero. Ustalaj udział raz na zamknięty kontrakt. Powroty, powtórki, próby na sucho, odświeżanie ofert i ponowne otwarcie raportu nie przyznają XP.
- Identyfikator rozliczenia chroni XP, złoto, reputację, progi i nagrody przed powieleniem. Zapis atomowy przed prezentacją wyniku. Nie przeliczaj starych zapisów z bieżącego salda PU. Przy nieznanej historii zachowaj zdobyte poziomy, umiejętności i saldo, oznacz dane do migracji zamiast ponownej wypłaty.

### Rangi i dostępność ofert

| Ranga | Reputacja | Maks. poziom oferty |
|---|---:|---:|
| Pętak | 0 | 5 |
| Kieszonkowiec | 100 | 5 |
| Włamywacz | 300 | 10 |
| Rabuś | 700 | 15 |
| Mistrz cienia | 1500 | 22 |
| Legenda | 3000 | 30 |

Spadek dopiero poniżej 85% progu. Pierwsze osiągnięcie danej rangi zapisuj trwale, również przy kilku awansach naraz. Ponowny awans nie wypłaca PU.

Na limicie rangi stosuj te same zasady naliczania nagród. Dla L=10, limitu 5 i K=5 dwie sakiewki bez premii w typie bazowym dają 45 XP, 8 reputacji i 99 złota. Nadal zapewnij wykonalną ofertę bez zakupów. Ochrona pierwszych trzech umów i pomoc po porażkach pozostają niezależne od rangi.

### Po poziomie 30

Pozostają wybieralne zlecenia, awanse gildii, relacje, próby mistrzowskie, kolekcje i rozbudowa kryjówki. Gracz nadal zarabia i płaci za wyposażenie. Limit XP nie zamyka dostępu do nowych ofert ani kolejnych nagród gildii.

## Wyniki symulacji i kryteria kalibracji

501 powtarzalnych przebiegów na scenariusz, po samouczku, bez kosztów i testów na graczach. Jedna próba to zamknięty kontrakt. Bazowy typ ×1, dwie sakiewki, skuteczność stała, kontrakt ograniczony rangą, porażka po połowie celu ze schwytaniem. Nie symulujemy doboru przez gracza ani zmian ekwipunku. Wyniki to hipotezy do testów.

| Wariant | Sukces | Premia XP | K względem L przed limitem | Mediana prób | P10–P90 |
|---|---:|---:|---:|---:|---:|
| §13.3 bez pomocy | 75% | 10% | 0 | 873 | 857–893 |
| Nowe progi bez pomocy | 75% | 10% | 0 | 183 | 158–216 |
| Nowe progi z pomocą | 75% | 10% | 0 | 151 | 143–161 |
| Ostrożny start z pomocą | 60% | 0% | −1 | 212 | 198–228 |
| Weteran z pomocą | 90% | 20% | +1 | 114 | 110–118 |

Nowe progi wymagają 28 204 XP zamiast 189 029. Przy 10 minutach na rozliczony kontrakt standard bez premii za niską rangę to około 30,5 godziny. Poziom 3 wymaga 162 XP od awansu na poziom 2, zamiast 283 ze starej makiety. Mediana 183 przy skuteczności 75% przekracza cel 140–165. LL-068 ma sprawdzić tempo w pełnej grze. Warianty z pomocą służą wyłącznie do porównania. Przy 100% powodzenia, dwóch sakiewkach i zerowych premiach kontrola daje 125 prób bez pomocy.
