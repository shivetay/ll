# 01. Lockpick Lords • GDD 3.0 dla solo

Dokument porządkuje projekt na 15 grudnia 2026. **Ustalone** oznacza kierunek wybrany przez właściciela. **Projekt** oznacza rekomendację do przeglądu w LL-003. **Stan kodu** wymaga weryfikacji w repozytorium i testach. Wersja GDD nie zmienia wersji programu ani formatu zapisu.

| Kolejność | Dokument | Wynik pracy |
|---|---|---|
| 01 | Ten dokument i [ADR 0001](../adr/0001-solo.md) | Granice solo i rejestr decyzji |
| 02 | [Architektura](02-architektura.md) | Właściciel stanu, przepływ komend, błędy |
| 03 | [Dane](03-dane.md) | Typy, powiązania, walidacja i próbka |
| 04 | [Zapis](04-zapis.md) | Transakcje, migracja i odzyskanie |
| 05 | [Nawigacja](05-nawigacja.md) | Wejścia, powroty i przerwania |
| 06 | [Prototyp](06-prototyp.md) | Jedno miejsce, plany odniesienia, próba na telefonie |

Dalsze prace opisuje [plan produkcji 07–20](../produkcja/README.md) z rejestrami grafiki, audio i tekstów oraz kontrolą modelu balansu.

## Obietnica dla gracza

Gracz zarabia na trafnym planowaniu w brudnym, średniowiecznym Ravengradzie. Zbiera niepełne informacje, wybiera moment i kolejność czynności, ogląda konsekwencje i potrafi wskazać jedną zmianę, którą warto sprawdzić. O wyniku decydują przygotowania. Po starcie gracz nie musi reagować w czasie rzeczywistym.

**Ustalone.** Android poziomo, solo offline. Jedno zadanie szkoleniowe „Tajemnica zamkniętej skrzyni” w piwnicy Borysa. Po powrocie do kryjówki swobodny wybór bez aktów, wymuszonej drugiej misji, PvP i sezonów rankingowych. Dziewięć ścieżek. Ton obrazu wyznaczają sadza, łupek, stare drewno i małe źródła ciepłego światła. Informacja użytkowa pozostaje czytelna także bez barwy i dźwięku.

## Pętla i reguły wspólne

1. Utwórz bohatera. Szkolenie uczy czekania, próby, odczytania wyniku i poprawy. Przerwanie zachowuje krok. Koniec szkolenia zapisuje odblokowanie kryjówki raz, w D1 o 21.00, przy zmęczeniu 0. Późniejsze lekcje są dobrowolne.
2. Przy stole porównaj termin, zapłatę, znane koszty i niepewność ofert. Jedna aktywna umowa główna. Sprawa NPC zajmuje to miejsce dopiero gdy sama wymaga kontraktu. Po przyjęciu zachowaj warunki i wersję oferty.
3. Zdecyduj, czy warto poświęcić zasoby na informację. W notesie osobno źródło, pewność i aktualność. Przed zakupem pokaż cenę i upływ czasu. Wygasła wskazówka zachowuje historię. Próba nie odkrywa prawdy.
4. Dobierz torbę i sakiewkę, wskaż wejście, moment, punkty i wyjście. Trasa łączy punkty automatycznie. Odróżnij błąd konstrukcji od zaakceptowanego ryzyka. Przygotowanie można przerwać bez wykonania.
5. Zatwierdź jedną wizytę. Utrwal wynik przed neutralnym odliczaniem. Raport pokazuje skutek, jawną przyczynę, koszt i możliwą poprawę. Odtwarzanie oraz edycja kopii nie wypłacają nagrody.
6. Przy otwartym etapie wróć do tej samej umowy z zachowanymi zmianami miejsca. Przy zamknięciu zwróć rezerwacje i przyznaj prawa do odbioru. Łup przenoś po identyfikatorze egzemplarza. Po porażce pozostaw dostęp do pomocy i osiągalnego zlecenia bez wymaganego zakupu.
7. W kryjówce wybierz odpoczynek, naprawę, sprzedaż, rozwój albo kolejne zlecenie. Miasto pamięta skutki poprzez relacje, rozgłos i dostępność ofert. Każda zmiana progu ma widoczne źródło i warunek odzyskania dostępu.

## Zakres rekomendowany do odbioru

| Etap | Zawartość | Dowód przejścia |
|---|---|---|
| M0 | Stały profil, zamek testowy, pięć czynności, próba i wynik | LL-013, samodzielna poprawa planu na telefonie |
| M1 | Jeden kompletny zamek, 14 czynności, rozpoznanie, torba, B, odruchy, licznik, raport, powtórka i zapis | LL-027, offline od rozpoznania do poprawy po porażce |
| M2 i M2b | Walidator, solver, profil, gospodarka, miasto, kryjówka, generatory, bank seedów | Każdy oferowany kontrakt ma osiągalne rozwiązanie i drogę wyjścia, awaria generatora korzysta ze sprawdzonej oferty |
| M3 i zakres solo 1.0 | Szkolenie, niezależne oferty, PL/EN, dostępność, lokalne profile, rozwój i powroty | LL-053–055, 057, 065–068. Test od nowego profilu po odbiór i ponowne uruchomienie w trybie samolotowym |
| Rozszerzenia | Pełne 40 kart, warianty usług, próby mistrzowskie, Sala Legend, opcjonalne wyzwanie finałowe, systemy 11–22 z #88 | Osobny odbiór zakresu i balansu. Żadna próba nie uruchamia kampanii |

Dziewięć ścieżek po sześć rang obejmuje ukrywanie, przebiegłość, siłę, mechanizmy i pułapki, alchemię, inteligencję, charyzmę, ślusarstwo i zręczność. Awans daje zasoby rozwoju. Rangi otwierają warianty działań i synergie. Zmiana wyposażenia przelicza wynik pochodny. Sprawdzać możliwość ukończenia ofert startowych bez wyspecjalizowanego zestawu.

Złoto pochodzi z rozliczeń i handlu. Wydatki obejmują informacje, usługi, materiały, regenerację i rozwój. Oddzielać wartość znalezionego przedmiotu od realnego wpływu ze sprzedaży. Dla każdej serii prób rejestrować saldo przed i po, koszty obowiązkowe, czas, XP, rozgłos i dostępne następne oferty. Ceny i tempo stroić w LL-068. LL-054 zakłada 10–12 lokalizacji i około 30 niezależnych umów z dwoma podejściami na lokalizację. LL-055 wymaga co najmniej 40 prefabów. Zweryfikować koszt produkcji po pierwszym zamku. 55 ekranów i 48 prefabów opisuje katalog projektowy, bez automatycznego zobowiązania do wydania wszystkich naraz.

## Rejestr starej specyfikacji 2.4

| Decyzja | Rozstrzygnięcie dla solo |
|---|---|
| D1 | Ustalono kryjówkę solo. Powiązanie z obroną odłożone. |
| D2 | Projekt zakłada dostęp do gildii przez miasto, pocztę i tawernę. |
| D3 | Projekt treningu daje „W formie” i limitowane XP. Wymóg wprawy do awansu pozostaje otwarty. |
| D4 | Projekt przewiduje zużycie i naprawę narzędzi wielorazowych, zużycie porcji jednorazowych. |
| D5–D6 | Projekt M1 przewiduje 30–180 s bez płatnego pomijania. Darmowe skracanie pozostaje do oceny po testach. |
| D7–D8 | Opcjonalna powtórka, planer punktowy według wariantu 4. W M0 wystarczy lista zdarzeń. Swobodne rysowanie trasy poza M0. |
| D9 | 40 × ranga² traktować jako starszą hipotezę. Przed LL-033 porównać z progami i cennikiem #84. Nie pobierać dwóch opłat za ten sam awans. |
| D10 | Nazwę dyskretnej usługi zweryfikować w LL-037 i LL-064 przed publikacją. |
| D11 | Poza solo. |
| P1, P2, P4, P8 z §3.10 | Brak hybrydy, poziomu otwarcia PvP, obowiązkowego tempa aktów i PvP na premierę solo. |
| P3, P5, P6 | Sezony, ochrona ligowa i wojny odłożone. Lokalne wydarzenia miejskie pozostają niezależne. |
| P7 | Model przychodów otwarty. M0 bez SDK, zakupów i reklam. Przed M4 ocenić wpływ na dostęp offline i prywatność. |

## Zależności i źródła

[Backlog](../../BACKLOG.md) prowadzi zadania. LL-002 i LL-005 wymagają dowodów mimo istniejącego APK. LL-006 poprzedza 007, 008 i 015. LL-004 dotyczy publikacji. LL-043–051, 056, 062, 063 i 069 poza ścieżką solo. Lokalna część 052 zależy od 024. Integracje warunkowe wymagają ponownego przeglądu przed betą. Przed LL-065 przejrzeć pozycje P1 spoza grafu obowiązkowego, zwłaszcza LL-020, 026, 037, 039 i lokalne 052. Odłożenie wymaga decyzji zakresowej. LL-003 pozostaje otwarte do decyzji właściciela o wydaniu, progach i monetyzacji.

W razie konfliktu kierunek właściciela i przyjęte ADR mają pierwszeństwo. Projekty liczb wymagają kalibracji. Przykład makiety nie definiuje wartości domyślnej. Starsza specyfikacja 2.4 jest lokalna. Poniższe odnośniki przypinają konkretne projekty niezależnie od kolejności scalania.

- [#82 • Miasto i kryjówka](https://github.com/shivetay/ll/blob/b3b8db53df0c9ea5676a3c9e0be470187a2188ed/docs/solo/Lockpick-Lords-miasto-kryjowka.md)
- [#83 • Umowy 01–10](https://github.com/shivetay/ll/blob/c36a1856ab0342cb64205bffe53b88b6489898e6/docs/solo/Lockpick-Lords-kontrakt.md)
- [#84 • Postać 11–18](https://github.com/shivetay/ll/blob/75e33b4036ea28f4540506942a050d7e073700cc/docs/solo/Lockpick-Lords-postac.md)
- [#85 • Kontakty 19–27](https://github.com/shivetay/ll/blob/17ae0c9b1ca96e7ed5c9db6e4bdb6a31c72012ea/docs/solo/Lockpick-Lords-kontakty.md)
- [#86 • Budynki 28–43](https://github.com/shivetay/ll/blob/6e10f7c20770686033272e9b0f5c9089cd665754/docs/solo/Lockpick-Lords-budynki.md)
- [#87 • Obsługa 44–55](https://github.com/shivetay/ll/blob/1dfeeda1f0a625afde37ebb4b086c284f80e1aaa/docs/solo/Lockpick-Lords-interfejs.md)
- [#88 • Mechaniki 01–22](https://github.com/shivetay/ll/blob/4dcf55182d524444e0ac60ded2417f0f9760e1a3/docs/solo/Lockpick-Lords-systemy.md)
- [#89 • Oprawa](https://github.com/shivetay/ll/blob/3751e79705e214721d827be279b47c3860f53803/docs/solo/Lockpick-Lords-oprawa.md)

Bieżące zasady szczegółowe zawierają [katalog solo](../solo/README.md), [planer](../solo/Lockpick-Lords-planer.md), [czas](../solo/Lockpick-Lords-czas-solo.md) i [symulacja](../solo/Lockpick-Lords-symulacja-skoku.md).
