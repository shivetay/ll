# 39. Zgłaszanie i obsługa błędów

[Plan wydania](README.md) · LL-005, LL-015, LL-030, LL-052, LL-058, LL-059, LL-065, LL-066, LL-072, LL-073, LL-077

Cel procesu to odtworzenie problemu przy minimalnym zakresie informacji od gracza. Propozycja solo działa bez podłączania zewnętrznego SDK. [Panel 32](32-diagnostyka.md) przygotowuje podgląd tekstowy. [Formularz wewnętrzny](blad.md) służy po weryfikacji i anonimizacji.

## Droga użytkownika

1. Pomoc 51 → „Zgłoś problem” albo szczegóły 54. Wybierz uruchomienie, zapis, sterowanie, zlecenie, dźwięk, wydajność lub inne. Wskaż oczekiwany i zaobserwowany wynik. Pole opisu jest opcjonalne.
2. Przedstaw podgląd z nazwą i kodem wersji, językiem, ekranem oraz publiczną przyczyną. Nie dołączaj automatycznie profilu, historii operacji, urządzenia, zrzutu, nazw postaci, transakcji ani seedów. W 07 nawet diagnostyka nie zdradza wyniku.
3. „Kopiuj opis” kopiuje tylko to, co wyświetlono. „Otwórz pocztę” proponujemy udostępnić dopiero po ustaleniu adresu wsparcia. Użytkownik sam decyduje o wysłaniu. Brak klienta poczty i brak sieci pozostawiają dostęp do tekstu. „Anuluj” zamyka formularz i usuwa roboczy opis z ekranu.
4. PL „Opis jest gotowy. Przed wysłaniem usuń dane osobiste.” EN “Your report is ready. Remove personal details before sending.” Nie pokazuj „Wysłano” po samym przejściu do drugiej aplikacji.

## Obsługa wewnętrzna

Zgłoszenie → ograniczenie danych → próba odtworzenia → klasyfikacja → przypisanie opiekuna → poprawka z testem → weryfikacja niezależna → potwierdzenie wersji. Do repozytorium trafia syntetyczny przypadek. Materiał zawierający dane osobowe pozostaje poza publiczną dyskusją. Przy problemie prywatności użyj prywatnej ścieżki właściciela, bez publikacji surowych danych.

| Priorytet wewnętrzny | Przykład | Proponowana reakcja |
|---|---|---|
| S0 | Utrata zapisu, ujawnienie danych, powielanie wypłaty | Natychmiast zatrzymaj dalszą dystrybucję w dostępnym zakresie. Zabezpiecz dowody, wskaż właściciela i warunek wznowienia. |
| S1 | Brak startu na wspieranym modelu, niemożność dalszej gry | Zablokuj RC, rozpocznij analizę w dniu wykrycia i przygotuj kontrolowany przypadek. |
| S2 | Błąd z bezpiecznym obejściem, błędna etykieta kosztu bez obciążenia | Oceń w kolejnym przeglądzie. Jeśli prowadzi do nieodwracalnego wydatku, podnieś klasę. |
| S3 | Niespójność ozdobna | Dołącz do następnej partii zasobów. Sprawdź czytelność i dostępność przed pozostawieniem tej klasy. |

Klucz duplikatu to wersja przyczyny, publiczny kod, etap i warunek. Zachowaj osobne informacje o systemach i częstotliwości. Nie zamykaj regresji wyłącznie dlatego, że komunikat jest taki sam. Dla sporadycznego błędu zanotuj próby, powodzenia, model i stan tła. Nie reprodukuj na jedynej kopii użytkownika.

## Odbiór

Przykład „nagroda naliczona podwójnie”. Na profilu testowym ustaw 100 złota i prawo +25. Odbierz, przerwij proces po publikacji, otwórz pocztę i raport. Oczekuj 125, jednego prawa claimed i braku drugiego przyrostu. Przed poprawką zachowaj nieudaną próbę, po poprawce powtórz także zmianę profilu i brak miejsca. Zamknięcie wymaga ID wersji z poprawką, dowodu na właściwej platformie i decyzji o sposobie obsługi już dotkniętych zapisów.

Jeśli zostanie przyjęte LL-059, dodaj test odmowy przed inicjalizacją, kontrolowany błąd w wersji wewnętrznej, zgodność symboli z wersją i przegląd każdego pola. Niedostępność raportowania nie wstrzymuje rozgrywki.
