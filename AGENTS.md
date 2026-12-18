# Lockpick Lords — instrukcja pracy agenta

Obowiązuje w całym repozytorium. Rozmawiaj z właścicielem po polsku. Zanim zmienisz pliki, ustal wynik, którego oczekuje użytkownik, i sposób jego sprawdzenia.

## Początek sesji

1. Sprawdź `pwd`, `git rev-parse --show-toplevel` oraz `git status --short --branch`. Porównaj katalog z ostatnim wskazaniem właściciela. W katalogu głównym są `game/project.godot`, `server/` i `BACKLOG.md`. Zanotuj zastane zmiany, w tym pliki nieśledzone. Nie przywracaj ich ani nie dodawaj do commita przy okazji.
2. Przeczytaj [zasady projektu](CLAUDE.md), [README](README.md) i [rejestr lekcji](docs/LESSONS.md). Zastosuj kontrole z wpisów pasujących do zadania. Gdy któregoś dokumentu brakuje, wskaż brak, jeśli wpływa na wynik.
3. Dla LL-xxx znajdź w [backlogu](BACKLOG.md) warunek odbioru i zależności. LL-xxx jest identyfikatorem lokalnym. Numer GitHub Issue potwierdź osobno. Jeśli zależność wygląda na otwartą, sprawdź stan implementacji i zgłoś rozbieżność przed rozpoczęciem zależnej pracy.
4. Przeczytaj kod, testy i odpowiednie decyzje w `docs/adr/`, jeśli istnieją. Pełna specyfikacja 2.4 jest lokalnie w `../rabunek-zamkow-dokumentacja-techniczna.md`, poza repozytorium. W innym klonie może jej brakować. Nie zgaduj treści brakującego wymagania.
5. Oddziel ustalone fakty od decyzji właściciela. Przed kodowaniem potwierdź zakres zgodnie z CLAUDE.md. Nie powtarzaj uzgodnionych pytań. Przy sprzeczności przedstaw konkretne zapisy, konsekwencje i rekomendację. Propozycje z §3 oraz D1–D11 nie są automatycznie zatwierdzone.

## Realizacja

- Jedna spójna zmiana na zadanie. Analiza kończy się wnioskami, makieta grafiką, implementacja zmianą w projekcie. Nie przechodź samodzielnie do kolejnego LL.
- Godot 4.6.x stable, GL Compatibility, Android poziomo, 1280×720, pixel art z filtrem nearest. `res://` wskazuje na `game/`. Wzorzec wizualny planera to lokalne `mockups/pixel-art/02-plan-skoku.png` (wariant 4). Makiety ilustrują wygląd. Mechanikę i wartości potwierdzaj w specyfikacji i decyzjach.
- Stosuj typowany GDScript i konwencje CLAUDE.md. Dane treści umieszczaj w `game/data/`, teksty PL/EN w `game/data/localization/`. Przed dodaniem binariów sprawdź reguły LFS i licencję.
- Zgodnie z §6.1 symulacja działa bez UI, na całkowitych wartościach ze stałą precyzją i jawnym ziarnem. Jeden tik odpowiada sekundzie gry. Próba korzysta z wiedzy gracza. Wykonanie korzysta z pełnego świata. Zapisz wynik atomowo przed licznikiem. Odtworzenie czyta ślad, nie rozlicza nagród ponownie.
- Utrzymaj kampanię offline. Usługi platformowe ukryj za interfejsami. PvP rozlicza serwer. Dla zmian bazy sprawdź RLS, minimalne uprawnienia, ponowienie żądania i nowe migracje. Nie zapisuj sekretów ani danych graczy w kodzie, logach lub dokumentacji.
- Trwałe decyzje projektowe dokumentuj jako ADR według CLAUDE.md. Lekcja opisuje sposób unikania błędu i nie zastępuje decyzji właściciela.

## Organizacja testów w CI

- Dziel testy według obszaru na małe, niezależne pliki w `game/tests/`, np. osobno zegar, RNG, zapis i Boot. Przy rozbudowie `foundation.gd` wydziel przypadki danego obszaru do osobnego pliku. W skrypcie uruchamiającym zostaw wybór zestawów, wspólną inicjalizację i podsumowanie.
- Każdy zestaw musi działać samodzielnie i w pełnym przebiegu, bez zależności od kolejności. Izoluj pliki tymczasowe i stan testów. W logu podaj nazwę zestawu i wynik. Błąd dowolnego zestawu musi zatrzymać publikację APK.
- W CI wykonuj import raz na zadanie i uruchamiaj krótkie zestawy w jednym procesie Godota. Dłuższe, niezależne zestawy uruchamiaj równolegle, jeśli pomiar całego przebiegu potwierdza oszczędność czasu. Zachowaj pełny zakres testów przed udostępnieniem APK.
- [Wzorce LL-030](docs/adr/0016-regresje.md) zatwierdza wyłącznie właściciel. Agent nie publikuje komentarza akceptacji, również kiedy ma dostęp do konta właściciela.

## Weryfikacja przed oddaniem

| Zmiana | Dowód odbioru |
| --- | --- |
| Dokumentacja | Sprawdź linki, ścieżki, zgodność z bieżącym projektem i różnice w nowych plikach. |
| Kod Godota | Wykonaj oba polecenia z sekcji Start w README. Przeczytaj logi importu i startu. Nawet przy kodzie 0 potraktuj `SCRIPT ERROR` i `ERROR:` jako błąd. |
| Logika | Najpierw odtwórz błąd testem, potem sprawdź poprawkę. Dla symulacji porównaj dwa ślady przy identycznym zamku, stanie, statystykach, planie i seedzie. Dla zapisu sprawdź migrację i wznowienie. |
| Interfejs | Sprawdź PL/EN, proporcje ekranu, dotyk i telefon w poziomie. Odróżnij obejrzenie makiety od testu urządzenia. |
| Backend | Sprawdź dostęp właściciela i odmowę dla obcego konta, testy pgTAP oraz pojedyncze rozliczenie przy powtórzeniu. |
| Wydanie | Porównaj [plan automatyzacji](docs/AUTOMATYZACJA-WYDAN.md) z faktycznymi workflowami i wynikami. Dokument zawiera też przykłady z innej gry. |

## Self-learning — uczenie się między sesjami

Pamięć projektu stanowi [docs/LESSONS.md](docs/LESSONS.md). Kolejna sesja korzysta z zapisanych reguł i testów. Sam wpis nie zmienia modelu ani nie uruchamia automatyzacji.

1. **Przed pracą** wyszukaj wpisy po obszarze i objawie. Zamień właściwą regułę w konkretną kontrolę dla bieżącego zadania.
2. **Po korekcie właściciela, regresji lub błędzie review** ustal fakt, przyczynę i brakującą kontrolę. Przed kolejną próbą zmień założenie lub metodę. Nie powtarzaj identycznej nieskutecznej operacji bez nowych przesłanek.
3. **Zabezpiecz poprawkę** testem regresji, walidatorem albo konkretną kontrolą ręczną. Sprawdź, czy wykryłaby pierwotny problem. Gdy problem wraca, wzmocnij istniejącą kontrolę i wpis zamiast tworzyć duplikat.
4. **Utrwal wniosek** w tym samym zakresie zmian, o ile zadanie pozwala na edycję dokumentacji. W trybie tylko do odczytu podaj propozycję wpisu w odpowiedzi. Nie zapisuj jednostkowych preferencji jako ogólnych zakazów.
5. **Przy oddaniu** podaj ID zastosowanej lub dodanej lekcji, gdy wpłynęła na rezultat, oraz wynik kontroli. Jeżeli nie ma nowej lekcji, nie dopisuj pustego wpisu.

## Zakończenie

Sprawdź `git diff --check`, `git diff`, `git diff --cached` i `git status --short`. Nowe pliki przeczytaj osobno. Podsumuj co zmieniono, co sprawdzono, czego nie sprawdzono i które kryteria pozostają otwarte. Nie oznaczaj LL jako ukończonego bez dowodu odbioru.

Stosuj konwencje Git z CLAUDE.md. Commit, push, komentarz w issue, PR i operacje w chmurze wykonuj w zakresie udzielonej zgody. Merge do main należy do właściciela. Tag i wydanie wymagają osobnego polecenia.
