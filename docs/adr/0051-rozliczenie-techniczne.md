# ADR 0051 · Rozliczenie kradzieży na profilu technicznym

## Kontekst

W części 20 [LL-041](https://github.com/shivetay/ll/issues/41) autor rozlicza [zapisany wynik](0050-podpisany-skok.md) w edytorze Godota. Decyzja zastępuje odroczenie rozliczenia w ADR 0050 dla wykonanych umów. Profil gracza, scenariusze M0, M1, K4 i próbny skok Debug pozostają poza tym przepływem.

## Decyzja

- **Rozlicz i zamknij** odczytuje raport z dziennika v2. Umowę bez wykonania nadal można zamknąć technicznie bez skutków. Samo odczytanie wyniku nie wypłaca nagrody.
- Sukces przekazuje przedmiot, wypłaca pełną trójkę wartości z podpisanej karty według [ADR 0041](0041-wycena-ofert.md) i zeruje serię porażek. Przyjmujemy dwie sakiewki bez dodatkowych mnożników M1. Obowiązuje spadek rozgłosu o 8 za pełny sukces.
- Przerwanie oznacza utratę łupu i wzrost serii porażek. Raport nie potwierdza schwytania. Stosujemy karę za ucieczkę z [LL-040](0030-rozliczenie.md), z ochroną ustaloną przy podpisaniu. Nie pobieramy grzywny ani nie losujemy konfiskaty.
- Zwiad trwa 720 minut, wizyta 1440. Zegar solo nalicza zmęczenie według czaszek i sekund do zakończenia skoku. Symulator stref nie mierzy obciążenia, więc przyjmujemy brak przeciążenia. Rozgłos uwzględnia pełne doby i pozostałe minuty. Odejmujemy jeden użyty wabik albo 5 HP własnego wytrycha. Wytrych poniżej 10 HP przestaje być wybrany. Pożyczony zestaw nie zmienia własnego sprzętu.
- Księga profilu przechowuje bilans pod identyfikatorem umowy. Po ponownym otwarciu tablicy panel pokazuje ostatnie rozliczenie. Kolejny podpis zachowuje postęp i resztę minut.

## Alternatywy i konsekwencje

Oddzielna wypłata przed generowaniem mogłaby pozostawić zamkniętą umowę bez tablicy. [Archiwum](../../game/solver/board_vault.gd) przygotowuje więc [rozliczenie](../../game/solver/technical_settlement.gd) na kopii stanu i generuje oferty dla nowych sald. Publikuje zmiany w jednej rewizji. Anulowanie, brak rezerwy LL-042 lub awaria przed publikacją pozostawia aktywną umowę z raportem. Po utracie odpowiedzi ponowny odczyt pokazuje już opublikowany bilans. Nie zmieniamy formatu v2.

## Kontrola

W panelu autora przyjmij ofertę, wykonaj ją, następnie wybierz **Rozlicz i zamknij**. Porównaj salda i dzień z nową tablicą. Wczytaj próbę i podpisz kolejną ofertę. [Testy archiwum](../../game/tests/gut/test_technical_settlement.gd), [skutków](../../game/tests/gut/test_technical_effects.gd) oraz [panelu PL i EN](../../game/tests/gut/test_board_archive_preview.gd) sprawdzają ten cykl.

## Porównanie i koniec kalendarza

Porównanie korzysta z dokładnej reputacji zapisanej postaci przy zachowaniu rangi. Zapis porównania zachowuje XP, PU, księgę oraz przyznane nagrody. Jawna zmiana rangi ustawia reputację na jej progu, a zmiana poziomu ustawia początek wybranego poziomu z zachowaniem licznika XP.

Na profilu technicznym podpis wymaga miejsca na 2160 minut i zakończenia przed początkiem dnia 10 000. Gdy po rozliczeniu kolejna pełna umowa już się nie mieści, archiwum publikuje zamknięcie i bilans bez generowania kolejnych kart. Dotyczy to też starszych podpisanych umów. Zachowujemy faktyczny czas zakończenia i pokazujemy ostatni bilans również po ponownym uruchomieniu. [Regresje kalendarza](../../game/tests/gut/test_board_calendar_preview.gd).
