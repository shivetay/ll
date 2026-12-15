# 26. Rejestr zasobów produkcyjnych

[Plan wydania](README.md) · LL-014, LL-026, LL-055, LL-057, LL-070

[Rejestr roboczy](zasoby.csv) wiąże zasób ze źródłem, partią, wymaganym dowodem odbioru i statusem. Zawiera 382 wpisy [grafiki](../produkcja/grafika.csv), 42 wpisy [dźwięku](../produkcja/audio.csv) i pozycje wydawnicze. Liczba wpisów nie jest liczbą plików. Zestaw portretowy obejmuje sześć ekspresji, prefab jest montażem, widok wymaga kompozycji i kontroli tekstów.

Wspólnym kluczem wydania jest asset_key w formie źródło/ID. Przykład grafika/M01 oznacza ławę, audio/M01 motyw kryjówki. Zakres M01–M10 występuje w obu katalogach. Przy imporcie zawsze wymagaj rodzaju źródła, a lokalne ID pozostaw zgodne z definicjami gry.

## Zakres i odpowiedzialność

| Pakiet | Co zlecić | Dowód przed zamknięciem |
|---|---|---|
| M1 • 57 pozycji wizualnych | 38 ikon, 12 sekwencji ruchu, zamek F12, 4 kompozycje i 2 kroje | Działający planer i raport z tym samym położeniem pól. Font pokrywa PL/EN. |
| M2 • 265 pozycji wizualnych | 26 ikon, 51 ekranów, 72 obiekty, 48 prefabów, 36 archetypów, 13 wnętrz, 11 rodzin kafli, 8 masek | Podgląd dozwolonych stanów, warstw, obrotów i kierunków |
| M3 • 60 osób | 360 ekspresji. Oddzielny identyfikator portretu i roli w symulacji | Arkusze, powiązania i anonimowy wariant przed poznaniem |
| S01–32 i M01–10 | 6 UI, 13 czynności, 9 sygnałów, 4 tła, 10 motywów | Odsłuch, napisy, przydział kanału i suma pliku po imporcie |
| Wydanie | Marka, ikona, start, grafika promocyjna, prawdziwe kadry w obu językach, opisy i dokumenty | Powiązanie z konkretnym RC, zgoda na publikację, zgodność z zawartością |

## Cykl jednej pozycji

1. Autor wybiera stabilne ID, sprawdza istniejące warianty i opisuje brak. Dalsze przedmioty, receptury, stroje i dialogi otrzymują wiersze po zatwierdzeniu katalogów. Kontroluj różnicę między listą ID użytych przez wydawaną paczkę a rejestrem. Brak lub podwójne mapowanie blokuje odbiór.
2. Przygotuj źródło edytowalne oraz eksport. Dołącz autora, pochodzenie, dokument licencji, dopuszczalne modyfikacje, wymagane uznanie autorstwa, wersję, docelową ścieżkę i SHA-256. Dla atlasu podaj także region lub klucz klipu. Brak dowodu praw pozostawia status planowany.
3. Grafik lub realizator przekazuje podgląd. Integrator kontroluje parametry rozdziałów 28–29. QA przypina build oraz dowód na telefonie. Proponowane stany planned → study → imported → checked → accepted. Zmiana sumy cofa odbiór do imported. Pominięcie w wersji wymaga wpisu deferred z uzasadnieniem i usunięcia zależnych odwołań.
4. Przed zamrożeniem wyeksportuj listę accepted dla danego zakresu. Porównaj z rzeczywistym pakietem i listą autorów w grze. Wątpliwa licencja, zasób zastępczy na widocznej ścieżce albo brak wymaganego wariantu wracają do właściciela paczki.

Puste kolumny w rejestrze oznaczają brak dowodu. Dzisiejsze materiały #89 i szkice 35–36 służą wyborowi kierunku. Nie przechodzą automatycznie do wydania.
