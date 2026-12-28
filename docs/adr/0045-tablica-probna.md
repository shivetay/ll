# ADR 0045 · Tablica próbna w kryjówce

## Kontekst

W części 14 [LL-041](https://github.com/shivetay/ll/issues/41) sprawdzamy czytelność ofert na Androidzie przed integracją z wykonaniem losowej umowy. [Podpisanie oferty](0043-zapis-tablicy.md) zajęłoby obecnie miejsce potrzebne do M1 lub K4. Dlatego ekran pokazuje wyłącznie przykłady i nie udostępnia operacji na umowie.

## Decyzja

[Generator próbek](../../game/solver/trial_boards.gd) uruchamia ten sam dobór ofert i testy wykonalności co podgląd autora. Przed eksportem sprawdza zgodność z zapisanym zestawem. Każdy profil ma przykładowe 250 złota, 48 godzin i pusty ekwipunek. Stosujemy tylko kradzież przedmiotu. Wypłata dotyczy dwóch sakiewek. Kary uwzględniają saldo, reputację, rozgłos i ochronę przykładu.

| Zestaw | L | Ziarno | Co sprawdzić |
|---|---:|---:|---|
| 1 | 2 | 41 | Ochrona, cztery oferty i bezpłatny zwiad |
| 2 | 10 | 52 | Burzowa noc bez kary za porzucenie, druga karta K5 na limicie rangi |
| 3 | 12 | 53 | Dom cechowy, zamek, targowisko i dwór |
| 4 | 30 | 52 | Przy rozgłosie 75 tylko trzy oferty, ryzyko 5/5 |

Do [panelu](../../game/debug_board/panel.gd) trafiają jawne dane kart i tłumaczenia PL/EN. Aplikacja nie generuje map przy zmianie wyboru. Nie dostaje ziaren, ścieżek, informacji o strażnikach ani stanu świata z generatora. Aktywny licznik skoku blokuje wejście. Przed szkoleniem podgląd działa niezależnie od blokad miasta i ekwipunku.

W kompilacji debug wybierz **Kryjówka → Tablica próbna**. Dotknij miejsca po lewej, a następnie **Następny zestaw**. Po czwartym zestawie wraca pierwszy. **Wróć** i systemowy przycisk Wstecz prowadzą do kryjówki. Wybór istnieje w pamięci otwartej kryjówki. Nie ma podpisu, opłaty ani zapisu profilu.

## Weryfikacja

- [Testy Godota](../../game/tests/gut/test_trial_board.gd) sprawdzają oba języki, wszystkie karty, nawigację, brak zmian w profilu i brak przycisku bez modułu.
- Po świadomej zmianie danych uruchom `godot --headless --path game --script res://solver/trial_boards.gd -- --write` i przejrzyj różnice. Bez flagi skrypt wyłącznie sprawdza zgodność. CI przerywa eksport przy niezgodności.
- [APK debug](../../.github/workflows/android-debug.yml) musi zawierać panel oraz identyczne dane i tłumaczenia. Release wyklucza katalog `debug_board`. [Walidator AAB](../../scripts/android/bundle.py) odrzuca jego obecność również w pakiecie instalacyjnym.

Pozostają rzeczywista tablica profilu, wykonanie skoku, wydarzenia i bank rezerwowy LL-042.

## Kontrola podglądu

Przed wejściem i po zmianie wyboru sprawdzamy wszystkie zestawy. Gdy brakuje danych lub struktura karty jest błędna, kryjówka pozostaje dostępna bez przycisku tablicy. W pierwszym zestawie przy zerowej reputacji karta K1 pokazuje karę 2 pkt za schwytanie i 1 pkt za porzucenie oraz bieżącą stratę 0 pkt. Burzowa noc zwalnia z kary za porzucenie. W drugim zestawie wszystkie cztery karty mają obniżkę złota o 40% i premię reputacji 25% na limicie rangi. Dodatkowe 10% złota odejmujemy tylko za Burzową noc.
