# LL-014 · Próbka stylu M1

Decyzją właściciela zaczynamy M1 przy otwartym pilotażu LL-013. Ten etap służy do oceny kierunku grafiki na telefonie. Nie stanowi odbioru pełnego zestawu.

## Jak obejrzeć

1. W poziomie porównaj w kryjówce dzień, noc i deszcz. Miedziany romb nad tabliczką wskazuje bieżący wariant. Sprawdź sylwetkę na tle drzwi i okna.
2. W każdym wariancie otwórz „Zaplanuj skok”. Sprawdź kontrast trasy, znaków mgły, tekstu i klepsydry. Wróć do kryjówki, zmień wariant i ponownie otwórz planer. Plan powinien pozostać bez zmian.
3. Porównaj PL i EN przy 16:9 i 21:9. Oceń na telefonie dotyk, wielkość tekstu, widoczność cyfr i odróżnialność wariantów. Wariant zmienia tylko oświetlenie i wygląd posadzki. Nie zmienia pory skoku ani zapisu.

## Zasoby próbne

- Tło kryjówki 1672 × 941 powstało w ImageGen na potrzeby tej próbki. Shader próbkuje je na siatce 640 × 360. Deszcz jest ograniczony do szyb. Tło jest pojedynczą ilustracją.
- Złodziej to osobna, statyczna ilustracja z ImageGen. Stoi z podniesioną głową, w łatanym, brudnym ubraniu. Ma wysokość 350 jednostek na ekranie bazowym. To próbka wyglądu w kryjówce. Atlas ruchu do mapy pozostaje do przygotowania.
- Obramowania i cztery znaki na przyciskach kryjówki powstają w kodzie gry. [Atlas ikon](../solo/Lockpick-Lords-atlas-ikony.png) dostarczał w T1 pierwszą komórkę 32 × 32 dla karty oczekiwania. W T2–3 zastąpił go [atlas M1](LL-014-wzornik.md). Import bezstratny, nearest, bez mipmap.
- Kafel kamienia 16 × 16 powstaje w castle_board.gd. Paleta łączy łupek, dąb, miedź i pergamin. Po akceptacji kierunku pozostają pełne warstwy TileMapLayer, zestawy animacji, stany kart, atlas produkcyjny i kontrola z powtórką.

## Fonty

Niezmienione pliki Google Fonts z rewizji 214da10a99e5a6d390cb7465c4bd217f4d3f41ce, oba na SIL Open Font License 1.1. Każdy katalog zawiera własne prawa autorskie i pełny tekst licencji. CI porównuje pliki OFL w APK z repozytorium.

- [Alegreya](https://github.com/google/fonts/tree/214da10a99e5a6d390cb7465c4bd217f4d3f41ce/ofl/alegreya) do tytułu, plik Alegreya[wght].ttf zapisany jako Alegreya.ttf. [Licencja](../../game/assets/fonts/alegreya/OFL.txt).
- [Fira Sans Medium](https://github.com/google/fonts/tree/214da10a99e5a6d390cb7465c4bd217f4d3f41ce/ofl/firasans) do interfejsu. Zasób body.tres włącza cyfry tabelaryczne tnum. [Licencja](../../game/assets/fonts/firasans/OFL.txt).
