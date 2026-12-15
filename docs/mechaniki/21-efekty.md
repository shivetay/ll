# 21. Łączenie premii, kar i efektów czasowych

[Indeks](README.md) · [Wzory](../produkcja/11-wzory.md) · [Karty](../solo/Lockpick-Lords-karty-akcji.md) · LL-006, 007, 017, 018, 022, 023, 033, 035, 039, 068

**Cel gracza.** Przed wydaniem zasobu można ustalić, czy zmieni wynik, co go ograniczy i kiedy zniknie. Na karcie widać wartość końcową i czas. Rozwinięcie na ekranie 16 pokazuje bazę, każdy jawny składnik, powód odrzucenia i nadmiar ponad limit. Dla nieznanych warunków pokaż zakres z podpisem „Brak danych”. Nie potwierdzaj sekretu przez zmianę liczby wierszy.

## Kontrakt obliczeń

Reguły #88 i rozdziału 11 obowiązują również po wczytaniu. Proponowany wpis katalogowy rozszerza [Effect](../start/03-dane.md) o group_id, policy, benefit_direction, eligible_actions, trigger i stacking_limit. Instancja ma source_instance, effect_id, target_id, start, end, clock, remaining_uses i revision. Jeden przedmiot może modyfikować dwa parametry. Klucz usuwania powtórzeń to (źródło, efekt, cel, wystąpienie), a nie samo ID przedmiotu. Wystąpienie nadaje operacja przyznania. Ponowne odczytanie tej operacji zachowuje ID.

| Źródło | Sprawdzenie przed startem | Koniec lub zużycie |
|---|---|---|
| Pochodzenie, stopień, synergia | Przelicz z odblokowanych rang. Wyższy stopień zastępuje poprzedni tylko w grupie zastępowania. | Zmiana zestawu unieważnia wycenę i prognozę. Historia pozostaje bez zmian. |
| Sprzęt | Zgodny slot, dostępny egzemplarz, stan powyżej zera. Osobno sprawdź minimalną trwałość czynności. | Ubytek po określonym zdarzeniu. Zepsucie wyłącza premię od następnej czynności. |
| Forma, odpoczynek | Jedna aktywna premia w grupie, wybór zapisany przy potwierdzeniu | Pierwsza rzeczywista wizyta również po porażce, próba zachowuje premię. |
| Mikstura | Pojemność i wykluczenia przed wydaniem porcji. Alchemia V pozwala na dwa różne efekty. | Rozlicz porcję przy faktycznym użyciu. Okres ważności według zegara definicji. |
| Wskazówka do pojedynczego testu | Identyfikator celu i rodzaj testu muszą się zgadzać | Przy rzucie, np. +20 p.p. do A28 na właściwej teczce. Pominięcie testu zachowuje użycie. |
| Zmęczenie i pogoda | F z migawki, stan miejsca z początku kroku | Zmiana warunków dotyczy następnego kroku. Dostępność celu kontrolowana do końca. |

## Kolejność na granicy kroku

1. Dla czasu t wybierz wpisy z przedziału [start,end) we właściwym zegarze. Minuty świata, sekundy wizyty i liczba użyć są rozłączne. Wygaszenie o t=60 nie odbiera premii trwającej karcie rozpoczętej w 59. Nowa karta w 60 już jej nie dostaje.
2. Zweryfikuj wymagania, zasoby oraz legalność działania. Brak wymogu nie daje 5% szansy. Czynność bez rzutu nie pobiera RNG. W próbie korzystaj tylko z projekcji wiedzy i osobnych strumieni.
3. Usuń duplikaty. Zgrupuj po parametrze, jednostce, trybie i grupie. Odrzuć definicję łączącą różne jednostki pod jedną regułą. Przy remisie wybierz leksykograficznie najmniejsze stabilne ID, niezależnie od kolejności slotów.
4. Zastosuj wybrane dodatki i osobne kary, następnie mnożniki w stałej kolejności grup. Zachowaj dokładny ułamek do końca. Nałóż limity i raz zaokrąglij według 11. Zapisz podstawę, wybrane i pominięte źródła, wynik przed limitem i po nim, wersję zasad oraz ID testu.
5. Przy starcie rzeczywistym utrwal przewidziane koszty, przy rzucie zużyj właściwy znacznik, przy wyniku zastosuj skutki. Przerwanie nie cofa już spełnionego wyzwalacza. Powtórzenie z tym samym visit_id, step_id, attempt i trigger odczytuje poprzedni rezultat. Plan awaryjny korzysta z pozostałych zasobów. Niewykonana gałąź nie pobiera dawki.

## Propozycja reguł grup

| Tryb | Decyzja | Przykład kontrolny |
|---|---|---|
| SUM | Dodaj różne instancje do dopuszczalnej liczby. Nadmiar zastosuj według największej korzyści. | +3 i +4 p.p. z dwóch dozwolonych źródeł daje +7. |
| BEST | Zachowaj największą poprawę danego parametru. Porównuj wielkość korzyści zgodnie z jej kierunkiem. | Skrócenie czasu 15% wygrywa z 10%. Kara F działa osobno. |
| REPLACE | Zastąp poprzednią wersję po zatwierdzeniu nowego wyboru. Użyj rewizji, bez porównywania dat telefonu. | Anulowany wybór wypoczynku pozostawia starą premię. |
| EXCLUSIVE | Pokaż obie wartości i pozostały czas. Przy braku wyboru odmów operacji. | Trzecia mikstura przy dwóch aktywnych nie znika z torby. |
| PRODUCT | Mnożniki niezależnych grup. Każdy tylko raz. | 100 s × 0,8 × 1,1 = 88 s. |

Nie kasuj kar przez grupę BEST. Dla dodatków o różnych znakach użyj oddzielnych grup. Wybór słabszego wariantu przy REPLACE jest dozwolony po pokazaniu utraty. Jeśli gracz zatwierdza dawkę o zerowym skutku po limicie, proponujemy wymagać dodatkowego potwierdzenia.

## Przykłady odbioru

- Szansa 67%, dwie formy +4 i +6 p.p., F52. Wybrana +6, kara −3, wynik 70%. Ponowne podanie tej samej +6 i zamiana slotów nic nie zmieniają. Dla losu 699/1000 sukces, dla 700 porażka.
- F52 i Siła V dają −1,5 p.p. oraz +2,5% czasu. Fizyczne 101 s trwa 104 s, bez Siły V 107 s. Czekanie nadal 101 s.
- Redukcja hałasu 61% przy limicie 55% pokazuje nadmiar 6 p.p. Zmiana sprzętu z −8 p.p. zmniejsza wynik do 53%. Usunięcie limitu w edytorze nie zmienia starego raportu.
- Wykonaj dwa testy tej samej akcji w jednej wizycie. Pierwszy zużywa jednorazową premię przypisaną do teczki. Drugi ma odrębne attempt. Powrót po przerwaniu pierwszego nie tworzy trzeciego rzutu.

W LL-068 porównuj wpływ na skuteczność osobno dla każdej grupy, udział odrzuconych premii i liczbę świadomie zatwierdzonych nadmiarów. Częste odrzucenie kosztownego efektu jest powodem do sprawdzenia opisu i przydatności zestawu.
