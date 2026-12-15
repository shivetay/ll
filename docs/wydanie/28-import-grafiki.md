# 28. Import grafiki w Godot

[Plan wydania](README.md) · LL-014, LL-028, LL-055, LL-057, LL-067

Standard projektu Godot 4.6.x, GL Compatibility, Android poziomo, 1280 × 720. [Ustawienia projektu](../../game/project.godot) zawierają filtr nearest. Parametry importu kontroluj także na zasobie i węźle. Zasady kompresji opisuje [dokumentacja importu obrazów Godot 4.6](https://docs.godotengine.org/en/4.6/tutorials/assets_pipeline/importing_images.html).

## Profile importu

| ID | Źródło i układ | Ustawienia i kontrola |
|---|---|---|
| PIXEL | PNG RGBA8, kafel 16 × 16, ikona 32 × 32 | Lossless, bez mipmap, nearest, bez powtarzania na atlasie. Przesuń kamerę o 1 px. |
| ACTOR | Arkusz, komórka 32 × 48, kotwica (16,47) | Jak PIXEL. Sprawdź spoczynek, skręt i stykanie stóp z trasą. Nie odwracaj sakwy ze znakiem. |
| FACE | Komórka 80 × 92, 6 kolumn i 20 wierszy | 480 × 1840. Kontrola pierwszej i ostatniej osoby oraz każdej ekspresji po zmianie rozmówcy. |
| PANEL | Ramki i tła bez tekstu | Zapisz marginesy nierozciągliwych rogów. Test 100/125/150%, PL/EN i wycięcia. |
| MASK | Mgła, światło, pogoda | Nie łącz maski danych z dekoracją. Przetestuj jasny i ciemny podkład, brak obwódek oraz tryb bez ruchu. |
| BRAND | Ikona sklepu, launcher, ekran startowy | Osobne eksporty zgodnie z 35. Materiały sklepu poza res://. |

## Przekazanie do integracji

1. Źródło, prawa, paleta i wersja w rejestrze. W game/assets/art twórz podkatalog rodziny. Nazwa małe ASCII, np. hero_walk_e_03.png. Zasób w definicji wskazuj przez ID. Ścieżki z uwzględnieniem wielkości liter sprawdź na czystym runnerze.
2. Wykonaj git lfs install --local przed pierwszym binarium. Sprawdź git check-attr filter dla każdej ścieżki według [.gitattributes](../../.gitattributes). W tym repozytorium PNG i Aseprite w game/assets podlegają LFS. Osobno sprawdź zasady dla fontów, SVG oraz nowych formatów.
3. Zachowaj import obok pliku źródłowego zgodnie z dotychczasową praktyką repozytorium. Nie przenoś cache .godot z maszyny autora. Odtwórz import z czystego klona. Wykryj wskaźnik LFS zamiast obrazu jeszcze przed startem edytora.
4. Sprawdź rozmiar strony do 2048 × 2048 i podzielność obszaru przez siatkę. Przy marginesach odejmij je przed dzieleniem. Na gradientowym tle oceń obwód alfa. Przy szwie sprawdź pozycję kamery, region i skalowanie przed zmianą filtra.
5. Otwórz tę samą komórkę w planerze i raporcie. Porównaj numer piętra, współrzędne, punkt dotyku i obrys. Wirtualizacja wiersza musi wyczyścić poprzedni obraz po przejściu na nieznany wpis.

Zapisz w odbiorze ID, wymiary, region, profil, SHA-256, wersję importera, test telefonu i koszt pamięci po załadowaniu. Dla RGBA8 2048² podstawowy obraz zajmuje 16 MiB. Zmierz również kopie i szczyt podczas przejścia sceny. Brak tekstury obowiązkowej zatrzymuje publikację paczki.
