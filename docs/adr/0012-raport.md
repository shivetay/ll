# ADR 0012 · Raport i powtórka skoku M1

## Kontekst

[LL-025](https://github.com/shivetay/ll/issues/25) obejmuje zamek i dziedziniec. [Licznik](0011-licznik.md) zapisuje wynik przed ujawnieniem. Gracz powinien móc zrozumieć skutek swoich decyzji i poprawić bieżący plan bez powtórnego rozliczenia.

## Decyzja

- [Ocena](../../game/core/offline/visit_summary.gd) jest osobna od kodu wykonania i stanu umowy. Dostarczenie księgi z pieczęcią na czas daje sukces przy najwyższym alarmie 0–1 i częściowy sukces przy 2–3. Oba wyniki kończą umowę. Schwytanie ma pierwszeństwo. Wyjście bez kompletu albo po czasie jest ucieczką.
- Nowe zamiary M1 mają pole `summary_version`. Wizyta w fazie `committed_hidden` nie trafia do listy raportów. Po ujawnieniu zapis zawiera wynik, rzeczywiste wydatki, zwrot, saldo, zmęczenie, czas wykonania i powrotu, odkrycia oraz jawny plan. Brak nowych wypłat, grzywien i premii. Rozwój, gospodarka i rozliczenie szkolenia należą do LL-033, LL-040 i LL-053.
- Ucieczka i pierwsze schwytanie pozwalają na drugą wizytę, jeśli powrót zmieści się w terminie. W M1 jedna wizyta kosztuje dobę, umowa trwa 48 godzin. Zwiad lub opóźnienie startu odbierają czas na drugą wizytę. Granica jest włącznie z terminem.
- „Popraw krok” tworzy szkic powiązany przez `parent_visit` z ostatnią wizytą bieżącej umowy. Kopiuje intencje i plan B. Godzinę czekania A01 przenosi na nowy dzień. Zachowuje dostępne złoto, zmęczenie, wariant i notatki. Sam upływ doby nie przyznaje wiedzy ze zwiadu. Przygotowanie i potwierdzenie „Ruszamy” nadal są wymagane. W M1 wyposażenie jest zestawem na wizytę zgodnie z [ADR 0010](0010-torba.md).
- Archiwum w Rozpoznaniu zachowuje wszystkie podsumowania od najnowszego, również po resecie scenariusza. Pełne ślady obejmują 10 ostatnich wizyt. Retencję sprawdzamy według pozycji i skrótu, ponieważ identyczne przebiegi mogą mieć taki sam SHA-256. Starsze raporty zachowują dawną ocenę. Archiwalna pozycja bez historycznej mapy jest tekstowa. Oryginalny ekran starszej wizyty nadal obsługuje jej trasę.
- [Odtwarzacz](../../game/ui/plan/report_panel.gd) korzysta ze zweryfikowanego śladu i zapisanych zdarzeń. Przerwany albo brakujący ślad pozostawia podsumowanie i bilans. Animacja startuje w pauzie. „Raport ze skoku” wraca do wyniku z zachowaniem kursora. Nie pozwala pominąć licznika LL-024.

## Alternatywy i konsekwencje

Przeliczenie starej wizyty według nowych reguł mogłoby zmienić wynik i ujawnić informacje zdobyte później. Odczyt zapisanego wyniku zachowuje historyczny stan. Pełna historia animacji bez limitu zwiększałaby zajętość pamięci. Tekstowe raporty nadal zwiększają rozmiar lokalnego zapisu. Pomiar na urządzeniach należy do LL-067.

## Kontrola na Androidzie

1. W Rozpoznaniu rozpocznij skok od razu na dziedzińcu. Sprawdź, że licznik nie pokazuje nowej pozycji. Po odwrocie dotknij przyczyny. Sprawdź pauzę, suwak, poprzednie i następne zdarzenie, prędkości ×1/2/4/8 oraz powrót do raportu.
2. Wybierz poprawę wskazanego kroku. Sprawdź drugi dzień, zachowanie wiedzy i salda. Zamknij i wznów aplikację. Zatwierdź drugą wizytę. Po powrocie nie ma trzeciej próby.
3. W archiwum sprawdź oba wpisy i porównaj bilans przed odtworzeniem i po nim. Sprawdź też nową umowę po resecie i wcześniejszy raport. Historyczny wpis nie może nadpisać szkicu.
4. W zamku wykonaj domyślną trasę. Porównaj sukces z przejściem przez płytę przy alarmie 2. Po zwiadzie i ucieczce sprawdź wyjaśnienie braku czasu. Sprawdź polską i angielską wersję w poziomie.
