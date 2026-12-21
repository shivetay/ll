# ADR 0020 · Warsztat, własne wytrychy i trening

## Kontekst

[LL-035](https://github.com/shivetay/ll/issues/35) dotyczy gospodarki solo offline. Opis zgłoszenia i [ustalone saldo](0002-zakres-solo.md) podają różne kwoty. Obowiązuje decyzja właściciela o zachowaniu 55 złota, 90 dla potomka kupca i osobnych 120 złota w M1. [Kryjówka](0019-kryjowka.md) udostępnia warsztat i ćwiczenia. Do LL-053 miasto i ekwipunek wymagają szkolenia również w debug APK.

## Decyzja

- Skrzynia pokazuje zapasy. Warsztat pozwala przeglądać egzemplarze, wskazać wytrych na skok, wrócić do wypożyczenia, naprawić, sprzedać, kupić materiał lub wykonać jedną sztukę. Bez postaci przycisk prowadzi do kreatora. Utworzenie postaci, migracja i ponowne wejście nie przyznają dodatkowego złota.
- W zapisie v2 opcjonalne `state.goods` należy do profilu. Przy braku pola liczbę wytrychów czytamy z dotychczasowej wyprawki. Pierwsza operacja utrwala numery egzemplarzy. Wypożyczenie pochodzi ze scenariusza i nie występuje w zapasach. Numer wyprodukowanego wytrycha rośnie również po sprzedaży.
- Widok potwierdzenia podaje zmianę salda. Operacja sprawdza ponownie profil, rewizję, zasoby i blokady. W jednej rewizji zapisujemy wynik wraz z pozycją dziennika. Po utracie odpowiedzi sprawdzamy skrót polecenia. Ostatni sprawny, wybrany lub używany wytrych jest chroniony przed sprzedażą.
- Oba warianty M1 zachowują dotychczasową masę, jedno miejsce i dwa użycia narzędzia. Wybrany egzemplarz zastępuje wypożyczenie tylko w spakowanej torbie. W zamiarze wizyty utrwalamy ID profilu, numer wytrycha, premię i formę. A08 i A11 korzystają z tych samych premii w prognozie i wykonaniu. Do końca wizyty egzemplarza nie można naprawić ani sprzedać. Pozostałe przedmioty pozostają dostępne. Wypożyczenie jest domyślne.
- Ujawniony raport M1 stanowi podstawę jednorazowego rozliczenia. Za faktyczne użycie ubywa 5 ze 100 trwałości. Do 25 włącznie premia jest o połowę mniejsza, w dół. Poniżej 10 automatycznie wraca wypożyczenie, aby zapewnić środki na dwie próby. Naprawa kosztuje 20% ceny bazowej pomnożone przez brakujący ułamek trwałości, w górę. Próba, M0, powtórka i starsze raporty bez danych sprzętu nie zużywają prywatnych narzędzi.

## Parametry do sprawdzenia w LL-068

Na potrzeby pierwszej grywalnej wersji przyjęto dwa znane schematy ręczne na stole I i limit 40 wytrychów oraz 40 sztuk każdego materiału. To zakres roboczy przed rozbudową katalogu i sklepów LL-036. Ceny materiałów i zasady odsprzedaży pochodzą z [warsztatu](../solo/Lockpick-Lords-warsztat.md) i [magazynu](../solo/Lockpick-Lords-magazyn.md). Skład, opłaty, cena stalowego wytrycha i premie są propozycją do balansu.

| Produkt | Materiał | Opłata | Baza | Premia do testu |
| --- | --- | ---: | ---: | ---: |
| Wytrych ucznia | 1 miedź za 8 | 2 | 12 | +1 pp |
| Wytrych stalowy | 1 stal za 14 | 6 | 32 | +3 pp |

Rabat profilu do 20% obniża cenę zakupu materiału zaokrąglaną w górę. Najpierw zużywamy najstarszą partię. Skup materiałów daje 40% bazy, wytrychów 30% bazy z uwzględnieniem trwałości, w dół. Produkt własny ma dodatkowy pułap 40% faktycznie poniesionego kosztu. Sprzedaż nie korzysta z rabatu zakupowego.

## Trening

Pierwszy poziom sali jest darmowy od utworzenia postaci. W Ćwiczeniach pozostają próby mistrzowskie. Osobny trening obejmuje siedem kart z testem w M1. Sesja trwa 15 rzeczywistych minut, nie przesuwa zegara świata, daje +3 pp na wybraną kartę w następnej rzeczywistej wizycie i zastępuje poprzednią formę. Decyduje identyfikator sesji. Zakończenie treningu po starcie skoku nie zabiera nowej premii podczas rozliczenia trwającej wizyty.

Na dobę gry przysługują trzy sesje. W obecnym M1 każda rzeczywista wizyta trwa dobę, więc odświeża limit. Pierwsze ćwiczenia dają 0 XP. Zamknięcie kontraktu, także nieudanego, daje jedno niekumulowane uprawnienie do 5 × poziom XP według poziomu przy rozpoczęciu treningu. Wizyta pośrednia i próba nie przyznają uprawnienia. Szkolenie początkowe pozostaje w LL-053.

## Alternatywy i konsekwencje

Wspólny portfel zmieniłby wyniki dotychczasowych scenariuszy. Zapis sprzętu w profilu i rozliczanie według ID wizyty zachowują portfel M1 i historię. Czas treningu liczymy monotonicznie. Pozostały czas zapisujemy co około 30 sekund i przy przejściu w tło. Przy zabiciu procesu wznowienie następuje od ostatniego zapisu, co może wydłużyć trening o niezapisany fragment. Zmiana daty urządzenia nie przyspiesza sesji.

## Kontrola na Androidzie

1. Utwórz postać i otwórz Kryjówkę → Warsztat. Sprawdź saldo, 3 wytrychy lub 6 u ucznia ślusarza i domyślne wypożyczenie.
2. Anuluj zakup miedzi, kup ją, wykonaj wytrych i uruchom grę ponownie. Bez rabatów koszt łączny wynosi 10, sprzedaż daje 3.
3. Wybierz własny wytrych. W zamku i na dziedzińcu dodaj A08 z wytrychem przy pieczęci. Wykonaj próbę, potem skok. Podczas licznika wróć do warsztatu i sprawdź blokadę używanego egzemplarza. Po jednym użyciu oczekuj 95/100. Naprawa wytrycha ucznia kosztuje 1.
4. Otwórz Ćwiczenia → Trening. Sprawdź odliczanie po przejściu do tła, premię w planerze i brak drugich XP po wznowieniu. Obejrzyj raport jeszcze raz i sprawdź trwałość oraz saldo.
