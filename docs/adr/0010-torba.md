# ADR 0010 · Torba i sakiewka M1

## Kontekst

[LL-023](https://github.com/shivetay/ll/issues/23) wprowadza przygotowanie w zamku i na dziedzińcu M1 z harmonogramem. Dawniej każda akcja miała dostęp do stałego zestawu i całego portfela. Starsze zapisane zamiary muszą dawać taki sam wynik po aktualizacji.

## Decyzja

- [Katalog M1](../../game/data/loadout.gd) jest wspólny dla obu wariantów. Cztery miejsca, udźwig 10. Księga waży 3 i zajmuje miejsce po ukończeniu A13. W M1 nie ma uprawnienia do przekroczenia udźwigu.
- Roboczy zapas na scenariusz to jedno narzędzie o trwałości 2 i masie 2, trzy wabiki po 1, jeden ładunek snu o masie 1, dwie liny po 2 i klucz o masie 1. Jeden rodzaj zajmuje jedno miejsce. Zużyte narzędzie pozostaje w torbie. Ostatnia zużyta sztuka ze stosu materiałów zwalnia miejsce. Wymogi kwitu i arkusza dotyczą innego kontraktu.
- Do pierwszej ręcznej zmiany torba podąża za planem. Potem szkic pamięta wybór. „Spakuj wymagane” ponownie wylicza i ustawia minimalny zestaw, bez zakupów. „Wróć do planu” pozwala sprawdzić próbę i prognozę przed startem. Porównanie A/B zachowuje zestaw każdego planu osobno.
- [Obliczenie wymagań](../../game/sim/plan/loadout.gd) uwzględnia koszty wspólne i maksima dla poszczególnych zasobów po rozgałęzieniach. Ponowienie wymaga pokrycia zużytej próby. To ostrożna rezerwacja według kart i reguł. Nie przewiduje faktycznej obecności straży ani tego, czy w konkretnym przebiegu alarm przerwie plan wcześniej.
- Łapówka A06 kosztuje 20. Zapas 20% jest opcjonalny. „Ruszamy” zatwierdza szkic i rezerwację w jednym zapisie. W fazie zamiaru inne wydatki są zablokowane. Wykonanie rozporządza tylko sakiewką. Po skoku portfel to wolne złoto i niewydana część sakiewki, także po schwytaniu. Raport z wydatkiem i zwrotem oraz zwolnienie rezerwacji są jednym zapisem.
- Prognoza obciążenia uwzględnia miejsce na księgę. Po wizycie liczy się rzeczywista szczytowa masa. Do 75% udźwigu dodatkowy koszt wynosi 0, powyżej do 100% wynosi 4 F. A09 i A14 uwzględniają masę w chwili działania.

## Alternatywy i konsekwencje

Pobranie całej sakiewki przed skokiem wymagałoby osobnego zwrotu przy odzyskiwaniu zapisu. Rezerwacja w istniejącym zamiarze pozwala uniknąć drugiego rozliczenia. Starszy zamiar bez torby używa dawnych zasobów, a po otwarciu starego szkicu planer proponuje zestaw przed nowym startem. M0 i wizyty bez harmonogramu zachowują poprzedni przepływ. Magazyn między kontraktami, naprawy, rozwój postaci i licznik mają oddzielne zadania.

## Kontrola na Androidzie

1. W Rozpoznaniu wybierz zamek lub dziedziniec. Otwórz plan i wybierz „Dalej”. Sprawdź ekran w PL i EN.
2. Dodaj narzędzie, klucz, linę i ładunek snu. Przy domyślnej trasie zabraknie miejsca na księgę. „Spakuj wymagane” powinno przywrócić „Ruszamy”.
3. Wybierz dwie liny i klucz. Sprawdź masę 5, szczyt 8 i +4 F. Wróć do planu, wykonaj próbę, zamknij aplikację i wznów szkic. Portfel powinien pozostać bez zmian.
4. Dla jednej łapówki sprawdź minimum 20 i sugestię 24. Przy 19 start jest zablokowany. Po wydaniu 20 z 24 raport pokazuje zwrot 4. Ponowne otwarcie raportu nie zmienia salda.
