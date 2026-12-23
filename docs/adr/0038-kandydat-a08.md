# ADR 0038 · Wybór układu A08 dla jednej pozycji

## Kontekst

[LL-041](https://github.com/shivetay/ll/issues/41) ogranicza całą pozycję do ośmiu kandydatów. Osobne pętle wyboru oferty i budowy mapy mogłyby dać 64 układy. Po wyczerpaniu limitu [LL-042](https://github.com/shivetay/ll/issues/42) ma dostarczyć sprawdzoną rezerwę. Obecny etap dotyczy jednej wizyty po przedmiot w zadanej rodzinie i na zadanym K.

## Decyzja

- [Selektor](../../game/solver/map_candidate.gd) sprawdza poprawność parametrów i raz pobiera migawkę profilu. Błędy wejścia, nieznana rodzina, K poza zakresem szablonu lub wadliwy profil kończą sprawdzenie przed próbami. Nie żądamy wtedy rezerwy.
- Kolejność wyznaczają dwie tablice JSON bez odstępów. SHA-256 z [wersja selektora, ziarno profilu, generacja, indeks pozycji] daje tekst quest_seed. SHA-256 z [quest_seed, wersja mapy, wariant A08, rodzina, K, numer próby] daje ziarno mapy z pierwszych ośmiu cyfr szesnastkowych po wyzerowaniu najstarszego bitu. To zakres pola ziarna w edytorze. Indeksy pozycji 0–5 i prób 0–7 pokazujemy użytkownikowi od 1. Dla ziarna 41, generacji 0, pierwszej pozycji i Tawerny K1 próby pierwsza i ósma mają ziarna 1522060763 i 19292152.
- Jedna próba wywołuje generator raz z tym samym numerem próby. Nieudana budowa mapy lub obsady też zużywa próbę. [Ocena profili](0037-profile-a08.md) zachowuje pełny próg mapy, minimum jeden plan gracza i 23/32 sukcesów z zapasem K. Próby symulacji planu nie tworzą nowych map. Gotowy dowód obowiązuje wyłącznie dla zgodnej mapy. Darmowy zwiad można wyłączyć.
- Pierwsze podwójne zaliczenie kończy wybór. Raport autora zawiera numery, ziarna, wyniki i dostępne identyfikatory oraz liczby podejść. Zwracamy tylko świat zwycięzcy. Osiem odmów daje RESERVE_REQUIRED z pustym kandydatem. Żądanie zachowuje pozycję, generację, rodzinę, K, termin, możliwość zwiadu, brak zakupów, wersje i skrót katalogów. Nie zastępuje walidacji rezerwy z aktualnym profilem. Nie ma dziewiątej próby, obniżenia K ani publikacji karty.

## Kontrola i konsekwencje

W Godocie 4.6 otwórz **LL M1 → Generator map → A08 · Wybór kandydata**. Dla Tawerny K1, dnia 1, ziarna 41, generacji 0 i pozycji 1 naciśnij **Sprawdź pozycję**. Wyłącz darmowy zwiad i ponów. Osiem wierszy wyjaśni brak dowodu. Targowisko zwróci osiem odmów z powodu braku drzwi. Zmiana parametrów czyści wybór. Tylko autor widzi raport. Formularz zaczyna bez gotowego dowodu, a testy wywołują selektor także z dowodem dla konkretnego układu.

[Testy rodzin](../../game/tests/gut/test_map_candidate.gd), [limitu](../../game/tests/gut/test_candidate_limit.gd) i [panelu PL/EN](../../game/tests/gut/test_candidate_preview.gd) działają w CI. Edytor sprawdza jeden układ na klatkę i pokazuje postęp. Zmiana parametrów, opuszczenie widoku autora lub ukrycie panelu anuluje wyszukiwanie. CI wykonuje te same kroki w pętli. Narzędzie pozostaje poza eksportem Androida.

Zwycięzca zawiera świat z dnia wejścia gracza wraz z dowodem bramy użytym podczas próby. Podgląd po zwiadzie uwzględnia ważność tego dowodu w chwili wejścia. Porównanie sprawdza poprawność profilu również przy bezpośrednim przekazaniu migawki. Nie tworzymy tablicy, wpisu banku, zapisu ani oceny balansu LL-068.
