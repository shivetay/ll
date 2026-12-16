# LL-014 · Zamek i ruch złodzieja · T4–6

## Odbiór na Androidzie

1. W kryjówce otwórz **Wzornik**. Ze strony 1 przejdź wstecz przyciskiem „Poprzednia” do strony 10 z kaflami F12. Wróć o jeszcze jedną stronę i sprawdź animacje z czterech stron. Zwróć uwagę na stopy, kaptur i płaszcz.
2. Otwórz **Zaplanuj skok**. Po próbie lub skoku wybierz **Przebieg trasy**. Przerywana złota linia oznacza plan. Cienka ciągła linia pokazuje drogę z próby lub wykonania. Sprawdź czytelność obu linii tam, gdzie się pokrywają.
3. Wybierz **Odtwórz ponownie**, następnie użyj systemowego Wstecz. Porównaj numer próby, czas i wynik w raporcie. Powinny pozostać bez zmian.

## Dane podglądu

Planer i raport używają tych samych czterech warstw TileMapLayer (posadzka, ściany, detale, mgła) i wspólnego przeliczenia współrzędnych. Zapis ruchu zawiera wyłącznie czas i współrzędne gracza z fazy 1 śladu. Kończy się przed pierwszym nieznanym polem. Podgląd odtwarza czas w tempie 6× i interpoluje ruch przez czas przejścia ostatniego odcinka przed dotarciem na pole. Oczekiwanie nie przesuwa postaci. Ponowne odtworzenie korzysta z raportu bez uruchamiania symulacji. Pełne sterowanie powtórką należy do LL-025.

## Źródła i odtworzenie

Wersja 1. Oba arkusze wygenerował Codex z autorskich skryptów projektu bez zewnętrznych zasobów. Z katalogu repozytorium uruchom w Godocie 4.6.0

```sh
godot --headless --path game --script "$PWD/scripts/art/build_castle.gd"
godot --headless --path game --script "$PWD/scripts/art/build_hero.gd"
godot --headless --path game --import
```

| Arkusz w game/assets/art/m1 | Układ | SHA-256 |
|---|---|---|
| f12.png | 8 × 4 komórki po 16 × 16 px | `46ad9c14854f6a1845288825cb32aa7fa16f71eb34323644ae12f3679294d7da` |
| hero_motion.png | 20 × 16 komórek po 64 × 96 px, 316 użytych | `b83d3fc9e8a6aa44706b42568128bcee9259375f7b40a2885ee32dc52a895e70` |

Kolejność klipów i tempo określa [motion.gd](../../game/ui/castle/motion.gd). Każdy klip zawiera kierunki S, W, N, E. Na mapie klatka zajmuje 32 × 48 px z kotwicą stóp (16, 47). Testy GUT w plikach test_castle_layers.gd, test_castle_motion.gd i test_castle_track.gd sprawdzają warstwy, klatki i odtwarzanie śladu.
