# 16. Komunikaty i odzyskiwanie

[Plan produkcji](README.md) · [GDD 3.0](../start/01-gdd.md)

LL-015, 021, 024, 025, 038, 040, 052, 057, 066. [Macierz 30 komunikatów](komunikaty.csv) łączy kod z powierzchnią, kluczem, przyciskiem, celem i sposobem ponowienia. [Teksty](teksty.csv) zawierają treść obu języków. Trasy z [mapy](../start/05-nawigacja.md) sprawdzaj ponownie przed przejściem.

## Decyzja o prezentacji

| Priorytet | Forma | Zachowanie |
|---|---|---|
| 1 | sheet, ryzyko utraty danych lub koszt | Zatrzymaj kolejną komendę. Fokus na bezpiecznej opcji. Brak automatycznej zgody i limitu czasu. |
| 2 | inline, problem możliwy do poprawy | Pokaż obok pola i w podsumowaniu. Powrót do kroku po ID. Zniknięcie po ponownej walidacji. |
| 3 | report, rozstrzygnięcie | Pozostaje w zapisanym raporcie. Przycisk poprawy kopiuje plan, gdy pozwala na to stan umowy. |
| 4 | banner, informacja | Jeden widoczny pasek. Zwykłe potwierdzenie proponujemy wygasić po 4 s. Ważny wpis trafia też do historii. |

Kolejka grupuje według profile_id, code i entity_id. Powtórzenie tego samego event_id niczego nie dodaje. Zmiana rewizji unieważnia stary podgląd ceny. Przy usunięciu bohatera zamknij wszystkie powiązane wiadomości. W tle i przy zablokowanym ekranie nie pokazuj nazw, salda ani wyniku. Brak zgody na alerty pozostawia raport w grze.

## Jak odczytać retry

- edit oznacza zmianę wejścia i ponowną walidację, copy tworzy szkic bez ponownego rozliczenia. Po zamknięciu umowy oferuj tylko zgodne ćwiczenie albo powrót do raportu.
- read oznacza odczyt bez skutku gospodarczego. reload pobiera nową projekcję i wymaga kolejnej świadomej decyzji.
- same ponawia identyczne żądanie z tym samym ID po usunięciu przyczyny. resolve najpierw sprawdza ostatnią opublikowaną rewizję i status operacji. Nie generuj nowego ID po utracie odpowiedzi.
- confirm wymaga jawnego potwierdzenia po pokazaniu obiektu i kosztu. DELETE_PROFILE zawsze z przyciskiem anulowania, domyślnie zaznaczonym. Kolumna button określa działanie merytoryczne, niezależne od początkowego fokusu.

## Przypadki graniczne

Brak miejsca przed publikacją → NO_SPACE. Awaria po podmianie manifestu → SAVE_UNKNOWN i odczyt po ID. Gdy nagroda już wypłacona → ALREADY_CLAIMED. Przy uszkodzeniu głównej kopii → BACKUP_AVAILABLE i widok 47. Nowszy nieobsługiwany schemat ma pierwszeństwo przed proponowaniem starej kopii. Uszkodzony ślad przy dobrym stanie → TRACE_UNAVAILABLE i R.

Dane wejściowe błędu zawierają tylko jawne pola. Kod NO_ROUTE wolno pokazać dla znanej przeszkody. Ukryty punkt i nieistniejący cel dają identyczne TARGET_UNAVAILABLE. Błędy banku, kosztu solvera i niejawnej geometrii pozostają w narzędziu. BOARD_UNAVAILABLE wolno pokazać po upewnieniu się, że nie obciążono salda. Przy nieznanym stanie przejdź najpierw do resolve.

Testuj dwa dotknięcia w tej samej klatce, zamknięcie arkusza przyciskiem systemowym, zmianę profilu przy zaległym pasku, brak sieci i wyciszenie. Oczekuj pojedynczej decyzji, jednego sygnału i bezpiecznego fokusu. Dźwięk nie jest jedynym nośnikiem przyczyny.
