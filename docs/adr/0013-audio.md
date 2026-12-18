# ADR 0013 · Dźwięk wizyty M1

## Kontekst

[LL-026](https://github.com/shivetay/ll/issues/26) dotyczy zamku i dziedzińca. [Licznik](0011-licznik.md) ukrywa wynik, a [powtórka](0012-raport.md) czyta zapisane zdarzenia. W jednej sekundzie mogą wystąpić szczekanie, alarm i decyzja.

## Decyzja

- Jedna instancja odtwarzacza na ekran startowy. Lokalne ustawienia w pliku sound.cfg obok katalogu profili. Domyślnie muzyka 55%, efekty 80%, napisy i wibracje włączone. Wyciszenie zachowuje poziomy. Po błędzie zapisu „Wyjdź bez zapisu” przywraca ostatnie zapisane wartości. Do czasu odrzucenia zmian aplikacja wstrzymuje automatyczne ponowienie zapisu.
- W menu gra M10, w planerze i raporcie M07, w odtwarzaczu M08. Licznik ma neutralne tło M10 niezależne od przebiegu. Do ujawnienia brak efektów wizyty i wibracji. Android korzysta z uprawnienia VIBRATE przy zmianie kroków i pojawieniu się konfliktu.
- Zdarzenia odtwarzacza wyznacza przedział indeksów przekroczonych w ruchu do przodu. Na początku obejmuje on sekundę zero. Skok i przeciągnięcie pomijają całą docelową sekundę. Pauza i zmiana tempa zachowują indeks. W jednym tiku identyczny efekt gra raz przy każdym tempie. Napisy wygasają także po zatrzymaniu kursora. Próba odtwarza sygnały i napisy z prognozy w dotychczasowym tempie ×6. Przy ×4, ×6 i ×8 powtórzenia tego samego efektu w ciągu 300 ms łączą się. Napisy są niezależne od zajętych głosów oraz wyciszenia. Po utracie aktywności pauzujemy muzykę i zatrzymujemy efekty.
- [Katalog](../produkcja/audio.csv) przypisuje akcenty A01–A14. Bez zapisanego podłoża krok brzmi jak łupek. S29 ma odmiany dla alarmu, psa, pułapki i decyzji. Osiem głosów efektów współdzieli kanały według [priorytetów](../produkcja/10-audio.md). Ustawienia i warianty brzmienia pozostają poza stanem gry.

## Źródła i konsekwencje

[Miks 1](../../scripts/render_audio.py) powstał w całości z syntezy na potrzeby Lockpick Lords, bez zewnętrznych sampli ani licencji osób trzecich. Skrypt jest źródłem kompozycji i efektów. NumPy i SoundFile służą wyłącznie do ponownego renderowania. Gra i CI pobierają [gotowe pliki](../../game/assets/audio/) z Git LFS.

WAV mono PCM16 i OGG Vorbis stereo mają 48 kHz. Trzy warianty po 16 taktów stanowią jedną pętlę od próbki 0 do 9 216 000 dla M07 i M10 lub 6 912 000 dla M08, z wyłącznym końcem. Efekty jednorazowe. S01, S09, S10, S11 i S12 mają po trzy ujęcia. Przyszłe ekrany zaplecza otrzymają własne sygnały w zadaniach tych ekranów.

## Kontrola na Androidzie

1. Bez sieci otwórz Dźwięk. Porównaj suwaki osobno przy 0 i 100, wycisz całość, uruchom ponownie i sprawdź zachowane poziomy.
2. Zmień krok z włączonymi i wyłączonymi wibracjami. Sprawdź sygnał konfliktu. Podczas licznika przejdź do notatnika i menu. Upewnij się, że nie słychać przebiegu ani nie czuć wibracji.
3. Na obu mapach otwórz powtórkę. Porównaj ×1 i ×8, przewiń przez alarm, cofnij i uruchom odtwarzanie. Sprawdź podpisy po wyciszeniu. Wyślij aplikację w tło i wróć. Odtwarzacz ma czekać na wznowienie.
4. Porównaj słuchawki i głośnik. Sprawdź dwie granice każdej pętli oraz brak trzasków przy przejściach. Otwórz ponownie archiwum bez uruchamiania powtórki i sprawdź brak zaległych sygnałów.
