# 22. Odzyskanie płynności i powrót po porażce

[Indeks](README.md) · [Bilans](../produkcja/12-gospodarka.md) · [Rangi i kary](../solo/Lockpick-Lords-reputacja-solo.md) · LL-023, 025, 034, 035, 038, 040, 041, 042, 052, 054, 068

**Gwarancja.** Po szkoleniu gracz może ponownie podjąć osiągalne zlecenie przy zerze złota, zerowej reputacji i braku sprawnego sprzętu. Dostęp do tej drogi jest niezależny od liczby przegranych. Pomoc po serii porażek daje lepszą podpowiedź i bezpieczniejszą okazję. Nie wypłaca pieniędzy za samą porażkę.

## Co zmienia serię

Przechowuj licznik kolejnych końcowych porażek, numer przyjętej losowej umowy, ochronę zamrożoną na umowie, zbiór rozliczonych zamknięć, stan oferty pomocowej i identyfikator wypożyczenia. Źródłem zdarzenia jest zamknięcie umowy. Ekrany 09, 10 i 25 odczytują stan.

| Zdarzenie | Seria | Inne skutki |
|---|---|---|
| Cel główny zakończony sukcesem, także bez dodatku | 0 | Usuń nieprzyjętą pomoc, zwróć zestaw i przywróć zwykłą rotację. |
| Porażka wizyty przy dostępnym kolejnym podejściu | Bez zmiany | Rozlicz koszty wizyty, pokaż stan etapu i warunki ponowienia. |
| Końcowa porażka lub wygaśnięcie po rozegraniu | +1 raz | Połącz przyczyny z tej samej wizyty. Jedna kara za ten sam skutek. |
| Porzucenie lub wygaśnięcie bez gry | Bez zmiany | Obowiązują warunki umowy. Bez postępu budowy i bez przywracania ochrony startowej. |
| Szkolenie, próba, wznowienie, raport, ćwiczenie kopii | Bez zmiany | Nie zużywaj slotu ochrony i nie obracaj ofert. |
| Technicznie wadliwa umowa | Bez zmiany | Procedura z [25](25-spojnosc.md). Nie wpisuj winy gracza. |

Pierwsze trzy przyjęte losowe umowy mają ochronę przez wszystkie wizyty. Mnożnik 0,5 dla strat R, dodatniego H i grzywny przed zaokrągleniem. Ryzyko konfiskaty 15%. Wyłącz ostatni wytrych, rzeczy klienta, podstawowe trwałe wyposażenie i wypożyczony zestaw. Grzywna nie tworzy długu ani ujemnego salda. Przy schwytaniu i końcu terminu w tym samym rozliczeniu policz skutek raz.

## Pomoc stopniowana według #88

| Licznik | Widok i dostępne działanie |
|---|---|
| 0 | Tablica ma drogę bez obowiązkowych zakupów. Wskaż koszt wejścia i pochodzenie potrzebnej rzeczy. |
| 1 | Raport podaje maksymalnie trzy jawne przyczyny. Dotknięcie przenosi do odpowiedniego miejsca powtórki. |
| 2 | Dodaj jedną konkretną korektę na podstawie znanej przyczyny. Przykład z M0 prowadzi do stołu po pieczęć. |
| 3 | Przypnij „Burzową noc” na K = min(limit, max(1,L−3)). Bez pilności, opłaty wejścia i kary za wycofanie. Modyfikator złota −10%. |
| 4 | Wybór zestawu szkoleniowego przy przygotowaniu tej wizyty. Zajęte sloty pokazuj przed zatwierdzeniem. |
| 5 lub więcej | Borys daje bezpłatną wskazówkę. Ponowne otwarcie odczytuje ten sam fakt bez drugiej nagrody. |

## Proponowana procedura odzyskania

1. Po odsłonięciu wyniku pokaż w 09 „Popraw plan”, „Odpocznij” albo „Zobacz bezpłatne zlecenie” zależnie od stanu. Brak aktywnej umowy prowadzi przez powrót do H i 02. Nigdy nie przyjmuj umowy automatycznie.
2. Dla otwartego etapu policz stan po najtańszej legalnej korekcie. Jeśli odpoczynek przekracza termin, pokaż dokładny skutek przed zgodą. Daj wrócić do planera lub jawnego porzucenia. Nie przydzielaj drugiej umowy równocześnie.
3. Przy F100 pokaż darmowy pełny odpoczynek w kryjówce, 720 minut do F0. Przetwórz każdą przekroczoną granicę świata. Po odpoczynku sprawdź od nowa dostępność źródła, K, termin i koszt. Przy pełnej torbie oferuj darmowe odłożenie. Przy pełnym magazynie wybierz umowę bez wymogu fizycznego łupu.
4. Przy niskiej płynności licz wolne środki po rezerwacjach. Sprawdź dojazd, usługi, koszt wiedzy, narzędzia i obowiązkową kaucję. Oferta za 0 z wymaganą płatną informacją nie spełnia gwarancji. Przy uszkodzonej tablicy użyj rezerwy [24](24-roznorodnosc.md).
5. Zestaw oznacz jako pożyczkę visit_id. Zablokuj sprzedaż, demontaż, prezent, ulepszenie i użycie w innej umowie. Przy restarcie odtwórz tę samą instancję. Po zakończeniu lub wycofaniu zamknij wypożyczenie w tej samej rewizji. Nie usuwaj własnego sprzętu gracza o tej samej definicji.
6. Przy zamkniętej tawernie udostępnij wcześniej przyznaną pomoc Borysa przez list, z tym samym evidence_id. Nie ujawniaj nowych danych przez samo otwarcie listy kontaktów. Kolejna porażka utrzymuje najwyższy poziom wsparcia.

## Odbiór skrajnego przypadku

L10, limit K5, H100, F100, brak złota i pięć porażek. Po odpoczynku pierwsza karta pomocowa i druga zwykła mają K5 oraz różne cele. Cała tablica ma trzy karty. Zwykła umowa za dwie sakiewki bez premii daje 99 złota, 90 XP, 20 R. Pomocowa przy tej samej podstawie daje 89 złota po jednokrotnym zaokrągleniu 165 × 0,6 × 0,9. Nie stosuj −10% do drugiej karty. Odbiór przez pocztę i raport pozostawia jedno przysporzenie.

Powtórz z pełnymi schowkami, przy utracie rangi, anulowaniu odpoczynku, zablokowanym narzędziu, niedostępnym Borysie i przerwaniu zapisu. Kryterium LL-068 to istnienie osiągalnego następnego kroku. Mierz liczbę wizyt do pierwszego sukcesu, wypłacalność po kosztach oraz liczbę sytuacji bez legalnej drogi powrotu. Ostatnia wartość musi wynosić zero.
