# Produkcja i wydanie Lockpick Lords • 26–40

Plan dla gry solo offline na Androida. Kontynuacja [mechanik 21–25](../mechaniki/README.md) z [PR #92](https://github.com/shivetay/ll/pull/92). Stan dokumentacji na 15 grudnia 2026. Godot uruchamia obecnie Boot i podstawowy profil. Repozytorium zawiera eksport debug APK. Proponowane procedury wydania wymagają osobnego wdrożenia i odbioru.

![Roboczy kierunek wizualny](promocja.png)

| Punkt | Rezultat |
|---|---|
| [26 • Rejestr zasobów produkcyjnych](26-zasoby.md) | [451 pozycji](zasoby.csv) i zasady odbioru |
| [27 • Harmonogram produkcji grafiki](27-harmonogram.md) | Partie T1–T26, wycena czasu i korekta terminów |
| [28 • Import grafiki w Godot](28-import-grafiki.md) | Profile importu dla kafli, postaci i interfejsu |
| [29 • Import dźwięku w Godot](29-import-audio.md) | Formaty, pętle, kanały i odsłuch |
| [30 • Wersjonowanie gry i danych](30-wersje.md) | [Szablon manifestu](manifest.json), migracja i zamrożenie |
| [31 • Automatyzacja testów i eksportów](31-automatyzacja.md) | Obecne CI, projekt ścieżki AAB i kontroli publikacji |
| [32 • Panel diagnostyczny w grze](32-diagnostyka.md) | Zakres inspektora testowego i karty gracza |
| [33 • Testy urządzeń i przerwań](33-urzadzenia.md) | [28 przypadków](urzadzenia.csv) do wykonania |
| [34 • Badanie grywalności](34-grywalnosc.md) | [6 zadań](sesje.csv) w trzech rundach badań |
| [35 • Ikona i ekran startowy](35-ikona.md) | [Ikona](ikona.png) i [panorama](start.png) |
| [36 • Materiały Google Play](36-sklep.md) | [Karta PL](karta-pl.txt), [EN](karta-en.txt) i plan zrzutów |
| [37 • Monetyzacja solo](37-monetyzacja.md) | Reklamy z nagrodą w 1.0 i odłożone mikropłatności |
| [38 • Prywatność i wymagania sklepu](38-prywatnosc.md) | [Robocze teksty polityki](polityka-robocza.md) i źródła Play |
| [39 • Zgłaszanie i obsługa błędów](39-bledy.md) | [Formularz błędu](blad.md), klasyfikacja i weryfikacja |
| [40 • Premiera i aktualizacje](40-aktualizacje.md) | [29 kryteriów](odbior.csv), kolejność premiery i aktualizacji |

## Jak używać

1. Przed produkcją zatwierdź zakres w [GDD](../start/01-gdd.md), wybierz zlecone pozycje i przelicz czas według pierwszej partii. Rejestr wskazuje zakres projektu, nie stan magazynu gotowych plików.
2. Przygotuj kandydata z wersją, sumą i raportem. Skopiuj arkusze dla konkretnego wydania. Nie wpisuj wyników do pustych szablonów źródłowych. Dane testowe mają być syntetyczne. Prawdziwe kontakty i dowody z Console przechowuj w uprawnionym miejscu.
3. Zamknij kryteria przedpublikacyjne do LL-074. LL-075 dotyczy włączonych usług. LL-076, 077 i ewentualne 078 odnotuj na właściwym etapie po decyzji właściciela. Wyniki badań, linki do dowodów i odstępstwa mają należeć do konkretnej wersji.
4. Przed publikacją pozostają do potwierdzenia m.in. konto, identyfikator pakietu, model i cena, rynki, prawa, rzeczywiste kadry z gry, adresy kontaktowe i polityka. W repozytorium nie ma zgody na tag, wysłanie aplikacji do Play ani wydatki.

## Kontrole lokalne

Z katalogu repozytorium uruchom `python3 docs/wydanie/sprawdz.py`. Kontrola czyta szablony, rejestry, nagłówki obrazów, sumy, teksty i lokalne odnośniki. Do reprodukcji grafik uruchom `node /pełna/ścieżka/do/docs/wydanie/rysuj.cjs` w pustym katalogu. Skrypt tworzy trzy pliki PNG i odmawia nadpisania istniejących. Kontrola pakietu dokumentacji nie wydaje zgody na premierę.
