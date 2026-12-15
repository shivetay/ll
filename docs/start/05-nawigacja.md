# 05. Nawigacja • LL-011, 021, 024, 025, 034, 036, 038, 052, 053, 057

Numery 01–55 to katalog widoków z projektów #83–87. Nie używaj ich jako numerów zadań, lekcji ani mechanik. Widoki opracowane wcześniej mają osobne klucze. [Zakres i źródła](01-gdd.md) · [Odzyskiwanie](04-zapis.md).

## Główne przejścia

```text
44 → 45 → 46 → kreator → 52 → H
     45 → 47 → 53 → bezpieczny cel
H ↔ M     H ↔ MAG     H ↔ 11     H ↔ 25
H → 02 → 03 → 01 → Z → 05 → P → 06 → 53 → 07 → R
R → T → R     R → 09 → P     R → 08 → 01
R → 10 → POW → H
```

| Klucz | Funkcja i dozwolony powrót |
|---|---|
| H | Kryjówka. Stół otwiera 01 albo 02, drzwi M, skrzynia MAG. Wstecz otwiera pauzę. |
| M | Mapa miasta. Otwiera odkryte miejsca, tawernę, rynek, pasera, 19, 26–43. Wraca do H z zachowaniem kamery. |
| MAG | Magazyn. Karta → porównanie → zestaw lub wycena. Przy sprzedaży pokaż wyłączenia i sumę. Powrót do wejścia. |
| Z | Zwiad i notes. Po zakupie faktu sprawdź termin, odśwież mapę i przelicz prognozę. Wróć do 01 lub P. |
| P | Planer. Karty, oś, próba, B i walidacja 06. Wstecz utrwala szkic i wraca do przygotowań. |
| R | Raport po odsłonięciu. Rozgałęzienia według stanu umowy i praw. Dostęp do konsekwencji miasta, potem POW. |
| T | Powtórka. Wejście z ID wizyty i opcjonalnym zdarzeniem. Zamknięcie wraca do wybranego zdarzenia w R lub 09. |
| POW | Konsekwencje i powrót. Rozładunek, odzysk, regeneracja, naprawy, potem H. Ponowne otwarcie zachowuje stan przeniesionych rzeczy. |

Z H otwieraj warsztat, laboratorium, ogród, bibliotekę, trening, garderobę i mechanika przez wspólną trasę room(room_id). Sprawdź poziom pomieszczenia. Zamknięte pokazuje warunek i koszt rozbudowy. Wewnątrz wybór stanowiska → podgląd zasobów → potwierdzenie → kolejka → odbiór. Ogród może otworzyć recepturę w laboratorium, biblioteka schemat w warsztacie, trening nauczyciela w 35. Zachowaj źródło, slot i stanowisko. Po powrocie przelicz stan. Wyjście nie anuluje pracy.

## Tabela przejść

| ID | Ekran | Wejście | Akcja i warunek | Wstecz |
|---|---|---|---|---|
| 01 | Karta aktywnego zlecenia | H, 25 | Aktywna umowa. Otwórz zwiad, 05 lub 08. Gdy zamknięta pokaż raport. | H |
| 02 | Tablica dostępnych zleceń | H, M | Wybierz ofertę → 03. Przy braku pokaż godzinę rotacji. | Lista z filtrem |
| 03 | Szczegóły oferty | 02, 25 | Porównaj termin i cenę. Akceptacja → 01. Zajęte miejsce → bieżąca umowa. | 02 z zaznaczeniem |
| 04 | Kalendarz i zegar świata | H, 01 | Podgląd czasu bez kosztu. Przesunięcie tylko po potwierdzeniu skutków. | Źródło z nową minutą |
| 05 | Torba i sakiewka | 01, P, MAG | Przenieś sprzęt. Pokaż masę i rezerwacje. Zastosuj → P. | Przy anulowaniu przywróć zestaw |
| 06 | Weryfikacja planu | P | Błąd → krok P. Ryzyko → potwierdzenie. Zatwierdzenie → 53 → 07. | P do momentu intent |
| 07 | Skok w toku | 53, pasek H/M | Ukryty wynik. Po czasie → R. Zablokuj ponowny start. | H z neutralnym paskiem |
| 08 | Etapy zlecenia | 01, R | Pokaż wagi, ukończone etapy i warunki. Kontynuuj → 01 lub odbiór → 10. | Źródło |
| 09 | Nieudany skok | R | Wybierz przyczynę → T. Popraw → kopia P, jeśli umowa nadal otwarta. | R |
| 10 | Odbiór nagrody | R, 25 | Sprawdź prawo. Odbierz raz → POW. Przy braku miejsca zachowaj dostawę. | Źródło z aktualnym stanem |
| 11 | Karta postaci | H, MAG | Wybierz rozwój 12, efekty 16, wygląd 17 lub reputację 18. | Źródło |
| 12 | Drzewko umiejętności | 11, 35 | Wybierz ścieżkę i rangę → 13 lub przebudowę → 15. | 11 lub nauczyciel |
| 13 | Szczegóły umiejętności | 12 | Pokaż wymagania i koszt. Po nauce przelicz 12 i 16. | 12 na tej samej randze |
| 14 | Awans poziomu | R, 11 | Pokaż przyznane w rozliczeniu PU, przejdź do 12. Bez kolejnego naliczenia. | Źródło |
| 15 | Przebudowa umiejętności | 12 | Symuluj zmiany i utratę synergii. Potwierdź cały zestaw → 12. | Porzuć kopię po decyzji |
| 16 | Aktywne efekty i synergie | 11, 05 | Pokaż źródło, limit i wygaśnięcie. Łącze → przedmiot lub 13. | Zachowaj wybrany efekt |
| 17 | Tytuły i personalizacja profilu | 11 | Podgląd tytułu i wyglądu. Zapis → 11. | Cofnij podgląd |
| 18 | Reputacja osobista | 11, M | Pokaż próg i jawne przyczyny. Łącze → 19. | Źródło |
| 19 | Księga kontaktów | H, M | Filtruj odkryte osoby → 20. Nieznane kontakty nie mają aktywnych linków. | Źródło |
| 20 | Profil NPC | 19, M, 25 | Sprawdź dostępność. Otwórz 21, 22, 23 lub 24. | Lista z filtrem |
| 21 | Rozmowa z NPC | 20, usługa | Odpowiedź wiążąca wymaga potwierdzenia. Zapisz węzeł i skutek razem. | 20 bez cofania rozstrzygnięcia |
| 22 | Wręczanie prezentów | 20, 21 | Wybierz dostępny egzemplarz, zatwierdź prezent i zmianę więzi. | Nie zużywaj przy anulowaniu |
| 23 | Zadania osobiste | 20, 25 | Sprawdź termin. Wizyta kontraktowa korzysta z 03. | 20 lub list |
| 24 | Przysługi i zobowiązania | 20, 21 | Przed obietnicą pokaż koszt i termin, potem wpis w 04. | Źródło |
| 25 | Poczta i korespondencja | H, 50 | Rozwiąż adres po ID → 03, 20, R albo 10. Wygasły wpis pokazuje historię. | H lub 50 |
| 26 | Wydarzenia miejskie | M, 27 | Pokaż czas wydarzenia, dostępność i miejsce. Przejdź do M. | Zachowaj datę |
| 27 | Gazeta i ogłoszenia | H, M | Artykuł → 26 lub 02. Plotkę oznacz źródłem. | Lista gazet |
| 28 | Łaźnia miejska | M | Podgląd czasu i regeneracji. Potwierdź → 04. | M |
| 29 | Dom gry „Trzy Kości” | M | Pokaż stawkę i limit. Wynik zapisuj przed odsłonięciem. | M bez cofania wyniku |
| 30 | Kantor „Złoty Gryf” | M | Sprawdź aktualność kursu i saldo. Zatwierdź jedną wymianę. | M |
| 31 | Stajnia i plac karawan | M | Porównaj termin karawany i zajętość → 04 lub 03. | M |
| 32 | Kuźnia „Żelazny Kruk” | M, MAG | Wybierz przedmiot, sprawdź koszt naprawy. Wynik → MAG. | Źródło |
| 33 | Sklep „Zielona Fiolka” | M, laboratorium | Wybierz porcje i sprawdź pojemność. Zakup → MAG. | Źródło |
| 34 | Zakład „Srebrna Igła” | M, garderoba | Podgląd stroju → potwierdzenie ceny i wariantu. | Przywróć poprzedni podgląd |
| 35 | Aleja Mistrzów | M, 12 | Sprawdź dostępność nauczyciela → 13 lub trening. | Źródło |
| 36 | Biblioteka miejska | M, biblioteka | Wybierz księgę lub mapę. Odczyt → notes wiedzy. | Źródło |
| 37 | Ratusz | M | Wybierz sprawę i potwierdź opłatę. Pokwitowanie → 25. | M |
| 38 | Teatr królewski | M, 26 | Sprawdź termin i bilet. Wydarzenie → 26. | Źródło |
| 39 | Dwór szlachecki | M, 23 | Sprawdź prawo wejścia. Spotkanie → 21. | Źródło |
| 40 | Kościół św. Idziego | M | Wybierz usługę i zobacz jawny skutek przed zatwierdzeniem. | M |
| 41 | Antykwariat | M, MAG | Wskaż egzemplarz do wyceny. Akceptacja oferty osobno. | Źródło |
| 42 | Krucza Giełda | M, MAG | Sprawdź ważność oferty i dostępność partii. Wynik → MAG. | Źródło |
| 43 | Sanktuarium Bractwa | M, 12 | Pokaż warunki mistrzostwa. Dostępna próba → 03. | Źródło |
| 44 | Ekran startowy | Start | Załaduj preferencje i indeks → 45. Problem → 54. | Zamknięcie aplikacji |
| 45 | Menu główne | 44, pauza | Kontynuuj → 53. Nowa → 46. Zapisy → 47. Opcje → 48, 49, 55. | Potwierdź wyjście |
| 46 | Nowa gra i profile | 45, 47 | Wolne miejsce → kreator → podsumowanie → 52. Zajęte → 47. | Poprzedni krok z formularzem |
| 47 | Zarządzanie zapisami | 45, 54 | Porównaj rewizje. Po wyborze → 53. Brak kopii → 54. | 45 |
| 48 | Grafika, dźwięk i język | 45, pauza | Zmień język, audio lub obraz. Odtwórz próbkę na żądanie. | Źródło po zapisie preferencji |
| 49 | Dostępność | 45, 48 | Podgląd skali, kontrastu i ruchu. Zachowaj wybór globalnie. | Źródło bez utraty fokusu |
| 50 | Powiadomienia | H, 45 | Otwórz dostępny wpis → 25 albo R po weryfikacji profilu. | Lista z pozycją |
| 51 | Encyklopedia i pomoc | Dowolny ekran | Indeks pomocy → artykuł lub lekcja 52. Bez zmiany świata. | Dokładnie ten sam krok |
| 52 | Samouczek i lekcje | 46, 51, 53 | Pierwsze szkolenie → H. Powtórzenie jako ćwiczenie bez nagród. | Pauza szkolenia lub 51 |
| 53 | Ładowanie i wskazówki | 45, 06, 47 | Rozstrzygnij wznowienie wg kolejności poniżej. Błąd → 54. | Anuluj tylko odczyt przed publikacją |
| 54 | Ostrzeżenia i błędy | Błąd | Pokaż bezpieczny opis i kod. Ponów to samo ID, odzyskaj → 47 albo wróć. | Ostatni poprawny widok |
| 55 | Prywatność i dane | 45, 48 | Zmień preferencje. Usunięcie wymaga świadomej decyzji → 47. | Anulowanie zachowuje profil |

## Kontrakt routera

Rekord powrotu zawiera route_id, identyfikator profilu i generacji, entity_id, numer rewizji, filtr, scroll, focus_id, kamerę i draft_id. Nie zapisuj referencji do węzłów. Przed przejściem sprawdź profil, istnienie obiektu, prawa dostępu i blokadę zapisu. Brak obiektu prowadzi do aktualnej listy z wyjaśnieniem. Otwarcie bieżącej trasy aktualizuje wybór, bez duplikatu. Łącze zewnętrzne weryfikuj jak zwykły wybór. Nie zmieniaj profilu automatycznie.

1. Wstecz zamyka kolejno klawiaturę, potwierdzenie, arkusz, szczegóły i widok. Modal przejmuje fokus oraz blokuje dotyk tła. Anulowanie decyzji finansowej zachowuje podgląd.
2. Przy niezapisanym formularzu daj dalszą edycję, zachowanie zgodnego szkicu albo świadome porzucenie. Podczas zatwierdzania blokuj drugi dotyk. Zmiana języka nie zeruje wyboru. Po zmianie rozmiaru przywróć fokus po ID.
3. Po wznowieniu 53 najpierw sprawdza poprawność danych i operację w toku. Następnie licznik, nowy raport, trwające szkolenie, zgodny szkic, H. Brak bohatera → 45. Stan trwały ma pierwszeństwo przed stosem. Przeterminowane prawo lub oferta wracają do listy, bez odtwarzania komendy.
4. W trakcie 07 można wrócić do H lub M z paskiem czasu. Ukryj zmienione saldo, nowe wpisy, stan świata i skutki. Blokuj wydatki z rezerwacji i upływ minut. Bezpieczny zakup za wolne środki wymaga osobnego ID. Przejście do R możliwe po odsłonięciu.
5. Przy małym ekranie zamień boczny panel na arkusz. Cele dotyku ≥48 dp, kolejność fokusu zgodna z listą kroków. Testuj PL i EN, skalę 100/125/150%, ekran 16:9 i 21:9, wyciszenie i ograniczenie ruchu.

## Próby przekrojowe

- Nowa postać → przerwane szkolenie → wznowienie → H. Brak automatycznie przyjętej drugiej umowy.
- 02 z filtrem → 03 → 51 → wstecz dwa razy. Ta sama oferta na liście, brak wydatku.
- P → 06 → podwójny start → H → zamknięcie → 53. Jeden visit_id i jeden raport.
- 25 → 10 → R → 10. Ta sama wypłata oznaczona jako odebrana. R → T → wstecz zachowuje zdarzenie.
- 47 → zmiana bohatera → powiadomienie starego bohatera. Brak obcych danych. Uszkodzona kopia jednego miejsca nie blokuje pozostałych.
- 32 → MAG → 32 po przeniesieniu narzędzia. Odświeżona dostępność bez podwójnej naprawy.
