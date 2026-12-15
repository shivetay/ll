# 35. Ikona i ekran startowy

[Plan wydania](README.md) · LL-014, LL-031, LL-053, LL-057, LL-070

## Znak Ravengradu

Miedziana kłódka z jasnym otworem w kształcie kropli, cztery nity i ciemny pierścień na kamiennym tle. Rozpoznawalność opiera się na sylwetce i jasnym środku. Wariant do oceny utrzymuje mokry łupek, okopcone mury i małe źródła ciepłego światła. Nie zmieniono istniejącego icon.svg ani sceny Boot.

![Roboczy znak Lockpick Lords](ikona.png)

[Ikona sklepu](ikona.png) powstała na siatce 64 × 64 i została wyeksportowana do PNG RGBA 512 × 512. Sprawdź wielkość do 1024 KB według [wymagań materiałów Play](https://support.google.com/googleplay/android-developer/answer/1078870?hl=en). Zachowaj kwadratowe krawędzie źródła. Nie dopisuj nazwy, ceny ani odznak. Porównaj przy 48, 36 i 24 px. Jeżeli pierścień zlewa się z kamieniem, w wariancie małym uprość fakturę i usuń nity przed zmianą kształtu środka.

Launcher wymaga osobnego przygotowania. [Android opisuje warstwy adaptacyjne](https://developer.android.com/develop/ui/compose/system/icon_design_adaptive) na obszarze 108 × 108 dp z rdzeniem o średnicy do 66 dp. Przód obejmie kłódkę, tło kamień, monochromatyczny wariant samą sylwetkę z wycięciem. Sprawdź maskę koła, kwadratu z zaokrągleniami i wariant systemowy z motywem. Nie wycinaj launchera automatycznie z gotowej planszy sklepowej.

## Pierwsze uruchomienie

![Plansza startowa z panoramą miasta](start.png)

[Panorama 1280 × 720](start.png) stanowi poglądowy kadr 44. Docelowo wydziel tło, znak i tytuł. Przy 21:9 przedłuż dachy na boki, bez rozciągania napisu. W centrum zachowaj czytelną sylwetkę. Pasek stanu i komunikaty PL/EN są osobnymi elementami kontrolki, nie częścią bitmapy.

1. Po starcie systemowym otwórz statyczny kadr bez sztucznego czasu oczekiwania. Załaduj język, preferencje, ustawienia ruchu i audio przed uruchomieniem opcjonalnych efektów.
2. Przygotuj indeks profili. Pierwsze wejście bez bohatera otwiera 45 z wyróżnioną nową grą. Poprawny profil umożliwia kontynuację. Techniczny pusty profil nie może pominąć kreatora.
3. Przy dłuższym wczytywaniu pokaż etap słownie, bez fikcyjnego procentu. Awaria kopii przechodzi do 47 lub 54 z bezpiecznym powrotem. Nie zastępuj uszkodzonego zapisu pustym.
4. Muzyka M10 tylko po odczycie ustawień. Po wyciszeniu start jest cichy, po powrocie z tła nie powtarzaj intro. Tryb ograniczenia ruchu zachowuje nieruchome tło.

Kryterium odbioru to brak błysku jasnej planszy, jednej dodatkowej pauzy, przyciętego znaku i dźwięku przed odczytem preferencji. Sprawdź zimny start, powrót z tła, PL/EN, brak profilu i uszkodzoną kopię. Materiały są autorskimi szkicami z programu [rysującego](rysuj.cjs). Ich integracja wymaga akceptacji kierunku i pomiaru na telefonie.
