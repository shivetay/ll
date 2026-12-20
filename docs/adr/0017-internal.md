# ADR 0017 · Próba dystrybucji na ścieżkę internal

## Kontekst

LL-004 i LL-031 pozostają otwarte. Właściciel zatwierdził próbę LL-032 bez połączenia z Play i bez stałego klucza. Próba dotyczy pakietu pl.shivetay.lockpicklords na Androida ARM64. Debug APK zachowuje własny pakiet i numerację.

## Decyzja

Zachowujemy jeden workflow budujący AAB. Rezerwację wyznacza [numer przebiegu GitHub](https://docs.github.com/en/actions/reference/workflows-and-actions/contexts) N w android-bundle.yml. Pierwsze pięć przebiegów zużyło numery do 10. Od N = 6 rezerwujemy 3N−2 i 3N−1 dla LL-031 oraz 3N dla LL-032. Numery 11–15 pozostają wolne. Nie wypełniamy luk. Maksymalne N wynosi 700 000 000. Oba workflow korzystają ze [wspólnej kolejki](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-workflow-concurrency). Ponowne wykonanie eksportu w tym samym przebiegu jest zabronione.

Osobny workflow ręczny przyjmuje identyfikator przebiegu i sumę AAB. Tylko właściciel może zaakceptować próbę z chronionego main. Warunki dotyczą również operatora ponowienia. Żadna próba nie wysyła żądań do Play. Artefakty są dostępne przez 14 dni. Kandydat ma wyłączoną funkcję ll031_probe.

## Rozważane opcje

Odrębne liczniki w różnych workflow mogłyby przydzielić ten sam kod. Przebudowa po akceptacji zmieniłaby podpis i sumę AAB. Zachowanie podpisanych bajtów pozwala zatwierdzić konkretny plik.

## Konsekwencje

Przed zmianą tożsamości workflow albo podłączeniem Play należy uzgodnić licznik z najwyższym wykorzystanym i zarezerwowanym kodem dla wszystkich ścieżek. W próbie jedynym źródłem numerów jest ten workflow. Odbiór LL-032 wymaga stałego podpisu, uprawnień, realnej wysyłki i instalacji przez testera ze sklepu.
