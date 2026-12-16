# LL-014 · Wzornik M1 · T2–6

W kryjówce wybierz **Wzornik**. „Następna” i „Poprzednia” zmieniają stronę w pętli. „Zamknij” oraz systemowe Wstecz prowadzą do kryjówki. Podglądy mają stałe przykładowe dane. Nie uruchamiają skoku, nie czytają planu i nie zapisują profilu.

| Strona | Co sprawdzić |
|---|---|
| 1 · V05 | Torba i sakiewka. Masa, złoto, rezerwacja oraz dostępność |
| 2 · V06 | Weryfikacja planu. Widoczny numer błędnego kroku i przyczyna |
| 3 · V07 | Skok w toku. Statyczny przykład czasu i paska bez wyniku |
| 4 · V09 | Nieudany skok. Przyczyna oraz wskazówka do korekty |
| 5 | Podstawowy, fokus, wybór, użycie, blokada z powodem, konflikt, gotowość, nieznane |
| 6–8 | A01–A14, U01–U12 i U13–U24 z podpisami PL oraz EN |
| 9 | 12 animacji złodzieja w czterech kierunkach |
| 10 | 32 kafle zamku F12 |

W działającym planerze sprawdź oznaczenia na osi i w talii. Zaznaczenie konfliktowego kroku zachowuje oba symbole. Pole nieznane czyści ilustrację oraz podpis. A01, A13 i A14 ilustrują czekanie, łup i wyjście. Pozostałe polecenia M0 zachowują własne znaki ruchu i pieczęci. Wzornik przedstawia dostępne warianty graficzne. Reguły nowych akcji należą do LL-017.

## Metryka

- Rewizja 2 obejmuje 38 malowanych ikon A01–A14 i U01–U24 oraz but i pieczęć M0. [Arkusze źródłowe](../../game/assets/art/sources/) powstały w ImageGen dla Lockpick Lords. Bez dodatkowych materiałów zewnętrznych. Pliki źródłowe są w LFS, katalog ma znacznik .gdignore.
- [Pakowanie atlasów](../../scripts/art/build_icons.gd) z katalogu repozytorium poleceniem `godot --headless --path game --script "$PWD/scripts/art/build_icons.gd"`. Obie wersje mają 8 × 8 komórek, środkową kotwicę i przezroczysty margines. A15–A40 pozostają puste. U01 zaczyna szósty rząd. Kontrolka nakłada stan i ogranicza ikonę karty do 48 px. Import lossless, nearest, bez mipmap.

| Plik | Komórka | SHA-256 |
|---|---|---|
| icons.png | 32 × 32 | `028e3c59363d44366919250a48cd978c4d8ffa451f088151c8fc85b824749626` |
| icons_large.png | 64 × 64 | `a90a3f6c886dd78f7a3c474efb5e2670addbfd0da8fe56c148d04b15a2a82943` |
| commands.png | 48 × 48 | `78238f97e26be1ae8ae71021e5d04b4998cd0ebfde66efb71c54a7d126c77b84` |

- Fonty, postać i ilustracja kryjówki pochodzą z [próbki T1](LL-014-probka.md). Kompozycje V05, V06, V07 i V09 powstają w kodzie na obszarze 1280 × 720.
- Przed odbiorem na Androidzie sprawdź czytelność małych znaków, polskie i angielskie podpisy, kontrast bez koloru oraz dotyk przy wycięciu z obu stron. Ta partia nie kończy LL-014. [Zamek i podgląd trasy](LL-014-zamek.md) czekają na odbiór na telefonie.
