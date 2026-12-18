# ADR 0014 · Edytor zamku M1

## Kontekst

[LL-028](https://github.com/shivetay/ll/issues/28) wymaga edycji zamku i porównania wiedzy autora z wiedzą gracza. Narzędzie działa lokalnie jako główny ekran Godota 4.6. Preset Android pomija wtyczkę i jej tłumaczenia. CI sprawdza listę plików gotowego APK.

## Decyzja

Punktem wyjścia jest kopia [zamku](../../game/data/castles/m1.json) 7 × 3 z dwiema wartami i oknem 1800 s. Opcjonalne pole `design` w wersji 1 dodaje strefy, trasy, koszt i długość obserwacji w trzech punktach oraz cykliczne wydarzenie. Zwykłe paczki bez tego pola zachowują dotychczasowy zegar. Korzystamy z importera, projekcji wiedzy i symulacji gry. Osobny symulator w edytorze wymagałby utrzymania dwóch zestawów reguł.

## Praca z poziomem

1. Otwórz `game/project.godot` w Godocie i wybierz **LL M1**. Podaj nazwę bez rozszerzenia, maksymalnie 48 liter ASCII, cyfr, podkreśleń i myślników.
2. Wybierz zakładkę i rekord po lewej. Narzędzie pod listą określa działanie kliknięcia na mapie. Ściana usuwa pole ze strefy. Mgła zmienia tylko szkic gracza. Przy przenoszeniu punktu wybierz pole i użyj przycisku w prawym panelu. Możesz włączać wejścia west i south oraz przenieść wyjście east.
3. Zmiany formularza zatwierdzaj przez **Zastosuj**. Zmiana rekordu odświeża formularz. Historia obejmuje do 80 zmian dokumentu. Przywracanie usuniętych obiektów korzysta z katalogu szablonu. Plan kontrolny prowadzi przez pieczęć, księgę i wyjście.
4. Trasy są cykliczne od sekundy zero wizyty. Postoje trwają wielokrotność 10 s. Kolejne pola, także ostatnie i pierwsze, muszą być takie same lub sąsiadować bokiem. Suwak pokazuje planowany obchód, kierunek i zasięg wzroku. Reakcje na gracza sprawdza wykonanie.
5. Czas wydarzenia wpisuj w minutach od godziny 05.00 pierwszego dnia. Dla przedziału od 23.45 do 00.15 wpisz 1125 i 1155. Okres dobowy wynosi 1440. Zwiad zajmuje 720 minut świata i wymaga zachowania 1440 minut na wizytę.
6. Porównaj **Świat autora**, **Wiedza startowa** i **Po zwiadzie**. W ostatnim widoku wybierz miejsce obserwacji. Koszt i upływ czasu dotyczą kopii. **Sprawdź i uruchom** pokazuje błędy albo wyniki próby i wykonania. Porażka w skoku jest prawidłowym wynikiem symulacji.
7. **Zapisz szkic** pozwala zachować nieukończoną mapę jako `user://levels/nazwa.draft.json`. Eksport zapisuje sprawdzony `nazwa.json` i manifest `<sha256>.manifest.json` z wersjami i wynikami. Zapis korzysta z pliku tymczasowego. Po zmianie pliku poza edytorem użyj innej nazwy lub otwórz plik ponownie. Przycisk folderu otwiera katalog poziomów.

## Konsekwencje i kontrola

Eksport nie podmienia zamku w kampanii. Zakres obejmuje istniejący zestaw interakcji i sześciokrokowy plan M1. Generator modułów i schodów pozostaje w LL-041, a bot w LL-029. Testy `test_level_document`, `test_level_views` i `test_level_workspace` obejmują powtórny odczyt, porównanie bajtów i wyników, izolację wiedzy, granice czasu i edycję formularzy.
