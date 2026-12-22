# ADR 0025 · Umowa Heleny i sprawa Hugona

## Kontekst

Pierwsza część [LL-038](https://github.com/shivetay/ll/issues/38) łączy [kartę i kalendarz](../solo/Lockpick-Lords-kontrakt.md) z [miastem](0021-ravengrad.md) i [biblioteką](0023-biblioteka-miejska.md). Przyjmujemy uzgodniony termin 60 godzin zamiast czterech dób z makiety.

## Decyzja

- Po szkoleniu gracz wybiera „Sygnaturę cechu” przez pocztę i oferty. Odmowa wraca do ofert bez zmiany profilu. Jedna stała karta K4.1 na profil pozostaje w historii po zamknięciu. Generator kolejnych kart należy do LL-041.
- Profil ma jedno miejsce główne. Trwająca wizyta M1 lub jej dalszy etap blokuje podpisanie. Aktywna K4 blokuje rzeczywisty skok M1. Sprawa Hugona zachowuje własne 48 godzin i zasady biblioteki. Korzysta ze wspólnego zegara. Upływ terminu jednej sprawy nie zamyka drugiej.
- Akceptacja utrwala identyfikator instancji, wersję, warunki, miejsce, aktora, poziom i rangę. Profil bez pola contract zachowuje dotychczasowe działanie. Klucz Heleny pozostaje poza towarem gracza. Zamknięcie zapisuje kwit tego samego egzemplarza. Porzucenie wymaga potwierdzenia.
- Zwiad kosztuje 720 minut i 6 zmęczenia. Ujawnia godziny rozmowy. Każda wizyta w modelu zużywa 1440 minut. Powrót dokładnie w terminie jest ważny, zakończenie rozmowy o 14 lub wyjście o 15 jest spóźnione. Potwierdzenie sygnatury i odpis ważą po 50%. Zwrot klucza warunkuje zamknięcie. Pieczęć jest opcjonalna.
- Walidacja małego grafu sprawdza zależności ALL i ANY, wykluczenia, cykle, osiągalność, zwrot oraz sumę wag na każdej ścieżce. Limit 12 węzłów ogranicza koszt przeglądu podzbiorów. Walidacja zapisu odtwarza kolejność dowodów i sprawdza kwit.

## Konsekwencje

W pierwszej części interfejs umożliwia przyjęcie, zwiad i porzucenie. Dowody wizyt wprowadza wyłącznie model w testach. Podłączenie planera, symulacji, wiedzy, czujności i raportów obu wariantów M1 pozostaje w drugiej części. Rozliczenia należą do LL-040. Do LL-053 dostęp po szkoleniu sprawdzamy na profilach testowych. APK zachowuje blokadę.

Testy w game/tests/gut/test_contract_rules.gd, test_contract_save.gd i test_contract_ui.gd obejmują reguły, zapis i interfejs PL/EN.
