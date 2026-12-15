# 27. Harmonogram produkcji grafiki

[Plan wydania](README.md) · LL-013, LL-014, LL-021, LL-025, LL-033, LL-034, LL-036, LL-055, LL-057, LL-070

Plan względny dla jednej linii produkcji grafiki. Tydzień oznacza pięć dni roboczych. T0 zaczyna się po przeglądzie prototypu LL-013. Terminy są hipotezą planistyczną. Nie ustalają daty publikacji. Grafik odpowiada za źródła, integrator za import, projektant za czytelność decyzji, QA za sprawdzenie urządzenia.

| Okno od T0 | Partia | Warunek rozpoczęcia | Wynik do przeglądu |
|---|---|---|---|
| T1 | Próba stylu | Wariant 4 planera i działająca siatka M0 | Jedna komórka ściany, bohater w ruchu, karta i podpis w dzień, noc, deszcz |
| T2–3 | Fundamenty UI | Zaakceptowany kontrast oraz kroje z licencją | 38 ikon i stany z kontrolką 07, kompozycje 05/06/07/09 |
| T4–6 | Zamek | Przyjęte kotwice i maski | F12, 12 klipów bohatera i cztery kierunki. Porównanie planu ze śladem. |
| T7 | Odbiór M1 | Integracja w grywalnym buildzie | PL/EN, skala 150%, brak migotania, lista poprawek i koszt na jednostkę |
| T8–11 | Rodziny miejsca | Eksport edytora LL-028 | 11 pozostałych rodzin, 48 prefabów i 72 obiekty rozdzielone na partie geometrii |
| T12–15 | Miasto i kryjówka | Potwierdzona nawigacja i dostępne poziomy | 13 wnętrz, 8 masek, 36 archetypów oraz pierwsza połowa pozostałych kompozycji |
| T16–18 | Pozostałe UI | Katalog akcji i stanów | Reszta z 51 kompozycji, A15–40, spójność kart i napisów |
| T19–24 | Obsada | Zaakceptowane próbki trzech osób | Trzy arkusze po 20 osób, każdy w sześciu ekspresjach |
| T25–26 | Stabilizacja | Zamrożona treść RC | Naprawy, prawa, zasoby 35–36, faktyczne kadry po przejściu prób urządzeń |

## Jak korygować harmonogram

Po każdej pierwszej partii mierz osobno czas szkicu, akceptacji, wariantów, importu i poprawek. Użyj mediany z minimum trzech podobnych jednostek. Dla grupy oblicz dni = zaokrąglenie w górę z (pozostała liczba × godziny na jednostkę × 1,2 / dostępne godziny dziennie). Przykład roboczy dla 20 portretów po 4 godziny na komplet przy 6 godzinach pracy daje 16 dni. Trzy takie partie to 48 dni, więc na tych założeniach okno T19–24 wymaga wydłużenia o 18 dni. Uaktualnij prognozę przed obiecaniem terminu.

W poniedziałek wybór maksymalnie dwóch otwartych partii, w środę przegląd w skali telefonu, w piątek odbiór lub konkretna lista zwrotów. Przy opóźnieniu ogranicz dekoracje dodatkowe przed zmniejszeniem czytelności trasy, znaków czy fontu. Zależne materiały sklepu powtarzaj po zmianie wyglądu RC. Nie odkładaj montażu całego atlasu na ostatni tydzień.
