# ADR 0055 · Ręczny plan skoku z tablicy gracza

## Kontekst

W części 24 [LL-041](https://github.com/shivetay/ll/issues/41) gracz może zmienić trasę przed [wykonaniem skoku](0054-skok-gracza.md). Umowa określa mapę, metodę i termin. Automatyczny wybór pozostaje dostępny po podpisaniu oraz po wczytaniu wcześniejszych zapisów.

## Decyzja

- Po szkoleniu w kryjówce wybierz **Stół → podpisana umowa → Zaplanuj trasę**. Do LL-053 warunek ukończenia szkolenia ustawiają tylko testy. Na planie wybierz bramę na mapie lub pod nią. Przycisk ze strzałką przełącza między drogą bez przystanku a przejściem przez jedną z pozostałych znanych bram. **Plan automatyczny** usuwa szkic. Wróć do umowy, aby zatwierdzić skok.
- [Mapa stref](../../game/ui/boot/offer_plan.gd) korzysta z celu zleceniodawcy i wejść dostępnych na chwilę planowanego wejścia po zwiadzie. Dowód bramy pochodzi z podpisanej umowy. Linie oznaczają kolejność stref. Geometria, obsada i ziarna pozostają w symulacji.
- [Wyznaczanie trasy](../../game/sim/maps/check_route.gd) prowadzi do progu wybranej bramy pośredniej przed czynnościami metody. Powrót odbywa się tym samym śladem z uwzględnieniem czasu ruchu i oddania klucza. Odrzuciliśmy swobodny wybór wyjścia, bo zmieniłby zasady powrotu i zwrotu kluczy.
- [Próba](../../game/core/offline/offer_run.gd) liczy 32 przebiegi dla wykonalnej trasy. Pokazuje liczbę sukcesów i minimalny zapas. Obowiązuje próg 23 sukcesów oraz zapas zależny od K. Brak drogi lub wyposażenia może zablokować próbę przed symulacjami. Start ponownie sprawdza aktualny stan, w tym 12 godzin na rozpoczęcie. Używa osobnego ziarna wykonania. Niewykonalny szkic pozostaje do poprawienia.
- Każda zmiana trasy zapisuje atomowo identyfikator umowy, wejście i opcjonalną strefę pośrednią poza podpisaną umową. Podczas odliczania trasa jest zablokowana. Rozliczenie, porzucenie i wygaśnięcie usuwają ją razem z zamknięciem umowy. Wariant z przystankiem wiąże go z identyfikatorem wykonania i raportem.
- Format profilu pozostaje v2. Manifest z ręcznym szkicem ma `offer_schema = 2`, aby czytnik z PR 23 nie uruchomił automatu zamiast wybranej trasy. Bez szkicu pozostaje 1. Czytamy też starsze podpisy bez znacznika. Odczyt i próba nie zużywają czasu ani zasobów.

## Kontrole

- [Zapis, przerwanie, ponowienie, wznowienie i wygaśnięcie](../../game/tests/gut/test_player_board_plan.gd)
- [Przejście przez strefę w obu kierunkach](../../game/tests/gut/test_player_board_plan_path.gd)
- [PL, EN, dotyk i powrót do automatu](../../game/tests/gut/test_player_board_plan_ui.gd)
