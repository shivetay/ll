# ADR 0048 · Raport próbnego planu stref

## Decyzja

W [planerze stref](0047-plan-stref.md) przycisk **Sprawdź plan** otwiera raport tylko dla kompletnego szkicu po zwiadzie. Powrót zachowuje szkic. Telefon odczytuje wyniki przygotowane dla tej oferty, wejścia i metody. Próba nie podpisuje umowy, nie uruchamia licznika i nie zmienia profilu. Release wyklucza katalog podglądu.

[Generator](../../game/solver/trial_reports.gd) odtwarza obsadę dnia wizyty i uwzględnia chwilę zakończenia zwiadu, zmęczenie oraz termin. Każde wejście sprawdza osobno, bo trzy bramy i dwie metody przekraczają limit pięciu planów na wyszukiwanie. Udostępnia jedno użycie narzędzia i jeden wabik. Planer wymaga ich włączenia dla wyważenia lub odwrócenia uwagi. Klucz i ciche podejście nie korzystają z tych zasobów.

Dla znalezionej trasy symulator wykonuje 32 próby. Próg pojedynczego planu LL-029 wymaga przynajmniej 23 sukcesów oraz minimalnego zapasu zależnego od K. Zapas uwzględnia też termin zwrotu klucza. Czas i zapas dotyczą wyłącznie udanych prób. Brak trasy kończy wyszukiwanie przed symulacją. Powtórzenie nie zmienia losowania.

Do raportu w APK trafiają wyłącznie podsumowania objęte sumą kontrolną zestawu. Ścieżki, ziarna, zdarzenia i geometria pozostają w generatorze. Kontrola CI ponownie generuje dane i porównuje wynik z plikiem w repozytorium.

## Kontrola na Androidzie

1. W Debug otwórz **Kryjówka → Tablica próbna → Magazyn** w pierwszym zestawie. Przed zwiadem sprawdzenie powinno być zablokowane.
2. Po zwiadzie wybierz E2 i klucz. Raport powinien pokazać brak trasy bez licznika sukcesów.
3. Wróć do szkicu, zmień wejście na A1 i sprawdź wynik 32/32. Powtórz po użyciu systemowego przycisku Wstecz.
4. Odłóż narzędzie po wybraniu wyważenia. Sprawdzenie powinno być zablokowane. Sprawdź saldo i czas po powrocie do kryjówki.

[Testy raportu](../../game/tests/gut/test_trial_reports.gd) i [ekranu](../../game/tests/gut/test_trial_zone_screen.gd) obejmują kompletność, progi, dotyk, powrót i izolację profilu.

## Korekta po review #158

Każdy wynik, także brak trasy, zawiera identyfikator złożony ze źródła oferty, współrzędnych wejścia i metody. Odczyt sprawdza te dane niezależnie od sumy zestawu. Zamiana raportów między bramami, metodami lub ofertami blokuje podgląd.

Generator wymaga 32 różnych, niepustych ziaren w obrębie planu. Liczbę sukcesów, przyczyny porażek, zakres czasu i minimalny zapas oblicza z próbek. Do APK trafiają wyłącznie wyniki zbiorcze i identyfikatory. Plan może przejść próg mimo częściowych porażek. Przy 0 sukcesów raport pokazuje 0/32, a przy braku trasy pomija licznik.
