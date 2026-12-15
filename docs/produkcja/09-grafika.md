# 09. Produkcja grafiki

[Plan produkcji](README.md) · [GDD 3.0](../start/01-gdd.md)

LL-014, 028, 033, 034, 036, 055, 057. [Rejestr grafiki](grafika.csv) zawiera 382 pozycje do przygotowania lub sprawdzenia. Wiersze typu view oznaczają kompozycje, prefab składanie istniejących warstw, motion zestawy klatek. Nie sumować różnych jednostek jako liczby plików. Kolumna stage wskazuje pierwszą planowaną partię produkcji, niezależną od terminu wdrożenia całej funkcji.

## Partie

| Grupa | Zakres | Kryterium gotowości |
|---|---|---|
| M0 roboczy | Siatka 7 × 3, 9 punktów, dwa znaczniki NPC, mgła, pięć poleceń | Czytelny prototyp z prostych figur. Symbole akcji MVP przychodzą w M1. |
| M1 interfejs | A01–A14 i U01–U24, dwa kroje, 05/06/07/09 | Rozłączne stany konturu i opis blokady. Cyfry stałej szerokości, ąęłńóśźż i wersaliki. |
| M1 miejsce i bohater | F12 zamek, 12 klipów głównej postaci po 4 kierunki | Stopy pozostają na tej samej komórce podczas obrotu. Plan i raport nakładają się. |
| M2 otoczenie | Pozostałe 11 rodzin, 48 prefabów, 72 obiekty, 36 archetypów i 8 masek | Zweryfikowane punkty podparcia, złącza, dozwolone obroty i stan poznania |
| M2 miasto | 13 wnętrz, pozostałe kompozycje ekranów i A15–A40 | Stały dostęp do stanowiska i trasy po zmianie warstw |
| M3 portrety | 60 osób × 6 emocji | Jedna twarz na osobę we wszystkich miejscach. Zestaw anonimowy bez herbu dla niepoznanych. |

## Zasady rysunku i montażu

Moduł 16 px. Na rodzinę rezerwuj 32 komórki podstawowe. Indeksy 0–3 to podłoże i zużycie, 4–19 maska ścian z bitami N=1, E=2, S=4, W=8, 20–23 narożniki, 24 próg, 25–26 drzwi, 27 cień, 28–29 schody, 30 obrys, 31 wypełnienie niewiedzy. Większy obiekt składaj na osobnej warstwie. Osobno zapisuj zajęte pola, punkt interakcji i dekorację. Obrót grafiki bez zgodnego portu odrzucaj w edytorze.

Arkusz ikon ma 8 × 8 komórek 32 px w kolejności A potem U, stan aktywny nakłada kontrolka. Aktor zajmuje 32 × 48 z kotwicą (16,47). Źródła ruchu rysuj dla przodu, tyłu, lewego i prawego profilu. Odbicie ręczne uwzględnia sakwę i naszywki. Portrety po 20 osób na arkusz 480 × 1840. Kolumny 80 × 92 w kolejności spokój, życzliwość, podejrzenie, gniew, zmęczenie, zaskoczenie. FACE jest ID produkcyjnym. Powiązanie z NPC wymaga jawnego pola portrait. Nie kojarz po imieniu ani kolejności archetypów.

Wnętrza mają trzy zestawy wizualne: prowizoryczne wyposażenie, naprawione stanowisko, wyspecjalizowaną pracownię. Poziomy mechaniczne wskazują odpowiedni zestaw przez definicję budynku. Zachowuj brud w fugach i zarysowania przy uchwytach. Deszcz tylko za oknem. Kontur i numer kroku ponad pogodą. Tło statyczne w trybie oszczędnym.

## Przekazanie

Każdy wpis planned przechodzi przez szkic, przegląd sylwetki, kolor, eksport, import i odbiór urządzenia. Przy eksporcie dołączyć ID, autora, źródło, licencję, rewizję, rozmiar, kotwicę, wariant i sumę SHA-256. Nazwa pliku z ID i wariantu, np. hero_walk_e_03.png. W game/assets stosować LFS. PNG bez strat, nearest, bez rozmywania. Test szwów po przesunięciu kamery o 1 px, maksymalny atlas 2048 × 2048. Oceniać na jasnym i ciemnym tle. Materiały referencyjne #89 wymagają odrębnego odbioru. Pełne warianty sprzętu i dekoracji dopisywać po zatwierdzeniu definicji przedmiotów.
