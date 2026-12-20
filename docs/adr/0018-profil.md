# ADR 0018 · Księga postaci i próby M1

## Kontekst

[LL-033](https://github.com/shivetay/ll/issues/33) obejmuje rozwój offline. M0 ma trzy lokalne sloty v2, M1 przechowuje osobną historię wizyt. [Zakres solo](0002-zakres-solo.md) określa saldo i progi. [Plan B](0005-plan-b.md) rozdziela dodatkowe reguły między Przebiegłość i Inteligencję.

## Decyzja

Księga korzysta z aktywnego slotu. Wejście do kreatora niczego nie przyznaje. Ostatnie potwierdzenie zapisuje tożsamość, wygląd, pakiet, kontakt i saldo w jednej rewizji. Nowa postać zaczyna z 55 złota, potomek kupca z 90. Przy uzupełnianiu starszej postaci z postępem zachowujemy siedem liczników, stopnie i saldo. Nie odtwarzamy historycznych wypłat. Dla niejednoznacznego XP zapisujemy przesunięcie paska względem zachowanego poziomu. Wcześniejszy pusty profil techniczny może utworzyć postać.

Polecenie z Księgi wiążemy z identyfikatorem profilu, pokoleniem slotu, rewizją i skrótem manifestu z chwili odczytu. Po utracie odpowiedzi sprawdzamy tylko istniejący wpis i skrót operacji. Po usunięciu slot pozostaje usunięty.

W profilach z niepełną historią (`legacy`) każdy nowy próg gildii powyżej zapamiętanej rangi zwiększa licznik `pending_ranks`. Do potwierdzenia historii te PU pozostają poza saldem. Dotyczy to również rzeczywistych pierwszych awansów w takich profilach. Automatycznego rozliczenia zaległości jeszcze nie ma. Premie za kolejne poziomy działają normalnie.

Obowiązuje [tabela poziomów](../solo/Lockpick-Lords-progresja-solo.md). Do 35 PU z poziomów dochodzi do 5 PU za pierwsze awanse gildii. Bieżąca ranga spada ściśle poniżej 85% progu. Najwyższa pozostaje. Przebudowa zwraca koszt aktualnych stopni, zachowuje mistrzostwa i jednorazowe nagrody. Pierwsza jest darmowa, następne kosztują 50 złota za poziom.

Dziewięć prób w księdze ma postać krótkich zagadek planistycznych. Po V należy ustalić kolejność czterech czynności z historii mistrza. Pomyłka pozwala na kolejną darmową próbę. Pierwszy sukces zapisuje mistrzostwo, które określa tytuł i relikt, oraz jednorazowo dopisuje złoto, XP i reputację według [tabeli prób](https://github.com/shivetay/ll/issues/33#issuecomment-7691805749). Zakup VI jest osobną operacją za 4 PU. Pełne mapy mistrzów, wyposażanie reliktów i Sala Legend pozostają w zakresie dalszej produkcji treści.

## Powiązanie ze skokiem

- M0 pozostaje niezależną próbą. Oba warianty M1 zachowują własne 120 złota i sprzęt. Wizyta rozpoczęta po utworzeniu postaci zamraża identyfikator profilu, poziom, pochodzenie i dziewięć stopni. Planer i wykonanie korzystają z tych samych premii. Zmiana postaci podczas odliczania jest zablokowana.
- Dla trwającego starszego zlecenia M1 planer i wykonanie wybierają większy z dwóch limitów planu B, wynikających ze stopni w M1 i w Księdze. Nowe zlecenie rozpoczęte z postacią korzysta wyłącznie z jej limitu. Tylko poprawnie wczytana i wznowiona historia może posłużyć do wypłaty.
- Przyjmujemy [bazową wypłatę K1](../solo/Lockpick-Lords-systemy.md) do czasu pełnych rozliczeń LL-040. Za zamknięcie DONE profil dostaje 42 XP, 8 reputacji i 65 złota. Od L5 przy K1 dostaje 21 XP, 4 reputacji i 39 złota. Bez premii za niską rangę. Nie jest to szkolenie LL-053.
- Ujawniony raport M1 jest dowodem dla głównego slotu. Saldo i identyfikatory odebranych wypłat zapisujemy razem. Przerwa między zapisami pozwala dokończyć operację po wczytaniu. Wcześniejsze raporty bez identyfikatora postaci, próby, skoki w toku i odtworzenia nie dają dodatkowych wypłat.
- Ekran efektów wskazuje stopnie używane w M1. Pozostałe odblokowania są przechowywane dla dalszych mechanik, m.in. alchemii, przebrań i miasta.

## Rozważane opcje i konsekwencje

Wspólny portfel zmieniłby wyniki dotychczasowych scenariuszy i sprawdzanie ich historii. Oddzielne rewizje utrzymują ich zgodność. Odbiór nagrody wymaga zachowania raportów w M1. Usunięcie zapisu technicznego przed rozliczeniem może usunąć dowód.

## Kontrola na telefonie

1. Na oddzielnym urządzeniu testowym otwórz Księgę postaci w poziomie. Zmień kartę i kolor, wróć, sprawdź imię i wybór. Sprawdź czytelność klawiatury, odstępy oraz przyciski w PL i EN.
2. Utwórz postać, uruchom ponownie i sprawdź saldo. Wejdź w każdą ścieżkę i jej efekty.
3. Uruchom próbę w Rozpoznaniu. Saldo pozostaje bez zmian. Ukończ rzeczywisty skok i wróć do Księgi. Otwórz ponownie raport i sprawdź brak kolejnej wypłaty.
4. Po trzech udanych K1 od zera oczekuj poziomu 2, 26/162 XP i 1 PU. Kup Cichy krok i sprawdź hałas w nowym planie. Sprawdź bezpłatną przebudowę i cenę następnej.
5. Otwórz stary szkic M0 i wizytę M1. Przed aktualizacją upewnij się, że APK ma zgodny podpis. APK z gałęzi ma tymczasowy podpis.
