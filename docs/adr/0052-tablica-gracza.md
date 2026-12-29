# ADR 0052 · Tablica na profilu gracza

## Kontekst

W części 21 [LL-041](https://github.com/shivetay/ll/issues/41) gracz po szkoleniu może oglądać i odświeżać oferty w kryjówce. Podpisywanie pozostaje na część 22. Przed LL-053 jedynie testy ustawiają ukończenie szkolenia. Osobna tablica próbna Debug nadal działa w pamięci.

## Decyzja

- **Kryjówka → Stół** pokazuje 3–6 kradzieży przedmiotu. Stałe zlecenia M1 i K4 pozostają też w poczcie. Aktywna umowa zachowuje pierwszeństwo. Podgląd nie przyjmuje umowy i nie zużywa ochrony.
- [Generator katalogu](../../game/solver/player_catalog.gd) przygotowuje po dwa układy na każdą wspieraną parę rodziny i K. Daje to 454 warianty w 12 rodzinach. CI odtwarza je z użyciem selektora, progu mapy i planu bez zakupów przy zerowym saldzie oraz pełnym zmęczeniu. Osobno sprawdza metodę siłową. Aktualizacja w kopii projektu wymaga uruchomienia Godota 4.6 z argumentami `--headless --script res://solver/player_catalog.gd -- --write`.
- Android zawiera [dane](../../game/data/player_offers.gd) bez generatora map i symulatora autora. [Dobór](../../game/meta/player_offers.gd) używa PCG32 z osobnymi strumieniami dla roli, poziomu, rodziny i układu. Zachowuje różne rodziny i przy zmianie układu preferuje pominięcie ostatnich dziesięciu podpisów. Metodę siłową proponuje tylko przy wybranym sprawnym narzędziu. Próby CI dotyczą wzorcowego terminu. Przed podpisaniem trzeba będzie potwierdzić konkretny stan i czas wizyty.
- Obowiązują [skład](0040-sklad-tablicy.md), [wycena](0041-wycena-ofert.md) i [zasady odświeżenia](0042-odswiezanie-tablicy.md). Termin wynosi 48 h z bezpłatnym zwiadem 12 h i jedną wizytą. Trzy zmiany na dobę od 05.00 kosztują po 20 × poziom. Burzowa noc zostaje. Od 80 zaufania Maurycego można zachować dodatkową kartę. Przy 100 pierwsza zmiana jest darmowa i liczy się do limitu. Zaufanie i Gabinet informatora II pochodzą z danych profilu. Brak danych nie daje bonusu.
- [Publikacja v2](../../game/core/offline/player_board.gd) zapisuje opłatę, licznik, karty i historię razem. Brak tablicy w starszym zapisie jest poprawny. Przy zmianie rozgłosu ukryte karty mogą wrócić bez opłaty. Nieznana wersja, skrót lub układ blokuje publikację. Migrację przy zmianie katalogu trzeba przygotować przed wymianą danych.

## Alternatywy i granice

Generowanie i symulowanie wszystkich prób na urządzeniu opóźniałoby otwarcie stołu. Kosztem małego katalogu jest powtarzalność. To etap przed pełnym bankiem LL-042. Pozostałe typy, limity różnorodności typów i klientów, wydarzenia, przyjęcie oraz rozliczenie umowy gracza pozostają otwarte. Stół nie używa profilu technicznego edytora.

## Kontrola

[Testy zapisu](../../game/tests/gut/test_player_board.gd) obejmują awarie po obu stronach publikacji, izolację sesji i slotów. [Testy danych](../../game/tests/gut/test_player_board_catalog.gd) sprawdzają poziomy, rangi i wyposażenie. [Testy interfejsu](../../game/tests/gut/test_player_board_ui.gd) otwierają stół przed szkoleniem i po nim, sprawdzają PL/EN, anulowanie, ponowne dotknięcie i przejście do stałych zleceń.
