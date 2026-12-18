# ADR 0011 · Neutralny licznik skoku M1

## Kontekst

[LL-024](https://github.com/shivetay/ll/issues/24) obejmuje zamek i dziedziniec M1 z harmonogramem. Gracz może wyjść do Rozpoznania i kryjówki, a Android może zatrzymać proces podczas skoku.

## Decyzja

1. W przygotowaniu gracz sprawdza torbę i sakiewkę. Dopiero „Ruszamy” na ekranie potwierdzenia zatwierdza wizytę. [Zamiar](../../game/core/offline/journey.gd) utrwala rezerwację, plan, ziarno i czas prezentacji. [Licznik](../../game/core/offline/countdown.gd) bierze 10 sekund plus 3 za każdą rozpoczętą minutę jawnego planu sprzed losowania, z ograniczeniem do 30–180 sekund.
2. Gra zapisuje wynik i ślad w fazie `committed_hidden` przed uruchomieniem zegara. Czas świata, zmęczenie i notatki pozostają sprzed wizyty. Portfel pokazuje wolne saldo po rezerwacji. Nie można zmienić planu, wykonać zwiadu, przełączyć wariantu ani rozpocząć kolejnego skoku.
3. Pasek w kryjówce i Rozpoznaniu otwiera ten sam licznik. Można wrócić do notatnika. Nie ma pomijania ani powiadomień. Po upływie czasu gra jedną operacją publikuje raport, rozlicza sakiewkę i aktualizuje świat. Na ekranie licznika raport otwiera się automatycznie. W kryjówce pojawia się komunikat, a w Rozpoznaniu przycisk raportu.
4. Odliczanie korzysta z czasu monotonicznego procesu. Przy ciągłości zegara po powrocie widać pozostały czas. Przy braku punktu odniesienia lub cofnięciu zegara gra ujawnia zapisany wynik od razu. Po utracie odpowiedzi przy ujawnianiu sprawdza identyfikator wizyty na dysku.

## Alternatywy i konsekwencje

Czas wykonania zdradzałby wcześniejszy odwrót. Zegar kalendarzowy pozwalałby zmienić odliczanie ustawieniami telefonu. Wybrany wariant pozwala wcześniej zobaczyć raport po zabiciu procesu, ale zachowuje wynik i koszt. M0, próby i wcześniej zapisane zamiary bez czasu prezentacji zachowują dotychczasowe działanie. Docelowe miasto, zakupy, trening i archiwum będą wymagać własnych kontroli przy wdrożeniu tych systemów.

## Kontrola na Androidzie

1. W obu wariantach M1 przygotuj skok z jednym złotem w sakiewce. Anuluj potwierdzenie, potem szybko dwukrotnie dotknij „Ruszamy”. Sprawdź pojedynczy licznik i brak informacji o zdarzeniach.
2. Wróć do Rozpoznania i kryjówki. Sprawdź pasek, wolne saldo i blokadę zwiadu. Dotknij paska i odłóż aplikację do tła. Po powrocie w tym samym procesie odliczanie nie powinno zaczynać się od nowa.
3. Poczekaj na raport. Przy kolejnym skoku zakończ proces w trakcie odliczania i otwórz grę. Sprawdź, że raport jest od razu dostępny. Ponowne otwarcie tego raportu nie może zmienić numeru próby ani salda.
