# ADR 0016 · Wzorce symulacji LL-030

## Decyzja

[Plany](../../game/tests/golden/plans.json) określają wejście, kroki, ziarno i wyjątki od bazowego scenariusza. Godot uruchamia prawdziwe wykonanie wizyty. Każdy wzorzec zawiera wersje, skrót wejścia przed permutacją, pełny ślad faz, SHA-256 i zwrócony stan wizyty. Dodatkowy plik time.json obejmuje progi F, zaokrąglenia, miksturę tuż przed wygaśnięciem i w chwili wygaśnięcia, północ oraz terminy.

| Zestaw | Przypadki |
| --- | --- |
| M0 | Sukces, brak pieczęci, wykrycie, wyjście w 179 s, zamknięcie w 180 s |
| Zamek M1 | Sukces, linka, bieg w świetle, plan B po przekroczeniu czasu, odwrót w 600 s, ten sam plan A08 z udanym otwarciem i z porażką uruchamiającą plan B |
| Dziedziniec M1 | Alarm, powrót z planu B, południe z linką, zwiad i uśpienie, start minutę później |

[Wspólny workflow](../../.github/workflows/simulation.yml) uruchamia Linux ARM64 i x86_64 równolegle. Każdy runner porównuje oba przebiegi z tymi samymi plikami. Pierwszy proces działa w PL przy 30 FPS, drugi w EN przy 120 FPS z odwróconą listą straży. Między wizytami mija klatka. Sama symulacja jest synchroniczna. To sprawdza deterministyczność logiki. Wydanie pozostaje wyłącznie na Androida ARM64.

## Diagnostyka

Po imporcie z README uruchom z katalogu repozytorium (Python 3.9 lub nowszy)

```bash
python3 -B -m unittest discover -s scripts/ci -p 'test_golden*.py'
LL_GOLDEN_DIR=/tmp/ll-report python3 scripts/ci/golden.py
```

W razie rozbieżności pobierz z danego przebiegu artefakt LL030 dla swojej architektury. W difference.json znajdziesz pierwszy różniący się plan w kolejności katalogu, a w nim pierwszą zmienioną fazę, aktora, ścieżkę pola oraz obie wartości. Pole `encoding` oznacza zmianę zapisu JSON przy tych samych wartościach. Pole `invalid` wskazuje stronę z uszkodzoną strukturą fazy lub zdarzenia. Indeksy zdarzenia 0–3 oznaczają priorytet, aktora, numer i dane. Jeśli ślad jest równy, kontrola sprawdza też metadane i stan wynikowy. Błędy wejścia lub procesu mogą mieć wyłącznie opis błędu. Żadne dane profilu z telefonu nie są potrzebne.

## Zmiana wzorca

Identyfikatory składają się z małych liter ASCII i cyfr. Segmenty można oddzielać pojedynczym myślnikiem. Nazwy `plans` i `time` są zarezerwowane.

1. Ustal przyczynę różnicy, dodaj test reguły i porównaj wyniki. Po imporcie uruchom ręcznie `python3 scripts/ci/golden.py --candidates /tmp/ll-new`. Katalog docelowy musi być nowy. Oba przebiegi muszą się zgadzać. CI nie generuje kandydatów.
2. Przejrzyj różnice i przenieś tylko uzasadnione pliki do game/tests/golden. W opisie PR dodaj wiersz `Golden-Reason: powód zmiany`.
3. Właściciel repozytorium po przeglądzie wpisuje osobny komentarz `/accept-golden <pełne SHA ostatniego commita PR>` bez nawiasów. Agent nie może wpisywać tej komendy. Zmiana SHA wymaga nowej akceptacji. Ponów nieudane zadania w obu przebiegach Actions po dodaniu komentarza. Push sprzed otwarcia PR również wymaga ponowienia.
4. Pierwszy zestaw zatwierdzono w LL-030. Wyjątek dotyczy tylko przypiętego drzewa przy przejściu z pustego katalogu. Kolejne kontrole pobierają skrypt z gałęzi bazowej. GitHub identyfikuje autora po koncie, więc nie odróżni człowieka od narzędzia korzystającego z jego tokenu. Obowiązuje dotychczasowe obejście administracyjne.

## Pokrycie [S01–S16](../solo/Lockpick-Lords-symulacja-skoku.md)

Numery odwołują się do specyfikacji. Wiersze częściowe opisują granicę obecnego M0/M1. Testy uzupełniające są w [GUT](../../game/tests/gut/).

| ID | Obecna kontrola i zakres dalszych prac |
| --- | --- |
| S01 | 17 wzorców na obu CPU, permutacja NPC, ślady i stan |
| S02 | Widoczność, ukryta blokada i linka w test_heist i test_alarm_visit |
| S03 | Częściowo, granice rozpoznania w test_recon_rules. Pełne godziny rozmów pozostają do dodania |
| S04 | A31 poza aktualną talią M1 |
| S05 | Częściowo, deduplikacja źródeł w test_recon_rules. Pełny model relacji pozostaje do dodania |
| S06 | Pełne epizody podejrzenia pozostają do dodania |
| S07 | test_alarm_clock, granice od pierwszego alarmu |
| S08 | castle-forced i test_plan_b_boundaries, priorytet odwrotu |
| S09 | test_plan_b_rules, walidacja M1. Przedmioty powierzone wymagają rozszerzenia |
| S10 | Częściowo, test_alarm_clock i test_alarm_pursuit. Pełne zbiegi odruchów z A14 pozostają do dodania |
| S11 | test_alarm_clock i test_alarm_visit, czas na wyjście |
| S12 | test_offline_visit, test_countdown_save i test_report_save, wznowienie i jedno rozliczenie |
| S13 | Częściowo, odtwarzanie w test_alarm_replay. Licznik M1 nie ma pomijania |
| S14 | Częściowo, test_plan_b_visit i test_solver_evidence, próg 22/32 i 23/32. Cztery warianty K4 pozostają do dodania |
| S15 | Częściowo, test_report_rules. Pełne konsekwencje i reputacja w LL-040 |
| S16 | Częściowo, odzyskiwanie i migracja w test_offline_migration. Pełny graf i limit 64 pozostają do dodania |

Wzorce generatora umów i map wymagają LL-041, a rodziny prefabów i pełny katalog wyposażenia LL-055. W tych zadaniach należy uzupełnić odpowiednie przypadki z #30.
