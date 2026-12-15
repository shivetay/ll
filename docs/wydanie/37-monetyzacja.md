# 37. Monetyzacja solo

[Plan wydania](README.md) · LL-003, LL-004, LL-043, LL-058, LL-060, LL-061, LL-064, LL-070, LL-071, LL-078

## Wersja 1.0

Zgodnie z [ADR 0002](../adr/0002-zakres-solo.md) gra jest bezpłatna. W 1.0 przychód dają wyłącznie reklamy z nagrodą. Nie ma płatnego pobrania ani zakupów w aplikacji. Prototyp M0 pozostaje bez SDK.

| Miejsce | Korzyść widoczna przed uruchomieniem | Kiedy pokazać |
|---|---|---|
| Tawerna | Jedna nowa, niepotwierdzona plotka | Dostępna jest wskazówka do poznania |
| Kowal | Naprawa wybranego przedmiotu, z podglądem zmiany trwałości | Sprzęt jest uszkodzony |
| Paser | Dokładna premia w złocie za sprzedaż wskazanego łupu | Łup można sprzedać i premia jest dodatnia |

Każdy rodzaj nagrody można odebrać raz dziennie. Maksymalnie trzy odbiory, także od poziomu 7. Brak przenoszenia niewykorzystanego limitu między rodzajami. Do kalibracji w LL-068 przyjmujemy naprawę do 25 pkt i premię pasera równą 20% sprzedaży z limitem 16% podstawy zlecenia, w dół do całego złota. To parametry próbne. Przed LL-061 ustal granicę dnia i zachowanie przy zmianie zegara.

## Odbiór LL-061

1. Reklamę uruchamia wyłącznie świadome wybranie oferty z opisaną nagrodą. Bez automatycznych filmów, banerów, ponagleń i reklam przy zmianie ekranu.
2. Przy odmowie, braku sieci, niedostępności filmu lub przerwaniu bez nagrody zachowaj limit i środki. Pozostaw zwykłe działania, w tym własny zwiad i sprzedaż bez premii.
3. Zapisz przyznanie korzyści i wykorzystanie limitu razem. Powtórzenie sygnału, restart i ponowne otwarcie widoku nie mogą powielić korzyści. Sprawdź trzy różne odbiory w jednym dniu, odmowę czwartego, odnowienie kolejnego dnia i przejście z L6 na L7.
4. Przed betą zweryfikuj prywatność i zachowanie SDK w LL-058, 061 i 064. LL-071 opisuje faktyczne działanie wydawanego pakietu.

## Zasady uczciwej rozgrywki

Nie sprzedawaj pewnego wyniku, cudzej wiedzy, PU, dodatkowego rzutu, awansu, skracania odliczania ani usunięcia konsekwencji już rozliczonego skoku. Nie umieszczaj oferty po porażce, przy pustej sakiewce ani w szkoleniu. Pomoc z [22](../mechaniki/22-powrot.md), kopie zapasowe, napisy i dostępność pozostają niezależne od zakupu. Płatny wygląd nie zmienia parametrów przebrania, maski logicznej, reakcji NPC ani śladu. Porównaj dwa wykonania z tym samym seedem.

## Po premierze

Mikropłatności za wygląd i przedmioty wymagają oddzielnej decyzji o katalogu, cenach i wpływie na balans. Przed uruchomieniem wróć do LL-043, 060 i 075, sprawdź odtwarzanie praw i zwroty, ponownie oceń prywatność oraz deklaracje sklepu. Nie uzależniaj gry offline od dostępności sklepu.
