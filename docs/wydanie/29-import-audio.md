# 29. Import dźwięku w Godot

[Plan wydania](README.md) · LL-014, LL-024, LL-025, LL-026, LL-052, LL-057, LL-067

Punktem wejścia jest [rejestr 42 sygnałów i motywów](../produkcja/audio.csv). [Godot 4.6](https://docs.godotengine.org/en/4.6/tutorials/assets_pipeline/importing_audio_samples.html) opisuje różnice importu WAV i Ogg Vorbis. Ustalenia poniżej dotyczą miksu Lockpick Lords. Referencje syntetyczne 24 kHz z projektu #89 nie są masteringiem produkcyjnym.

## Parametry

| Profil | Wejście do gry | Pętla i obróbka |
|---|---|---|
| Krótki UI oraz ważny sygnał | WAV PCM 16 bit, mono, projektowo 48 kHz | Wyłącz pętlę jawnie. Zachowaj początek stuknięcia. Bez automatycznej zmiany głośności pojedynczych próbek. |
| Gest, krok, materiał | WAV mono, jednolite poziomy trzech wariantów tam, gdzie nagrano | Nie dodawaj ciszy przed kontaktem. Wariant losowany w warstwie prezentacji. |
| Tło długie | Ogg Vorbis, mono lub stereo po odsłuchu | Tylko przygotowana pętla. S13 jest akcentem jednorazowym. |
| Muzyka M01–M10 | Ogg Vorbis stereo, startowo 128–160 kb/s do porównania | Zapisać BPM, długość frazy, początek pętli i koniec pliku. Zmierzyć rzeczywistą długość po dekodowaniu. |

Zachowaj źródło robocze 48 kHz/24 bit oddzielnie. Zanotuj sumę źródła i eksportu, kanały, częstotliwość, liczbę próbek na kanał, poziom szczytowy i punkt pętli w próbkach. Warianty S09_a, S09_b, S09_c dziedziczą CAP_S09. Zmiana formatu wymaga ponownego pomiaru czasu i odsłuchu. Długość w ms = 1000 × ramki / Hz. Przykład 14 880 ramek przy 48 kHz daje 310 ms. Nie dziel powtórnie przez dwa dla stereo.

## Integracja i odbiór

1. W game/assets/audio rozdziel music, signal, ui, action, ambience. Sprawdź obsługę LFS dla WAV i OGG. Otwórz import na czystej instalacji. Dla WAV zweryfikuj, czy metadane pliku nie uruchamiają zapętlania. Wyrównaj źródło po odsłuchu, nie przycinaj automatycznie intencjonalnych przerw.
2. Powiąż ID z kanałem i akcją przez [zasady miksu](../produkcja/10-audio.md). Po wyciszeniu pokaż napisy, bez wpływu na symulację. Odróżnij suwaki muzyki i efektów. Zachowaj preferencje po wznowieniu.
3. Przejdź dwie granice każdej pętli w eksporcie. Przy szybkiej zmianie miejsca sprawdź, czy zachowano najwyżej jedno przejście. Przy ×8 skontroluj grupowanie kroków i brak zaległych sygnałów po przewinięciu.
4. Wymuś 8 głosów oraz wejście ważnego komunikatu. Odrzuć najstarsze ciche tło według priorytetu. Zmierz zapas sumy proponowany na 1 dB poniżej pełnej skali. Porównaj głośnik mono i słuchawki, utratę fokusu, powrót z tła i przejście 07 → raport.
5. Zanotuj build, źródło, długość, pętlę, wariant, obciążenie i wynik odsłuchu. Trzask, ujawnienie wyniku w 07, brak napisu lub sygnał po wyciszeniu oznaczają zwrot do poprawy.
