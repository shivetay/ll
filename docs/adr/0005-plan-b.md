# 0005 · Plan B w M1

## Kontekst

[LL-018](https://github.com/shivetay/ll/issues/18) rozszerza karty LL-017. Długość wizyty M1 wynosi 1800 s. M0 i wcześniejsze wizyty 180 s zachowują dotychczasowe zasady wykonania i zapisu.

## Decyzja

- Plan ma postawę ostrożną lub śmiałą oraz uporządkowane reguły. W szkicu każda ma własne ID, indeks kroku, warunek i jedną akcję. Przy przesunięciu kroku reguła wędruje z nim. Usunięcie kroku usuwa jego reguły, a cofnięcie przywraca oba elementy.
- Złodziej najpierw rozlicza wynik końcowy. Od sekundy 600 wraca do znanego wyjścia. Odwrót ma pierwszeństwo przed regułą i odruchem oraz nie zajmuje slotu.
- Pierwsza pasująca reguła działa raz. Po jej sukcesie następuje kolejny krok. Niepowodzenie odnogi prowadzi do odwrotu. Ponowienie jest osobną opcją z limitem do trzech prób łącznie. Każda próba ponownie wymaga zasobu. Rozpoczęta karta zachowuje koszt po przerwaniu.
- Postawa ostrożna przy podejrzeniu szuka znanego miejsca ukrycia do trzech pól lub czeka do 15 s. Po wykryciu wraca. Śmiała po wykryciu próbuje zdobyć księgę i wraca. Raport zapisuje krok, sekundę, decyzję i powód.
- Spryt i Inteligencja współdzielą limit czterech reguł. Profil M1 bez awansów ma jeden slot i jedną próbę. Premie pochodzą spoza szkicu. Spryt (Przebiegłość) III, Inteligencja III i Inteligencja VI dają po jednym dodatkowym slocie. W tablicy rang profilu są to indeksy 1 i 5 zgodnie z [kolejnością ścieżek](../produkcja/13-sciezki.md). Utrata slotu zatrzymuje start i pozostawia reguły w szkicu.

## Rozważane warianty i skutki

Dowolny skok do wcześniejszego kroku mógłby zapętlić plan. Stała kontynuacja i ograniczone ponowienia wykluczają taki cykl. Jeden próg odwrotu dla wszystkich wersji wywołałby natychmiastowy powrót w starym oknie 180 s. Dlatego tylko scenariusz z kartami M1 korzysta z nowej logiki.

## Odbiór na Androidzie

1. Wybierz Rozpoznanie → Zaplanuj skok w nowej próbie M1. Wstaw A01 z limitem 30 s przed pierwszym krokiem. Sprawdź ostrzeżenie.
2. Zaznacz tę kartę, otwórz Plan B i wybierz czekanie do zmiany warty jako odpowiedź na przekroczenie limitu. Dodaj regułę. Oczekiwany czas wynosi 136 s. Sprawdź dostępność kolejnych kart.
3. Po trzech sekundach wyślij grę w tło, zamknij ją i wróć. Sprawdź postawę, regułę i kolejność kroków. W próbie sprawdź wpis o planie B w sekundzie 30 i brak zmiany salda.
4. Przywróć auto-trasę. Na początku dodaj czekanie do godziny za 11 minut. Próba powinna uruchomić obowiązkowy odwrót w sekundzie 600. Obejrzyj powtórkę i raport.
