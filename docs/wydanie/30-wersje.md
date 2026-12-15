# 30. Wersjonowanie gry i danych

[Plan wydania](README.md) · LL-004, LL-015, LL-031, LL-032, LL-064, LL-066, LL-072, LL-074

Obecny [preset debug](../../game/export_presets.cfg) ma version/name 0.1-dev, version/code 1 i pakiet pl.shivetay.lockpicklords.debug. Każdy automatyczny build dostaje tymczasowy podpis. Numer przebiegu Actions identyfikuje archiwum, a nie aktualizację sklepową. Ostateczny identyfikator pakietu wymaga decyzji właściciela przed pierwszą wysyłką.

## Propozycja numeracji

| Pole | Reguła | Przykład roboczy |
|---|---|---|
| versionName | główna.poboczna.poprawka, opcjonalny sufiks testowy | 0.3.0-beta.2 |
| versionCode | Jedna rosnąca sekwencja dla wszystkich ścieżek tego samego pakietu | 103 po 102, niezależnie od nazwy gałęzi |
| build_id | Pełny commit, wariant, numer przebiegu i powtórzenie | W zgłoszeniu można skrócić commit przy zachowaniu manifestu |
| schema | Wersja formatu konkretnego rodzaju danych | Profil v1 odróżniony od proponowanego v2 |
| content, generator, sim | Niezależne wersje katalogu, budowy świata i rozstrzygania | Zmiana wzoru podnosi sim, zmiana nazwy lokalizowanej zmienia treść |
| trace | Wersja dekodera zdarzeń | Starszy niedostępny ślad pozostawia obsługiwany raport |

[Wersjonowanie Androida](https://developer.android.com/studio/publish/versioning) stanowi podstawę dla versionCode i versionName. Wydanie rezerwuje kod w jednej serializowanej kolejce po sprawdzeniu najwyższego użytego kodu. Nie licz go z liczby commitów. Przerwanej rezerwacji nie wykorzystuj ponownie. Promocja tego samego AAB między ścieżkami zachowuje kod i SHA-256. Zmieniony pakiet otrzymuje nowy kod oraz pełną powtórkę zależnych testów.

## Manifest i zgodność

[Szablon](manifest.json) wiąże artefakt z wersją edytora, szablonami, SDK, identyfikatorem, certyfikatem publicznym, sumami, deklaracjami i dowodami. Wypełnij wartości z artefaktu. null oznacza brak pomiaru, nigdy pozytywny wynik. Archiwizuj z symbolami i informacją dla graczy. Bez haseł, plików kluczy i danych testera.

Przed akceptacją utwórz profil na N−1, przyjmij umowę, przygotuj szkic i zapis przed odbiorem. Zaktualizuj aplikację tym samym pakietem i zgodnym podpisem bez usuwania danych. Na N sprawdź migrację, sumę salda, drugi start, zgody, język i pojedynczy odbiór. Otwórz też najstarszy wspierany zapis, wadliwy oraz nowszy nieobsługiwany. Nie nadpisuj nowszego. Zasady w [04](../start/04-zapis.md).

## Zamrożenie

Kandydat otrzymuje dowód LL-072, decyzję LL-073 i archiwum LL-074. Tag v1.0.0 wyłącznie na osobne polecenie właściciela. Nie przebudowuj zaakceptowanego AAB tylko po to, by usunąć sufiks nazwy. Jeśli wersja ma trafić do produkcji jako 1.0.0, użyj tej nazwy w kandydacie, a kolejność RC zapisz w manifeście. Poprawka po premierze zachowuje możliwość odczytu danych już zapisanych przez wadliwy build.
