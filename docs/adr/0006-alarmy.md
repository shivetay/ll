# 0006 · Alarm i zabezpieczenia zamku w M1

## Kontekst

[LL-019](https://github.com/shivetay/ll/issues/19) wymaga obu pułapek na dostępnych trasach. Gracz ma móc sprawdzić plan bez poznania ukrytych zagrożeń. Domyślna trasa z zachodu omija oba wyzwalacze.

## Decyzja

- Nowy zamek M1 ma `location.security_version = 1`. Zapis sprzed LL-019 zachowuje dawny zestaw interakcji. Wyznaczanie wersji na podstawie blokad pól uzależniałoby widok gracza od ukrytego stanu mapy.
- Linka reaguje na wyjście z południa zwykłą drogą. Hałas wynosi 900/1000. A12 omija pion i korzysta z tego samego korytarza co chód. A09 prowadzi osobnym połączeniem pionowym. Rozpoznanie umożliwia użycie A11 na lince. Odsłonięcie bocznego przejścia pokazuje punkt trasy. A08 przy biurku otwiera do niego drzwi. Płyta w przejściu uruchamia dzwon i alarm 2. Każda pułapka działa raz w wizycie.
- Światło pochodni umożliwia rozpoznanie biegnącego złodzieja w polu widzenia straży. A10 gasi pochodnię. Po wykryciu strażnik najpierw przez 5 s zgłasza alarm, potem rusza do ostatniej widzianej pozycji. Przy alarmie 2 lub 3 rusza od razu. Ostatni ruch i kontakt rozliczamy przed zmianą warty. Kontakt w pościgu obejmuje zamianę pól na tej samej krawędzi.
- Pierwszy alarm 2 uruchamia zegar. Po 180 s zamykają się brama i kanał, po 901 s zaczyna się obława. Schwytanie ma pierwszeństwo przed blokadą wyjścia, a blokada przed ukończeniem A14. Plan B może użyć liny przed obławą.
- Próg odwrotu pozostaje w sekundzie 600. W sekundzie 1800 następuje wykrycie i alarm co najmniej 2. Dokończenie odwrotu po terminie daje spóźnioną ucieczkę. Pozostanie w środku do sekundy 1980 kończy się schwytaniem.
- Poziom alarmu dotyczy jednej wizyty. Powtórka odtwarza stan do wskazanej sekundy i pokazuje razem sygnały z tej samej chwili. Wynik skoku i potwierdzone odkrycia zapisują się razem. Próba na sucho pozostawia wiedzę bez zmian. Echa miasta pozostają w LL-036, psy, wiatr i cywile w LL-020.

## Odbiór na Androidzie

1. Rozpocznij nowe rozpoznanie M1. Sprawdź domyślną trasę z zachodu bez alarmu.
2. W nowej próbie kup mapę i wybierz południe w planerze. Zaznacz pierwszy ruch do biurka. Wstaw kolejno A08 z kluczem, ruch do przejścia i ruch z powrotem do biurka. Zachowaj dalsze kroki.
3. Porównaj próbę ze skokiem. Dopiero wykonanie ujawnia linkę w sekundzie 1 i płytę w sekundzie 35. Oczekiwany wynik to 110 s i alarm 2.
4. Cofnij powtórkę przed otwarcie drzwi i sprawdź stan alarmu. Wróć do rozpoznania i po ponownym uruchomieniu sprawdź oba odkrycia w notatniku.
