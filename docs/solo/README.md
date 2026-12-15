# Lockpick Lords • Zlecenia solo

Po samouczku gracz sam wybiera zlecenie. Generator ofert określa cel i warunki, generator map dobiera lokację, a katalog prefabów opisuje jej części.

**Widoki 01–10** • [Karta zlecenia, przygotowanie, wizyta i rozliczenie](Lockpick-Lords-kontrakt.md) · [Wspólna makieta offline](Lockpick-Lords-kontrakt.html). Zacznij od tablicy, wybierz „Sygnaturę cechu” i sprawdź oba etapy. Do lokalnego adresu HTML dopisz `?qa`, aby uruchomić kontrolę demonstratora.

| Obszar | Dokumentacja | Podgląd offline | Powiązane zgłoszenie |
|---|---|---|---|
| Oferty i wycena | [Generator zleceń](Lockpick-Lords-generator-zlecen.md) | [Tablica](Lockpick-Lords-generator-zlecen.html) | [LL-041](https://github.com/shivetay/ll/issues/41) |
| Układ stref i wiedza gracza | [Generator map](Lockpick-Lords-generator-map.md) | [Atlas lokacji](Lockpick-Lords-atlas-lokacji.html) | [LL-054](https://github.com/shivetay/ll/issues/54) |
| Moduły, warianty i połączenia | [Katalog 48 prefabów](Lockpick-Lords-prefaby.md) | [Atlas prefabów](Lockpick-Lords-prefaby.html) | [LL-055](https://github.com/shivetay/ll/issues/55) |
| Obraz i dźwięk | [Księga oprawy](Lockpick-Lords-oprawa.md) · [Reżyseria 55 widoków](Lockpick-Lords-rezyseria.md) | [Katalog offline](Lockpick-Lords-oprawa.html) · [Odsłuch WAV](Lockpick-Lords-oprawa.wav) | [LL-014](https://github.com/shivetay/ll/issues/14) · [LL-026](https://github.com/shivetay/ll/issues/26) |

Pobierz plik HTML i otwórz go w przeglądarce. Każdy podgląd działa samodzielnie. Ziarna mają znaczenie tylko w obrębie danego demonstratora.

## Priorytet 5 • interfejs i obsługa gry 44–55

[Projekt i 12 podglądów](Lockpick-Lords-interfejs.md) · [Makieta PL/EN](Lockpick-Lords-interfejs.html) · [LL-015](https://github.com/shivetay/ll/issues/15)

Otwórz menu, utwórz profil i rozegraj skrócone szkolenie. W zarządzaniu zapisami możesz zasymulować błąd, sprawdzić kopię i wrócić do poprzedniego kroku. Test dotyczy danych makiety.

## Jak sprawdzić przykłady

**Mechaniki systemowe solo**

[Reguły 01–22 i scenariusze odbioru](Lockpick-Lords-systemy.md) · [Model kontrolny](Lockpick-Lords-systemy.py) · [LL-068](https://github.com/shivetay/ll/issues/68)

Pierwsze dziesięć sekcji opisuje podstawy gry, pozostałe dwanaście rozwija propozycje do kalibracji. Uruchom `python3 docs/solo/Lockpick-Lords-systemy.py` z katalogu repozytorium, aby odtworzyć porównanie tempa awansu i sprawdzić przykłady liczbowe.

1. Na tablicy wybierz „Po samouczku”. Dla ziarna 41 i generacji 0 porównaj cztery oferty z tabelą w opisie generatora.
2. W atlasie lokacji wybierz tawernę, K1, przedmiot i ziarno 41. Widok projektanta pokazuje dziewięć stref, klienta trzy, a po zwiadzie siedem.
3. W atlasie prefabów wybierz gospodę. Kliknij D04b, sprawdź połączenie dwóch ścieżek z wnętrzem, a następnie zmień obrót. Obrót dotyczy podglądu pojedynczego modułu.
4. Przycisk „Pobierz katalog JSON” eksportuje [dane prefabów](Lockpick-Lords-prefaby.json). Po zmianie danych w atlasie zaktualizuj również plik JSON i odpowiadające mu karty w dokumentacji.

Schematy przedstawiają projekt mechanik i geometrii. Produkcyjne sceny, grafiki oraz sprawdzenie wykonalności planów w Godocie pozostają w zakresie powiązanych zgłoszeń.

## Priorytet 3 • widoki 19–27

[Kontakty i życie Ravengradu](Lockpick-Lords-kontakty.md) · [Makieta offline](Lockpick-Lords-kontakty.html) · [LL-036](https://github.com/shivetay/ll/issues/36)

W księdze wybierz Borysa. Wręcz mu zdobiony kufel, przyjmij „Długi ojca” i porównaj zakończenia. Po rozwiązaniu sprawy sprawdź obietnice, festyn i pocztę. Dokument zawiera dziewięć podglądów oraz przejście kontrolne.

## Od rozpoznania do przygotowań w kryjówce

Po samouczku wybór następnego działania należy do gracza. Poniższe projekty opisują tę samą grę solo. Makiety mają osobne przykładowe stany i nie wymieniają między sobą danych. W GitHubie plik HTML wyświetla kod. Aby uruchomić makietę offline, pobierz plik i otwórz go w przeglądarce.

| System | Dokument | Makieta | Podgląd i dane | GitHub |
|---|---|---|---|---|
| Progresja postaci | [Opis](Lockpick-Lords-progresja-solo.md) | [HTML](Lockpick-Lords-progresja-solo.html) | — | [LL-033](https://github.com/shivetay/ll/issues/33) |
| Czas świata i zmęczenie | [Opis](Lockpick-Lords-czas-solo.md) | — | — | [LL-007](https://github.com/shivetay/ll/issues/7) |
| Reputacja | [Opis](Lockpick-Lords-reputacja-solo.md) | [HTML](Lockpick-Lords-reputacja-solo.html) | — | [LL-040](https://github.com/shivetay/ll/issues/40) |
| Kalkulator gospodarki | — | [HTML](Lockpick-Lords-ekonomia-solo.html) | — | [LL-035](https://github.com/shivetay/ll/issues/35) |
| Obiekty interaktywne | [Opis](Lockpick-Lords-obiekty.md) | [HTML](Lockpick-Lords-obiekty.html) | [JSON](Lockpick-Lords-obiekty.json) | [LL-055](https://github.com/shivetay/ll/issues/55) |
| NPC i harmonogramy | [Opis](Lockpick-Lords-NPC.md) | [HTML](Lockpick-Lords-NPC.html) | [JSON](Lockpick-Lords-NPC.json) | [LL-009](https://github.com/shivetay/ll/issues/9) |
| Rozpoznanie | [Opis](Lockpick-Lords-rozpoznanie.md) | [HTML](Lockpick-Lords-rozpoznanie.html) | — | [LL-016](https://github.com/shivetay/ll/issues/16) |
| Planowanie skoku | [Opis](Lockpick-Lords-planer.md) | [HTML](Lockpick-Lords-planer.html) | — | [LL-011](https://github.com/shivetay/ll/issues/11) |
| Karty akcji | [Opis](Lockpick-Lords-karty-akcji.md) | [HTML](Lockpick-Lords-karty-akcji.html) | [JSON](Lockpick-Lords-karty-akcji.json) | [LL-017](https://github.com/shivetay/ll/issues/17) |
| Symulacja skoku | [Opis](Lockpick-Lords-symulacja-skoku.md) | [HTML](Lockpick-Lords-symulacja-skoku.html) | — | [LL-020](https://github.com/shivetay/ll/issues/20) |
| Raport i powtórka | [Opis](Lockpick-Lords-raport-i-powtorka.md) | [HTML](Lockpick-Lords-powtorka.html) | [Obraz](Lockpick-Lords-powtorka.png) | [LL-025](https://github.com/shivetay/ll/issues/25) |
| Echa skoku | [Opis](Lockpick-Lords-echa-skoku.md) | [HTML](Lockpick-Lords-echa-skoku.html) | [Obraz](Lockpick-Lords-echa-skoku.png) | [LL-036](https://github.com/shivetay/ll/issues/36) |
| Powrót do kryjówki | [Opis](Lockpick-Lords-powrot.md) | [HTML](Lockpick-Lords-powrot.html) | [Obraz](Lockpick-Lords-powrot.png) | [LL-034](https://github.com/shivetay/ll/issues/34) |
| Magazyn i wyposażenie | [Opis](Lockpick-Lords-magazyn.md) | [HTML](Lockpick-Lords-magazyn.html) | [Obraz](Lockpick-Lords-magazyn.png) | [LL-035](https://github.com/shivetay/ll/issues/35) |
| Paser i czarny rynek | [Opis](Lockpick-Lords-czarny-rynek.md) | [HTML](Lockpick-Lords-czarny-rynek.html) | [Obraz](Lockpick-Lords-czarny-rynek.png) | [LL-036](https://github.com/shivetay/ll/issues/36#issuecomment-7711947641) |
| Warsztat | [Opis](Lockpick-Lords-warsztat.md) | [HTML](Lockpick-Lords-warsztat.html) | [Obraz](Lockpick-Lords-warsztat.png) | [LL-035](https://github.com/shivetay/ll/issues/35#issuecomment-7712302192) |
| Laboratorium | [Opis](Lockpick-Lords-laboratorium.md) | [HTML](Lockpick-Lords-laboratorium.html) | [Obraz](Lockpick-Lords-laboratorium.png) | [LL-035](https://github.com/shivetay/ll/issues/35#issuecomment-7712878414) |
| Ogród zielarski | [Opis](Lockpick-Lords-ogrod.md) | [HTML](Lockpick-Lords-ogrod.html) | [Obraz](Lockpick-Lords-ogrod.png) | [LL-034](https://github.com/shivetay/ll/issues/34#issuecomment-7713268321) |
| Biblioteka | [Opis](Lockpick-Lords-biblioteka.md) | [HTML](Lockpick-Lords-biblioteka.html) | [Obraz](Lockpick-Lords-biblioteka.png) | [LL-037](https://github.com/shivetay/ll/issues/37#issuecomment-7713530069) |
| Sala treningowa | [Opis](Lockpick-Lords-trening.md) | [HTML](Lockpick-Lords-trening.html) | [Obraz](Lockpick-Lords-trening.png) | [LL-034](https://github.com/shivetay/ll/issues/34#issuecomment-7713811247) |
| Garderoba | [Opis](Lockpick-Lords-garderoba.md) | [HTML](Lockpick-Lords-garderoba.html) | [Obraz](Lockpick-Lords-garderoba.png) | [LL-034](https://github.com/shivetay/ll/issues/34#issuecomment-7714145530) |
| Pracownia mechanika | [Opis](Lockpick-Lords-mechanik.md) | [HTML](Lockpick-Lords-mechanik.html) | [Obraz](Lockpick-Lords-mechanik.png) | [LL-034](https://github.com/shivetay/ll/issues/34#issuecomment-7714391177) |

## Miasto i kryjówka

[Projekt dziesięciu ekranów z tabelami i scenariuszem kontroli](Lockpick-Lords-miasto-kryjowka.md). Otwórz [wspólną makietę offline](Lockpick-Lords-miasto-kryjowka.html) po pobraniu katalogu. Zmiany w tych dziesięciu widokach są widoczne w obrębie jednej sesji. Odświeżenie resetuje profil. Starsze makiety otwierają się niezależnie.

| Widok | Makieta | Podgląd | Powiązanie |
|---|---|---|---|
| 1. Skarbiec | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#skarbiec) | [PNG](Lockpick-Lords-skarbiec.png) | [LL-035](https://github.com/shivetay/ll/issues/35) |
| 2. Gabinet informatora | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#informator) | [PNG](Lockpick-Lords-informator.png) | [LL-034](https://github.com/shivetay/ll/issues/34) |
| 3. Sypialnia | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#sen) | [PNG](Lockpick-Lords-sen.png) | [LL-034](https://github.com/shivetay/ll/issues/34) |
| 4. Kryjówka | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#kryjowka) | [PNG](Lockpick-Lords-kryjowka.png) | [LL-034](https://github.com/shivetay/ll/issues/34) |
| 5. Mapa miasta | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#miasto) | [PNG](Lockpick-Lords-miasto.png) | [LL-036](https://github.com/shivetay/ll/issues/36) |
| 6. Kupcy i sklepy | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#kupcy) | [PNG](Lockpick-Lords-kupcy.png) | [LL-035](https://github.com/shivetay/ll/issues/35) |
| 7. Tawerna | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#tawerna) | [PNG](Lockpick-Lords-tawerna.png) | [LL-036](https://github.com/shivetay/ll/issues/36) |
| 8. Gildia złodziei | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#gildia) | [PNG](Lockpick-Lords-gildia.png) | [LL-033](https://github.com/shivetay/ll/issues/33) |
| 9. Sala Legend | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#legendy) | [PNG](Lockpick-Lords-legendy.png) | [LL-033](https://github.com/shivetay/ll/issues/33) |
| 10. Kronika kariery | [Otwórz](Lockpick-Lords-miasto-kryjowka.html#kronika) | [PNG](Lockpick-Lords-kronika.png) | [LL-025](https://github.com/shivetay/ll/issues/25) |

## Przykład kontroli sali treningowej

1. Otwórz makietę sali i wybierz Ukrywanie. Postać ma poziom 16, badanie Kroniki mistrzów i zaufanie Szarego Kruka 100. Sprawdź czas 6 min 24 s, premię +6 pp i 88 XP.
2. Rozpocznij trening i użyj przycisku „Zakończ odliczanie” poniżej widoku. W zakładce Forma sprawdź zmianę przykładowego testu z 67% na 73%.
3. Wybierz inną ścieżkę. Do zamknięcia kontraktu następna sesja daje 0 XP. Sam świt odświeża limit trzech sesji, ale nie odnawia wypłaty.
4. W Rozbudowie zamów Akademię. Rozlicz trzy kontrakty przyciskiem testowym. W sali V sprawdź dwa różne miejsca na formę.

Warunki odbioru opisane w dokumentach dotyczą przyszłej implementacji. Makiety używają uproszczeń wymienionych w opisach.

## Księga postaci • priorytet 2

[Widoki 11–18, wszystkie zdolności i synergie](Lockpick-Lords-postac.md) · [Makieta offline](Lockpick-Lords-postac.html). Przejdź z karty do drzewka, wybierz stopień, sprawdź saldo i porównaj skutki przebudowy. Dopisek `?qa` w lokalnym adresie uruchamia testy demonstratora.

## Priorytet 4 • budynki Ravengradu 28–43

[Projekt i 16 podglądów](Lockpick-Lords-budynki.md) · [Makieta offline](Lockpick-Lords-budynki.html) · [LL-036](https://github.com/shivetay/ll/issues/36)

Po resecie przejdź z łaźni do teatru i na dwór. Druga droga prowadzi przez bibliotekę, Kruczą Giełdę i Aleję Mistrzów do Sanktuarium. Profile testowe „Start” i „Legenda” pozwalają porównać blokady.
