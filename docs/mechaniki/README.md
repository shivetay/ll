# Lockpick Lords • mechaniki uzupełniające 21–25

Kontynuacja [GDD 3.0](../start/01-gdd.md) i [produkcji 07–20](../produkcja/README.md). Numeracja dotyczy listy przygotowań do implementacji. Wcześniejszy projekt [22 systemów solo](https://github.com/shivetay/ll/blob/4dcf55182d524444e0ac60ded2417f0f9760e1a3/docs/solo/Lockpick-Lords-systemy.md) ma własną numerację. Zachowujemy kierunek [ADR 0001](../adr/0001-solo.md), zasady [postaci](https://github.com/shivetay/ll/blob/75e33b4036ea28f4540506942a050d7e073700cc/docs/solo/Lockpick-Lords-postac.md) i wcześniejsze progi balansu. Poniższe rozszerzenia opisują projekt do przeglądu.

| Kolejność | Pytanie gracza | Nowa propozycja do oceny |
|---|---|---|
| [21 • Efekty](21-efekty.md) | Dlaczego druga premia nie poprawia wyniku? | Jawna polityka grup, remis po ID i ochrona przed zużyciem nieskutecznej dawki |
| [22 • Powrót](22-powrot.md) | Czy mogę zagrać bez pieniędzy i sprawnego sprzętu? | Dobór drogi powrotu, obsługa pełnego magazynu i list zastępujący wskazówkę Borysa |
| [23 • Mistrzostwo](23-mistrzostwo.md) | Po co grać po L30 i zmianie specjalizacji? | Kwalifikacja od chwili przyjęcia, dowody z wielu wizyt i pomiar przepływu złota |
| [24 • Różnorodność](24-roznorodnosc.md) | Czy zlecenia rzeczywiście się różnią? | Klucze podobieństwa, remisy, historia częściowej wymiany i wyróżnione wydarzenia |
| [25 • Spójność](25-spojnosc.md) | Co stanie się z przyjętą sprawą po zmianie świata? | Kolejność konfliktów, ochrona przed niedostępnością i zamknięcie wadliwej umowy |

Kolejna część to [produkcja i wydanie 26–40](../wydanie/README.md) wraz z rejestrami, planem testów i materiałami sklepowymi.

## Próba łączona do wdrożenia w Godot

1. Profil L30 z limitem K5, H100, F100, zerowym saldem i pięcioma porażkami. Po bezpłatnym odpoczynku oczekuj F0. Sprawdź trzy osiągalne oferty, w tym pomocową i zwykłą K5 z różnymi celami.
2. Przyjmij pomocową z zestawem szkoleniowym. Otwórz próbę dwukrotnie. Ta sama jednorazowa premia jest dostępna przy starcie, zestaw nie może być przekazany do kolekcji. Zmiana dekoracji nie wpływa na ofertę.
3. Opcjonalna zmiana grafiku usuwa jedyny termin. Oczekuj odrzucenia zmiany albo zgodnego zastępstwa. Wykonaj cel z wymaganym zwrotem dokładnie w terminie umowy, przy zachowaniu wcześniejszego wyjścia z miejsca.
4. Przerwij proces przy publikacji wyniku. Po odzyskaniu odczytaj ten sam rezultat. Przy sukcesie jedna zmiana serii do zera, jedno oddanie zestawu, jeden postęp wyzwania zgodny z metodą i jedna rotacja. Odbierz tę samą nagrodę przez pocztę i raport. Saldo ma wzrosnąć tylko raz.
5. Otwórz powtórkę i zmień język. Porównaj stan po odbiorze. Brak nowej umowy, premii i postępu. Po przełączeniu profilu brak danych poprzedniej postaci.

## Kontrola referencyjna

Z katalogu repozytorium uruchom `python3 docs/mechaniki/proby.py` i `python3 docs/produkcja/sprawdz.py`. Pierwszy [model](proby.py) sprawdza jedną grupę BEST i progi F, liczenie zamknięć, ochronę przed powtórzeniem, dowody wyzwań, filtr podobieństwa oraz sortowanie sześciu faz świata w 720 permutacjach. Drugi weryfikuje wcześniejsze katalogi i model balansu. Oba działają na danych syntetycznych lub projektowych. Próba łączona, solver, awarie plików, wygląd i sterowanie wymagają późniejszej implementacji oraz testów urządzenia.
