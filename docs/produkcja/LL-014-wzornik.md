# LL-014 · Wzornik M1 · T2–3

W kryjówce wybierz **Wzornik**. „Następna” i „Poprzednia” zmieniają stronę w pętli. „Zamknij” oraz systemowe Wstecz prowadzą do kryjówki. Podglądy mają stałe przykładowe dane. Nie uruchamiają skoku, nie czytają planu i nie zapisują profilu.

| Strona | Co sprawdzić |
|---|---|
| 1 · V05 | Torba i sakiewka. Masa, złoto, rezerwacja oraz dostępność |
| 2 · V06 | Weryfikacja planu. Widoczny numer błędnego kroku i przyczyna |
| 3 · V07 | Skok w toku. Statyczny przykład czasu i paska bez wyniku |
| 4 · V09 | Nieudany skok. Przyczyna oraz wskazówka do korekty |
| 5 | Podstawowy, fokus, wybór, użycie, blokada z powodem, konflikt, gotowość, nieznane |
| 6–8 | A01–A14, U01–U12 i U13–U24 z podpisami PL oraz EN |

W działającym planerze sprawdź oznaczenia na osi i w talii. Zaznaczenie konfliktowego kroku zachowuje oba symbole. Pole nieznane czyści ilustrację oraz podpis. A01, A13 i A14 ilustrują czekanie, łup i wyjście. Pozostałe polecenia M0 zachowują własne znaki ruchu i pieczęci. Wzornik przedstawia dostępne warianty graficzne. Reguły nowych akcji należą do LL-017.

## Metryka

- Atlas A01–A14 i U01–U24, rewizja 1. Autorskie maski pikselowe opracowane w projekcie Lockpick Lords przez Codex, bez zewnętrznych grafik. Zasób własny projektu, bez dodatkowej licencji. [Źródło i generator](../../scripts/art/build_icons.gd), [PNG w grze](../../game/assets/art/m1/icons.png).
- Układ 256 × 256, komórka 32 × 32, kotwica pośrodku (16, 16). Rysunek 12 × 12 w skali 2, kontur i przezroczysty margines. A15–A40 pozostają puste. U01 zaczyna się w (0, 160). Stan nakłada kontrolka. Import lossless, nearest, bez mipmap.
- SHA-256 PNG `980e0420d4a730820dbe0ae1312090c1c822b72e30d8f19947a971440fbea34a`. Odtworzenie z katalogu repozytorium poleceniem `godot --headless --path game --script "$PWD/scripts/art/build_icons.gd"`.
- Fonty, postać i ilustracja kryjówki pochodzą z [próbki T1](LL-014-probka.md). Kompozycje V05, V06, V07 i V09 powstają w kodzie na obszarze 1280 × 720.
- Przed odbiorem na Androidzie sprawdź czytelność małych znaków, polskie i angielskie podpisy, kontrast bez koloru oraz dotyk przy wycięciu z obu stron. Ta partia nie kończy LL-014. Do wykonania pozostają m.in. rodzina F12, ruch bohatera i zgodność mapy z powtórką.
