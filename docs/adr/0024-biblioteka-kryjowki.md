# ADR 0024 · Biblioteka w kryjówce

## Kontekst

Druga część [LL-037](https://github.com/shivetay/ll/issues/37) rozszerza [czytelnię miejską](0023-biblioteka-miejska.md). Podstawą są [katalog i kryteria LIB](../solo/Lockpick-Lords-biblioteka.md) oraz [progi siedziby](../solo/Lockpick-Lords-miasto-kryjowka.md). Oddzielny system rozbudowy siedziby nie jest jeszcze dostępny.

## Decyzja

- Po szkoleniu gracz otwiera bibliotekę z kryjówki, a półkę także z kroniki Heleny. Może nabywać i czytać tomy przed budową. Szkolenie nadal czeka na LL-053. Nie obchodzimy blokady w APK.
- Tymczasowe poziomy siedziby II–V wynikają z par poziom postaci / reputacja 5/100, 10/300, 18/700 i 25/1500. Siedziba nie pobiera opłaty. Progi dotyczą rozpoczęcia budowy. Spadek reputacji nie zabiera efektów ani nie przerywa już opłaconych prac.
- Pokój I–V kosztuje kolejno 200, 500, 1200, 2800 i 6000 złota. Poziomy I i II wymagają co najmniej siedziby II i działają natychmiast. Kolejne wymagają odpowiednio 1, 2 i 3 zamknięć. Krok rozlicza profil właściciela wraz ze sprzętem po wyniku DONE lub FAILED. Nie liczymy etapu ACTIVE, resetu, treningu, próby, odtworzenia ani przejścia dnia.
- Wersjonowany katalog przechowuje kolejność K01–K08, B01–B08 oraz M01–M04. Indeksy w zapisie zaczynają się od zera. Profil bez pola study rozpoczyna z pustym zbiorem. Data zakupu, notatka, badanie, odczyt i przepisanie to osobne wpisy. Wszystkie wydatki obciążają portfel profilu. Pełny koszt budowy, zakupów i badań wynosi 24 100 złota bez tłumaczeń.
- M01–M03 są kompletnymi odpisami od poziomu I, M04 od V. Wybór znaku jest bezpłatny. Tłumaczenie za 150/200/300/500 złota daje ten sam odczyt i wyklucza drugą opłatę. M03 pokazuje przykładowy wpis historyczny, który nie wpływa na obecną umowę. B06 i właściwy odczyt pozwalają przepisać dwie kosmetyczne receptury w dowolnej kolejności.
- Mapy pokazują jawny stan bieżącego M1. Nowa pogłoska Wandy dostaje premię raz przy zakupie. Obowiązuje wcześniejszy z limitów źródła i umowy. Poziom III/IV dodaje dobę, V dwie doby i 5 pp dokładności. Rabaty 5% od II i 10% od IV oraz Kartografia korzystają ze wspólnego limitu 20%. B03 działa tylko przy naprawach w kryjówce. B07 zamraża wartość kwalifikowanego XP przy starcie sesji.

## Granice i konsekwencje

Przyjęcie progów zamiast pełnej budowy siedziby pozwala testować poziomy bez wprowadzania tymczasowej waluty lub opłat za materiały. Po wdrożeniu siedziby należy zastąpić wyznaczanie dostępu bez cofania zakończonych zakupów. Reguły B01, B02, B05 i B08 są gotowe do wykorzystania przez skup łupu, ogród, testy perswazji i generator. Ich pełna rozgrywka oraz wykonanie dekoracji w warsztacie II wymagają odpowiednich systemów. Widok map obejmuje bieżący notatnik, bez edytora nakładek i rekonstrukcji uszkodzonych dokumentów.

## Kontrola

[Drzewko i koszty](../../game/tests/gut/test_study_rules.gd), [efekty](../../game/tests/gut/test_study_effects.gd), [zapis i awarie](../../game/tests/gut/test_study_save.gd), [ekran po polsku i angielsku](../../game/tests/gut/test_study_ui.gd).

Po LL-053 na urządzeniu sprawdzić dotyk, duży tekst, czytnik, powrót z tła podczas potwierdzenia, wznowienie budowy, kolejność znaków i przejście do notatnika. Do tego czasu odblokowane profile są używane wyłącznie w testach izolowanych.
