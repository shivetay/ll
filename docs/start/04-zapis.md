# 04. Zapis, migracje i wznowienie • LL-015, 024, 025, 040, 052, 066

[Stan obecny](../../game/core/save_service.gd) · [Dane](03-dane.md) · [Trasy powrotu](05-nawigacja.md)

## Co istnieje

Schemat 1 obsługuje slot_0.json, slot_0.tmp i slot_0.bak w user://save. Dokument zawiera schema, profile i sha256 z JSON.stringify(profile). [Walidator v1](../../game/core/profile.gd) wymaga dokładnie siedmiu liczników. Poziom od 1, xp, gold, gems, skill_points, reputation i heat od 0. Nie rozszerzać pliku v1 polami nowej gry. Dzisiejszy Boot może utworzyć pusty profil techniczny bez bohatera.

## Projekt schematu 2

Trzy miejsca lokalne 0–2 według projektu widoku 46. Numer oznacza miejsce w menu. Każde utworzenie nadaje nowe nieprzenoszone ID profilu. Stałe nazwy plików wynikają wyłącznie z walidowanego ID oraz numerów rewizji. Nazwa ekranowa pozostaje tekstem użytkownika.

| Ścieżka względna pod user://save/v2 | Zawartość |
|---|---|
| installation.json | Język, dostępność, obraz, głośność, wybory prywatności, ostatnie ID. W razie braku opcjonalne integracje wyłączone. |
| index.json | Trzy wpisy slot, profile_id, generation, status (empty, live, deleted), rewizja indeksu i suma. Przy usunięciu zachowaj znacznik generacji. |
| profiles/{id}/current.json | Manifest schema, profile_id, generation, rev, previous_rev, content, generator, sim, op_seq, lista plików z rozmiarem i SHA-256, suma manifestu |
| profiles/{id}/previous.json | Ostatni zweryfikowany manifest do odzyskania |
| profiles/{id}/{rev}/state.json | Pełny stan z 03, także źródłowy plan, rezerwacje i prawa |
| profiles/{id}/{rev}/visits.json | ID wizyt, stan wykonania, ewentualna migawka zamiaru, raport, bezpieczna projekcja sprzed wyniku, licznik |
| profiles/{id}/{rev}/ledger.json | Klucze operacji, skrót żądania, wynik, odebrane prawa, przetworzone wydarzenia |
| profiles/{id}/traces/{hash}.json | Niezmienne ślady. Ostatnie 10 dostępnych w profilu, dodatkowo chronione referencje poprzedniej rewizji |

Indeks i ustawienia mają własną rotację tymczasowego pliku i kopii. Indeks nie dubluje złota ani etapu. Czytaj je z manifestu po walidacji. Ślady historyczne są opcjonalne po rozliczeniu. Przy pierwszym zapisie wyniku ślad musi przejść kontrolę przed zatwierdzeniem. Suma wykrywa uszkodzenie. Lokalna suma nie zapewnia ochrony przed świadomą edycją. Bez tokenów usług i danych telemetrycznych.

## Kiedy i co utrwalać

| Zdarzenie | Granica operacji |
|---|---|
| Kreator i szkolenie | Przed zatwierdzeniem formularz roboczy. Po zatwierdzeniu opublikuj profil w indeksie po sprawdzeniu jego pierwszego manifestu. Zapisuj każdy ukończony krok. |
| Edycja planu | Po 2 s bez edycji, przy opuszczaniu i przejściu w tło. Zachowaj szkic i wybór, odrzuć spóźnioną prognozę. |
| Przyjęcie umowy, zakup, trening, zmiana ekwipunku, postęp czasu | Jedna komenda obejmuje wszystkie koszty, produkty, zdarzenia okresowe i aktualizację praw. Potwierdzenie UI po zapisie. |
| Start skoku | Zapisz intent z profile_id, visit_id, op_id, wersjami, seedem, planem, światem, wiedzą i zablokowanymi zasobami. Nie pobieraj ich drugi raz przy wznowieniu. |
| Wynik | Raz zapisz skutki, czas świata, rezerwacje, zamknięcie lub etap, prawa, raport, ślad i timer. Pokaż 07 dopiero po tym kroku. |
| Odbiór | W tej samej rewizji oznacz prawo jako odebrane, zapisz zmianę salda lub dostawę oraz dowód. |
| Ręczne „Zapisz teraz” | Projekt polecenia opróżnia kolejkę szkicu i pokazuje numer ostatniej rewizji. Nie daje osobnego punktu przewijania zakończonych transakcji. |
| Pauza Androida | Zatrzymaj komendy, zapisz pozostały czas i szkic w miarę możliwości. Wcześniejszy trwały stan wystarcza do poprawnego restartu nawet po zamknięciu bez powiadomienia systemowego. |

## Publikacja rewizji r+1

1. Jeden piszący dla otwartego profilu. Porównaj profile_id, generację, numer bazowy i klucz operacji. Zbuduj nową kopię w pamięci. Przy błędzie walidacji nie publikuj części.
2. Przygotuj komplet w świeżym katalogu. Zapisz pliki tymczasowe, opróżnij bufory, zamknij, sprawdź status, odczytaj ponownie, porównaj liczbę bajtów, skróty i zależności. Nie nadpisuj danych wskazywanych przez żaden ważny manifest.
3. Przygotuj manifest tymczasowy w tym samym katalogu co current. Sprawdź spójność ID i wersji wszystkich części. Skopiuj poprawny current za pośrednictwem osobnego pliku tymczasowego do previous. Nigdy nie zastępuj dobrej kopii wadliwym current.
4. Podmień wskaźnik current w obrębie jednego systemu plików. Jest to punkt zatwierdzenia. Zweryfikuj odczyt przed potwierdzeniem w UI. Przy nieznanym wyniku operacji zablokuj nowe zapisy, odczytaj manifest i rozstrzygnij po ID komendy. Nie naliczaj kompensacji na ślepo.
5. Usuń osierocone katalogi dopiero po sprawdzeniu obu wskaźników. Nie wybieraj najwyższego numeru z dysku bez opublikowanego manifestu. Sprawdzić na urządzeniu podmianę istniejącego pliku i trwałość po utracie zasilania. Sam flush nie dowodzi trwałości danych i wpisu katalogu.

## Rozstrzyganie ponowień i awarii

Klucz żądania składa się z profile_id, generacji i op_seq. Powtórzenie z identycznym skrótem treści zwraca zapisany wynik bez zmiany rewizji. To samo ID z inną treścią daje OP_CONFLICT. Dwa różne żądania dotyczące tej samej nagrody mają dodatkową blokadę unikalności right_id. Po usunięciu starego śladu zachowaj dowód wypłaty. Przy kompresji dziennika zachowaj najwyższy zamknięty numer i prawa. Nie wykonuj ponownie starych numerów bez rekordu.

Przykład kontrolny. Przy saldzie 100 i prawie +25 rewizja 8 ma saldo 100 i prawo pending. Rewizja 9 ma 125 i claimed. Kliknięcie w poczcie, potem w raporcie pozostawia 125. Przy pełnym magazynie zachowaj dostawę do odbioru z tym samym ID. Nie dokładaj po raz drugi części pieniężnej.

| Ostatni stan | Decyzja po starcie |
|---|---|
| draft | Odtwórz zgodny szkic. Po zmianie danych wymuś walidację, zachowaj treść do poprawy. |
| intent | Ponów dokładnie tę samą symulację ze snapshotu. Bez zgodnej wersji pokaż 54, zachowaj dane i zablokuj nowy start. |
| committed_hidden | Czytaj gotowy wynik. Przy wiarygodnej ciągłości odejmij od zapamiętanego czasu tylko monotonicznie zmierzony odcinek. |
| revealed | Otwórz raport albo ostatni dozwolony ekran. Wiadomość identyfikuj przez visit_id. |
| claimed | Pokazuj historię. Odbiór wyłączony. |

Stan prawa jest niezależny od fazy wizyty. Dla projektu M1 czas prezentacji = clamp(10 + 3 × ceil(plan_s / 60), 30, 180) sekund. Plan 1200 s daje 70 s, po 42 s pozostaje 28 s. Zmiana daty telefonu nic nie daje. Przy braku wiarygodnej ciągłości odsłoń utrwalony raport zgodnie z LL-052, #83 i #88. [Symulacja](../solo/Lockpick-Lords-symulacja-skoku.md) §2 pkt 5 stosuje tę samą zasadę. W obu przypadkach brak powtórnego rozliczenia i przesunięcia świata.

## Migracja, odzysk i usunięcie

1. Pierwszeństwo ma wiarygodny znacznik usunięcia. Przy niespójnym indeksie nie wskrzeszaj profilu przez skan danych. Pokaż diagnostykę. Rozróżnij nieznaną nowszą wersję i uszkodzenie. Nowsza wersja blokuje automatyczny powrót do starszej kopii.
2. Jeśli brak aktywnej generacji v2 i dowodu wcześniejszego importu, sprawdź v1 zgodnie ze starym algorytmem. Poprawną kopię po uszkodzeniu głównego pokaż w 47. Dwie uszkodzone izoluj. Brak plików oznacza wolne miejsce.
3. Pusty profil równy wartościom początkowym prowadzi do kreatora. Inny poprawny profil zachowuje siedem liczników. Uzupełnij tożsamość w 46, wstaw puste kolekcje, 9 zer rang, minutę 960 i nieukończone szkolenie. Brak dowodu historycznej nagrody nie odblokowuje jej automatycznie. Przy przekroczeniu nowych limitów pokaż konflikt do naprawy. Nie obcinaj licznika.
4. Zapisz nową generację na kopii. Opublikuj w indeksie równocześnie wpis i skrót źródła importu. Po restarcie nie importuj ponownie. Zachowaj v1 do weryfikacji. Po świadomym usunięciu usuń także powiązane kopie v1. Znacznik importu pozostaje w indeksie.
5. Przy uszkodzeniu current odczytaj pełny previous przez 47 i pokaż zmianę etapu. Wymagaj świadomego potwierdzenia przywrócenia starszego stanu. Nie łącz portfela, praw i danych wizyty z różnych rewizji. Przy błędnym samym śladzie odtwórz raport bez animacji.
6. Przy usunięciu pokaż nazwę i skutki. Po potwierdzeniu opublikuj deleted dla generacji, zamknij sesję i dokończ czyszczenie idempotentnie. Nie wracaj do starego indeksu po przerwaniu czyszczenia. Ponowne użycie miejsca tworzy nowe ID.

## Macierz odbioru

Przerwij proces kolejno przed zapisem, po każdej części, po previous, po podmianie current i przed odpowiedzią UI. Do podmiany oczekuj r, po niej r+1, zawsze kompletu. Powtórz dla zakupu, intent, wyniku i odbioru. Osobno sprawdź brak miejsca, obcięty JSON, zły skrót, pomieszane profile, dwukrotną migrację, zmianę wersji, jedenasty ślad, przerwane usuwanie i powrót po zmianie zegara. Zapisz wersje, fazę przerwania, aktywną rewizję oraz saldo przed i po. Test aktualizacji APK wymaga zgodnego podpisu obu wersji.
