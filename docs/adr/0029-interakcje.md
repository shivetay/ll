# ADR 0029 · Interakcje w skoku A22–A26

## Kontekst

Trzecia część [LL-039](https://github.com/shivetay/ll/issues/39) rozwija [obieg kluczy](0027-klucze.md) i [efekty wizyty](0028-efekty-wizyty.md). [Karty A22–A26](../solo/Lockpick-Lords-karty-akcji.md) działają tylko w symulacji. Zakres wydania 1.0, publiczny planer i format profilu pozostają bez zmian.

## Decyzja

- A22 wymaga etapu plant, właściwego egzemplarza i odbiorcy na tacce I38. A23 wymaga dwóch różnych egzemplarzy oraz zgodności z oryginałem I37. Własna replika wymaga Przebiegłości V. W obu kartach symulacja ponownie sprawdza stan przed zmianą właściciela, masy, miejsc i dowodu etapu. Podmiana wymaga udźwigu po wymianie, może wykorzystać miejsce oddanej repliki.
- A24 wymaga Siły III i wskazanego przez prefab sąsiedniego pola. Po 90 s bazowego czasu przeszkoda przechodzi na wolne pole. A* odczytuje bieżące położenie przeszkód. Ściany i układ bazowy pozostają stałe.
- A25 i A26 korzystają z aktualnej kwestii rozmówcy. Wątpliwość przy ocenie roli może otworzyć kwestię. Odmowa wymagająca oryginału zamyka tę drogę. Kontakt musi trwać do końca karty. Ukończenie dokładnie na granicy rozmowy jest dozwolone. Okazja lub użycie argumentu schodzi na początku, rzut następuje po ukończeniu.
- Wymówka wymaga Przebiegłości II. Porażka daje −2 zaufania raz w rozmowie. Perswazja wymaga Charyzmy III, zmienia zaufanie o +2 lub −1 raz na cel i zapisuje decyzję. Odmowa wskazuje drogę zastępczą scenariusza. Charyzma VI pozwala raz w wizycie ponowić perswazję przez plan B, jeśli wystarcza czasu i pozostał argument. Rozliczamy wyłącznie końcowy wynik. Zaufanie mieści się w przedziale od −100 do 100.

## Rozważane warianty i skutki

Oddzielne kroki zabrania i oddania miniatury mogłyby pozostawić częściową zmianę po przerwaniu. Jedna operacja rozlicza oba egzemplarze. Ruch elementu mapy zapisujemy w stanie obiektu, dzięki czemu nie trzeba odtwarzać geometrii po zmianie wizyty. Kolejna wizyta w pamięci przejmuje stan miejsca, przedmiotów, etapów, argumentów, decyzji i zaufania. Otwarta rozmowa i reguły awaryjne dotyczą jednej wizyty. Pełne rozliczenie umów pozostaje w LL-040.

## Kontrola

[Transfery](../../game/tests/gut/test_interaction_transfer.gd), [trasy](../../game/tests/gut/test_interaction_route.gd), [dialogi](../../game/tests/gut/test_interaction_dialogue.gd) i [granice](../../game/tests/gut/test_interaction_limits.gd) sprawdzają oba wyniki, przerwania, ponowienia i powtarzalność śladów.
