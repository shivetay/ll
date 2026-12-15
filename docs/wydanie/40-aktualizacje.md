# 40. Premiera i aktualizacje

[Plan wydania](README.md) · LL-003, LL-015, LL-031, LL-032, LL-064, LL-065, LL-066, LL-067, LL-068, LL-070, LL-071, LL-072, LL-073, LL-074, LL-075, LL-076, LL-077, LL-078

## Warunki premiery solo

[Lista dowodów](odbior.csv) opisuje proponowane decyzje. Każdy punkt wymaga wersji, odpowiedzialnej osoby i odnośnika do dowodu. Wynik SKIP jest dozwolony tylko dla warunkowej funkcji wyłączonej w danym RC, z uzasadnieniem. Decyzję o wydaniu podejmuje właściciel. Dokument nie uruchamia publikacji.

| Kolejność | Właściciel i dowód | Powód zatrzymania |
|---|---|---|
| LL-064–068 | QA i właściciel konta, zgodność manifestu, wymagane testy konta, sprzęt, kalibracja | Brak dostępu do produkcji, luka krytyczna, nierozwiązane przerwanie zapisu |
| LL-070–071 | Wydawca, zgodne opisy, prawa, realne zrzuty, deklaracje i kontakt | Obietnica nieobecnej funkcji, niepotwierdzony przepływ danych |
| LL-072 | QA, powiązane wyniki wzorców i testów pre-launch | S0/S1, niedziałający profil, brak dowodu na urządzeniu |
| LL-073 | Opiekun wydania, próba odzyskiwania i plan dyżuru | Brak osoby mogącej zatrzymać wdrożenie albo odtworzyć testowe dane |
| LL-074 | Właściciel, commit, tag po autoryzacji, hash, symbole i notatki PL/EN | Inny pakiet niż zaakceptowany |
| LL-075 | Tylko przy usługach, test zgodności N−1 i N przed klientem | Usługa niezgodna ze starszym klientem |
| LL-076 | Właściciel, zaakceptowana lista rynków, data i artefakt | Brak zgody na konkretną publikację |
| LL-077 | Dyżurny, raport instalacji i pierwszego zlecenia, kontrole 24 i 72 h | Regresja, brak możliwości dalszej gry lub rozbieżna wypłata |

Cele projektu LL-072 to crash rate <1%, ANR <0,47% i user-perceived crash <1,09%. Zapisz nazwę miary z aktualnego źródła, okres, populację i mianownik. Nie traktuj braku próbki jak 0%. To wewnętrzne kryteria projektu. Przy zbyt małej próbie odnotuj niewiadomą i konieczność decyzji po zebraniu danych. Weryfikuj też błędy jakościowe i konkretny model telefonu.

## Pierwsze wydanie a następne wersje

Pierwsze wydanie produkcyjne według [instrukcji Play](https://support.google.com/googleplay/android-developer/answer/9859348?hl=en) nie ma wyboru procentu wdrożenia. Sprawdź kraje przed publikacją. Kontroluj ryzyko poprzez wersję wewnętrzną, zamknięty test, zatwierdzenie rynków i gotowość poprawki. Po udostępnieniu zainstaluj wersję ze sklepu i przejdź szkolenie offline. Nie obiecuj, że zatrzymanie dystrybucji automatycznie naprawi już zainstalowaną aplikację.

Dla późniejszych aktualizacji użyj [wdrożeń etapowych](https://support.google.com/googleplay/android-developer/answer/6346149?hl=en) tam, gdzie są dostępne. Proponowane etapy 5%, 20%, 50%, 100%. Przed każdym zwiększeniem wymagaj co najmniej 24 h obserwacji, wystarczających danych i jawnej decyzji. Przy niskiej próbie przedłuż obserwację. Jeżeli wystąpi nowa utrata danych, blokada lub wzrost krytycznych błędów, wstrzymaj rozszerzanie. Dla wersji już zainstalowanych przygotuj poprawiony pakiet z wyższym kodem i odczytem najnowszego zapisu. Nie zakładaj, że instalacja starszej wersji cofnie migrację.

## Propozycja planu po premierze

| Okres | Pierwszeństwo | Sprawdzenie |
|---|---|---|
| 0–24 h | Start, instalacja, pierwsza umowa i kanał pomocy | Weryfikacja pakietu i zgłoszeń w podziale na urządzenia |
| 24–72 h | Wznowienie, wypłaty, wydajność, odczyt danych | Porównanie z wynikami zamkniętej bety. Decyzja o dalszym wsparciu lub pilnej poprawce. |
| Dni 4–14 | Poprawki 1.0.x, teksty, dostępność | Przypadek regresji dla każdego błędu i migracja N−1 → N |
| Tygodnie 3–6 | Kandydat 1.1, urozmaicenie słabo reprezentowanych umów i ulepszenia planera | Ten sam bank oraz niezależne ziarna kontrolne. Porównanie skuteczności i zysku po kosztach. |
| Tygodnie 7–12 | Ocena rozszerzenia 1.2, kolekcje, dalsze cele na L30 | Ukończenie starych umów, zachowanie odznak i brak ponownej wypłaty |
| Każdy kolejny kwartał | Przegląd zgodności Play, bibliotek, kosztu utrzymania i dostępności | Decyzja, czy kontynuować, przesunąć lub odrzucić propozycję |

Każda zmiana danych zachowuje wersję przyjętej umowy i zamrożone zasady istniejącej wizyty. Balans nowych ofert działa od następnej publikacji. Przy zmianie katalogu mapuj ID i weryfikuj starsze ślady. Jeśli odtworzenie historycznej animacji nie jest możliwe, pozostaw raport. Nie dodawaj kampanii ani PvP w ramach zwykłej aktualizacji solo.

Informacja o wersji w PL/EN podaje zmiany widoczne w grze, wpływ na zapisy, znane ograniczenia i kontakt. Wypełnij dopiero dla wydanego zakresu. LL-078 jest osobną decyzją marketingową. Wydanie nie jest automatyczną zgodą na kampanię, telemetrię lub wydatek.
